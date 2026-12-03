import 'package:http/http.dart' as http;

import 'webdav_client.dart';
import 'webdav_sync_decision.dart';
import 'webdav_sync_store.dart';

/// What a reconciliation attempt concluded, phrased for DatabaseProvider's
/// hook points: whether/how to adjust the bytes about to be opened (or just
/// synced), and what status to surface once the app is up. [errorMessage]
/// non-null means the attempt itself failed (network/server) - callers
/// should check that *before* trusting [action], which defaults to
/// [SyncAction.noop] in that case simply as an inert placeholder, not a
/// real "nothing to do" verdict.
class ReconcileResult {
  final SyncAction action;

  /// Set for [SyncAction.pullRemote]: the server's version, which the caller
  /// still has to save on this device and then acknowledge through
  /// [WebDavSyncService.confirmPulled] with [pulledRemoteIdentity].
  final List<int>? pulledBytes;
  final String? pulledRemoteIdentity;
  final String? errorMessage;

  const ReconcileResult(
    this.action, {
    this.pulledBytes,
    this.pulledRemoteIdentity,
    this.errorMessage,
  });
}

/// Both full byte buffers behind a detected conflict, so resolving it never
/// needs a second download regardless of which side wins.
class SyncConflictInfo {
  final List<int> localBytes;
  final List<int> remoteBytes;
  final WebDavFileInfo? remoteInfo;

  const SyncConflictInfo({
    required this.localBytes,
    required this.remoteBytes,
    this.remoteInfo,
  });
}

enum ConflictChoice { keepLocal, keepRemote }

/// Orchestrates WebDAV two-way sync for the Android .mmb - owns the HTTP
/// client and the credential/marker store, and knows how to carry out a
/// [SyncAction], but never touches MmexDatabase/AndroidFileLink directly,
/// never calls notifyListeners(), never shows UI. DatabaseProvider is the
/// sole caller, and owns turning these results into actual local file
/// writes, a database reload, and UI state.
///
/// Two rules, both learnt from a real loss of data (2026-12-01, a phone copy
/// six weeks out of date sent over the good server file, twice):
///
/// 1. When both sides differ, only the user chooses. No file date, size or
///    other guess ever decides (a "most recently modified wins" shortcut
///    existed from 2026-08-08 until then: a file's date says when it was last
///    written, not how current its content is).
/// 2. The server is only ever written over the exact version this device
///    last saw (If-Match), and the marker only ever records content that
///    really is saved on this device.
class WebDavSyncService {
  final WebDavSyncStore store;

  /// Injectable for tests (see webdav_sync_service_test.dart) - a real
  /// http.Client() in production when omitted. Every WebDavClient this
  /// service constructs is built with this same underlying client, so a
  /// test can hand in one MockClient and observe/stub every HTTP call this
  /// service makes.
  final http.Client? _httpClient;

  WebDavClient? _client;

  WebDavSyncService(this.store, {http.Client? httpClient}) : _httpClient = httpClient;

  bool get isConfiguredAndEnabled => store.enabled && store.credentials.isComplete;

  WebDavClient _buildClient(WebDavCredentials creds) => WebDavClient(
        WebDavConfig(
          serverUrl: creds.serverUrl,
          username: creds.username,
          appPassword: creds.appPassword,
          remotePath: creds.remotePath,
        ),
        httpClient: _httpClient,
      );

  WebDavClient _clientFor(WebDavCredentials creds) {
    final existing = _client;
    if (existing != null &&
        existing.config.serverUrl == creds.serverUrl &&
        existing.config.username == creds.username &&
        existing.config.appPassword == creds.appPassword &&
        existing.config.remotePath == creds.remotePath) {
      return existing;
    }
    existing?.close();
    final client = _buildClient(creds);
    _client = client;
    return client;
  }

  /// Drops the cached client so the next call rebuilds one from whatever
  /// credentials are current - call after credentials are saved/forgotten.
  void invalidateClient() {
    _client?.close();
    _client = null;
  }

  Future<WebDavTestResult> testConnection(WebDavCredentials creds) =>
      _buildClient(creds).testConnection();

