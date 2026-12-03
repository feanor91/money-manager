import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:money_manager/services/webdav/webdav_client.dart';
import 'package:money_manager/services/webdav/webdav_sync_decision.dart';
import 'package:money_manager/services/webdav/webdav_sync_service.dart';
import 'package:money_manager/services/webdav/webdav_sync_store.dart';

import 'webdav_fake_server.dart';

const _creds = WebDavCredentials(
  serverUrl: 'https://nuage.example.com',
  username: 'bruno',
  appPassword: 'app-pass',
  remotePath: 'MoneyManager/MyMoney.mmb',
);

void main() {
  late Directory tempDir;
  late WebDavSyncStore store;

  setUp(() async {
    tempDir = Directory.systemTemp.createTempSync('webdav_sync_service_test_');
    store = await WebDavSyncStore.forTestingAtPath(
        '${tempDir.path}${Platform.pathSeparator}webdav_sync.dat');
    await store.saveCredentials(_creds);
    await store.setEnabled(true);
  });

  tearDown(() {
    tempDir.deleteSync(recursive: true);
  });

  WebDavSyncService serviceFor(FakeWebDavServer server) =>
      WebDavSyncService(store, httpClient: server.client);

  /// A device that last synced [content] while the server held it as [etag].
  Future<void> synced(List<int> content, String etag) => store.saveMarker(
      contentHash: contentHashOf(content),
      remoteIdentity: etag,
      syncedAt: DateTime.now());

  final oldBytes = utf8.encode('old content');
  final phoneBytes = utf8.encode('new phone content');
  final serverBytes = utf8.encode('new server content');

  group('isConfiguredAndEnabled', () {
    test('false when disabled even with complete credentials', () async {
      await store.setEnabled(false);
      expect(serviceFor(FakeWebDavServer()).isConfiguredAndEnabled, isFalse);
    });

    test('false when enabled but credentials incomplete', () async {
      await store.saveCredentials(const WebDavCredentials(serverUrl: 'https://x'));
      await store.setEnabled(true);
      expect(serviceFor(FakeWebDavServer()).isConfiguredAndEnabled, isFalse);
    });

    test('reconcile short-circuits to noop with zero HTTP calls when not '
        'configured', () async {
      await store.setEnabled(false);
      final server = FakeWebDavServer();
      final result = await serviceFor(server).reconcile(localBytes: [1, 2, 3]);
      expect(result.action, SyncAction.noop);
      expect(server.requests, isEmpty);
    });
  });

  group('reconcile', () {
    test('neither side changed - noop, no upload/download', () async {
      final server = FakeWebDavServer()..put(oldBytes);
      await synced(oldBytes, server.etag!);
      final result = await serviceFor(server).reconcile(localBytes: oldBytes);
      expect(result.action, SyncAction.noop);
      expect(server.requests, ['HEAD']);
    });

    test('only local changed - pushes over the version it knows and updates '
        'the marker', () async {
      final server = FakeWebDavServer()..put(oldBytes);
      await synced(oldBytes, server.etag!);
      final result = await serviceFor(server).reconcile(localBytes: phoneBytes);
      expect(result.action, SyncAction.pushLocal);
      expect(server.bytes, phoneBytes);
      expect(store.marker.lastSyncedContentHash, contentHashOf(phoneBytes));
      expect(store.marker.lastSyncedRemoteIdentity, server.etag);
    });

    test('a server write slipping in between the check and the upload is not '
        'overwritten - conflict instead', () async {
      final server = FakeWebDavServer()..put(oldBytes);
      await synced(oldBytes, server.etag!);
      server.beforeNextPut = () => server.put(serverBytes);
      final result = await serviceFor(server).reconcile(localBytes: phoneBytes);
      expect(result.action, SyncAction.conflict);
      expect(server.bytes, serverBytes);
      expect(store.marker.lastSyncedContentHash, contentHashOf(oldBytes));
    });

    test('only remote changed - returns the new bytes, recording nothing '
        'until they are saved on this device', () async {
      final server = FakeWebDavServer()..put(oldBytes);
      final oldEtag = server.etag!;
      await synced(oldBytes, oldEtag);
      server.put(serverBytes);
      final service = serviceFor(server);

      final result = await service.reconcile(localBytes: oldBytes);
      expect(result.action, SyncAction.pullRemote);
      expect(result.pulledBytes, serverBytes);
      expect(store.marker.lastSyncedRemoteIdentity, oldEtag);

      await service.confirmPulled(
          result.pulledBytes!, result.pulledRemoteIdentity);
      expect(store.marker.lastSyncedContentHash, contentHashOf(serverBytes));
      expect(store.marker.lastSyncedRemoteIdentity, server.etag);
    });

    test('a pull that was never saved on this device never turns into a push '
        'of the old copy', () async {
      final server = FakeWebDavServer()..put(oldBytes);
      await synced(oldBytes, server.etag!);
      server.put(serverBytes);
      final service = serviceFor(server);

      await service.reconcile(localBytes: oldBytes); // save fails: no confirm
      final retry = await service.reconcile(localBytes: oldBytes);

      expect(retry.action, SyncAction.pullRemote);
      expect(server.bytes, serverBytes);
      expect(server.requests, isNot(contains('PUT')));
    });

    test('both sides changed - conflict, no upload/download attempted',
        () async {
      final server = FakeWebDavServer()..put(oldBytes);
      await synced(oldBytes, server.etag!);
      server.put(serverBytes);
      final result = await serviceFor(server).reconcile(localBytes: phoneBytes);
      expect(result.action, SyncAction.conflict);
      expect(server.requests, ['HEAD']);
    });

    test('no date ever decides a conflict, whichever side was written last',
        () async {
      for (final lastModified in [
        'Fri, 07 Aug 2020 12:00:00 GMT', // far older than the phone's file
        'Fri, 07 Aug 2099 12:00:00 GMT', // far newer
      ]) {
        final server = FakeWebDavServer()..put(oldBytes);
        await synced(oldBytes, server.etag!);
        server
          ..put(serverBytes)
          ..lastModified = lastModified;
        final result =
            await serviceFor(server).reconcile(localBytes: phoneBytes);
        expect(result.action, SyncAction.conflict, reason: lastModified);
        expect(server.bytes, serverBytes);
      }
    });

    test('a device that never synced this file never sends it over an '
        'existing one', () async {
      final server = FakeWebDavServer()..put(serverBytes);
      final result = await serviceFor(server).reconcile(localBytes: phoneBytes);
      expect(result.action, SyncAction.conflict);
      expect(server.bytes, serverBytes);
    });

    test('no file on the server - reported, never created on its own',
        () async {
      final server = FakeWebDavServer();
      final result = await serviceFor(server).reconcile(localBytes: phoneBytes);
      expect(result.action, SyncAction.remoteMissing);
      expect(server.bytes, isNull);
    });

    test('a network failure surfaces as errorMessage, never throws', () async {
      final client = MockClient(
          (request) async => throw const SocketException('no network'));
      final service = WebDavSyncService(store, httpClient: client);
      final result = await service.reconcile(localBytes: [1, 2, 3]);
      expect(result.errorMessage, isNotNull);
    });

    test('a refused password surfaces as errorMessage', () async {
      final client = MockClient((request) async => http.Response('', 401));
      final service = WebDavSyncService(store, httpClient: client);
      final result = await service.reconcile(localBytes: [1, 2, 3]);
      expect(result.errorMessage, contains('401'));
    });
  });

  group('prepareConflictResolution', () {
    test('byte-identical remote resolves silently and returns null', () async {
      final server = FakeWebDavServer()..put(oldBytes);
      final info = await serviceFor(server)
          .prepareConflictResolution(localBytes: oldBytes);
      expect(info, isNull);
      expect(store.marker.lastSyncedContentHash, contentHashOf(oldBytes));
    });

    test('genuinely different content returns both byte buffers', () async {
      final server = FakeWebDavServer()..put(serverBytes);
      final info = await serviceFor(server)
          .prepareConflictResolution(localBytes: phoneBytes);
      expect(info, isNotNull);
      expect(info!.localBytes, phoneBytes);
      expect(info.remoteBytes, serverBytes);
      expect(info.remoteInfo?.etag, server.etag);
    });
  });

  group('keepLocalVersion', () {
    test('uploads the phone copy over the version the user was shown',
        () async {
      final server = FakeWebDavServer()..put(serverBytes);
      final service = serviceFor(server);
      final info =
          await service.prepareConflictResolution(localBytes: phoneBytes);

      await service.keepLocalVersion(phoneBytes, shownRemote: info!.remoteInfo);

      expect(server.bytes, phoneBytes);
      expect(store.marker.lastSyncedContentHash, contentHashOf(phoneBytes));
    });

    test('is refused if the server changed since the user was asked', () async {
      final server = FakeWebDavServer()..put(serverBytes);
      final service = serviceFor(server);
      final info =
          await service.prepareConflictResolution(localBytes: phoneBytes);
      final newer = utf8.encode('written meanwhile');
      server.put(newer);

      await expectLater(
          service.keepLocalVersion(phoneBytes, shownRemote: info!.remoteInfo),
          throwsA(isA<WebDavPreconditionFailedException>()));
      expect(server.bytes, newer);
      expect(store.marker.lastSyncedContentHash, isNull);
    });
  });

  group('createRemoteFile', () {
    test('creates the missing file and establishes a marker', () async {
      final server = FakeWebDavServer();
      await serviceFor(server).createRemoteFile(phoneBytes);
      expect(server.bytes, phoneBytes);
      expect(store.marker.lastSyncedContentHash, contentHashOf(phoneBytes));
    });

    test('is refused if a file has appeared meanwhile', () async {
      final server = FakeWebDavServer()..put(serverBytes);
      await expectLater(serviceFor(server).createRemoteFile(phoneBytes),
          throwsA(isA<WebDavPreconditionFailedException>()));
      expect(server.bytes, serverBytes);
    });
  });
}