  /// Pre-open reconciliation (see DatabaseProvider) and every later sync
  /// (app resume/pause, "Synchroniser maintenant"). Pushes on its own only
  /// when the server still holds exactly what this device last synced; hands
  /// back the server's bytes when only the server changed. Anything else is
  /// returned for the user to decide.
  ///
  /// Only ever issues a HEAD request to decide - a genuine pull still
  /// downloads the full file (the whole point), but a detected conflict is
  /// left unresolved rather than downloaded speculatively, since this runs on
  /// every single launch and spending mobile data on a multi-MB download the
  /// user may not act on for hours isn't worth it. See
  /// [prepareConflictResolution] for the deferred download that case still
  /// needs.
  Future<ReconcileResult> reconcile({required List<int> localBytes}) async {
    if (!isConfiguredAndEnabled) return const ReconcileResult(SyncAction.noop);
    try {
      final client = _clientFor(store.credentials);
      final marker = store.marker;
      final remoteInfo = await client.headFileInfo();
      final action = decideSyncAction(
        localContentHash: contentHashOf(localBytes),
        lastSyncedContentHash: marker.lastSyncedContentHash,
        remoteIdentity: remoteInfo?.identity,
        lastSyncedRemoteIdentity: marker.lastSyncedRemoteIdentity,
      );
      switch (action) {
        case SyncAction.noop:
        case SyncAction.conflict:
        case SyncAction.remoteMissing:
          return ReconcileResult(action);
        case SyncAction.pushLocal:
          try {
            await _uploadAndRemember(client, localBytes, replacing: remoteInfo);
          } on WebDavPreconditionFailedException {
            // Changed on the server since the HEAD just above.
            return const ReconcileResult(SyncAction.conflict);
          }
          return const ReconcileResult(SyncAction.pushLocal);
        case SyncAction.pullRemote:
          final bytes = await client.downloadBytes();
          return ReconcileResult(
            SyncAction.pullRemote,
            pulledBytes: bytes,
            pulledRemoteIdentity: remoteInfo?.identity,
          );
      }
    } on WebDavException catch (e) {
      return ReconcileResult(SyncAction.noop, errorMessage: e.message);
    } catch (e) {
      return ReconcileResult(SyncAction.noop, errorMessage: e.toString());
    }
  }

  /// Second half of a pull: call only once [bytes] are really saved on this
  /// device. Recording them any earlier would, if that save then failed, make
  /// the older local copy look like a newer local edit and send it over the
  /// server's version.
  Future<void> confirmPulled(List<int> bytes, String? remoteIdentity) =>
      store.saveMarker(
        contentHash: contentHashOf(bytes),
        remoteIdentity: remoteIdentity,
        syncedAt: DateTime.now(),
      );

  Future<void> _uploadAndRemember(
    WebDavClient client,
    List<int> bytes, {
    required WebDavFileInfo? replacing,
  }) async {
    final uploadedEtag =
        await client.uploadBytes(bytes, expectedRemote: replacing);
    await store.saveMarker(
      contentHash: contentHashOf(bytes),
      remoteIdentity: uploadedEtag ?? (await client.headFileInfo())?.identity,
      syncedAt: DateTime.now(),
    );
  }

  /// Called only when the user actually opens the conflict dialog (never
  /// automatically) - downloads the remote bytes once and checks whether
  /// they're actually byte-identical to [localBytes] despite differing
  /// WebDAV identities. A real, likely scenario on the very first sync
  /// after switching away from a different sync tool that left both sides
  /// truly matching - when identical, resolves and saves the marker
  /// silently and returns null; the caller should treat null as "resolved,
  /// nothing more to do" and skip showing a dialog at all.
  ///
  /// Throws [WebDavException] on failure (network/server) - deliberately
  /// not caught here, so the caller can distinguish "no conflict, resolved"
  /// (null) from "couldn't even check" (needs a visible retry option)
  /// rather than conflating both into one falsy result.
  Future<SyncConflictInfo?> prepareConflictResolution({
    required List<int> localBytes,
  }) async {
    final client = _clientFor(store.credentials);
    final remoteInfo = await client.headFileInfo();
    final remoteBytes = await client.downloadBytes();
    if (contentHashOf(remoteBytes) == contentHashOf(localBytes)) {
      await store.saveMarker(
        contentHash: contentHashOf(localBytes),
        remoteIdentity: remoteInfo?.identity,
        syncedAt: DateTime.now(),
      );
      return null;
    }
    return SyncConflictInfo(
      localBytes: localBytes,
      remoteBytes: remoteBytes,
      remoteInfo: remoteInfo,
    );
  }

  /// The "Garder ce téléphone" choice: uploads over exactly the server
  /// version the user was shown ([shownRemote]), and throws
  /// [WebDavPreconditionFailedException] if it has changed since. The other
  /// choice needs nothing from the server - the caller saves
  /// [SyncConflictInfo.remoteBytes] locally, then calls [confirmPulled].
  Future<void> keepLocalVersion(
    List<int> localBytes, {
    required WebDavFileInfo? shownRemote,
  }) =>
      _uploadAndRemember(
        _clientFor(store.credentials),
        localBytes,
        replacing: shownRemote,
      );

  /// The user agreed to (re)create a file the server doesn't have. Refused
  /// ([WebDavPreconditionFailedException]) if one has appeared meanwhile.
  Future<void> createRemoteFile(List<int> localBytes) => _uploadAndRemember(
        _clientFor(store.credentials),
        localBytes,
        replacing: null,
      );
}
