import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../services/webdav/database_comparison.dart';
import '../services/webdav/webdav_sync_service.dart';
import '../state/database_provider.dart';

/// What tapping the dashboard's sync icon or HomeShell's sync banner
/// actually does - shared between both, since [SyncStatus] can be reached
/// from either surface and the handling must stay identical: a plain sync
/// when idle/after a previous error, fetching what's needed then opening
/// the conflict dialog when one was detected, or a lighter confirm when the
/// remote file is missing. Never auto-resolves a conflict/remoteMissing -
/// both always require an explicit choice.
Future<void> handleWebDavSyncTap(BuildContext context) async {
  final dbProvider = context.read<DatabaseProvider>();
  switch (dbProvider.syncStatus) {
    case SyncStatus.idle:
    case SyncStatus.error:
      await dbProvider.syncNow();
    case SyncStatus.syncing:
      break;
    case SyncStatus.conflictPending:
      // prepareConflictResolution downloads the remote copy to actually
      // compare it - real network time, with nothing else on screen
      // changing in the meantime. Without this, tapping "Résoudre" looked
      // exactly like nothing had happened until it finished (found
      // 2026-08-07 live-testing) - a blocking spinner at least confirms
      // something is happening, even though the wait itself is unchanged.
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => const Center(child: CircularProgressIndicator()),
      );
      final info = await dbProvider.prepareConflictResolution();
      final comparison = info == null
          ? null
          : await compareDatabases(info.localBytes, info.remoteBytes);
      if (!context.mounted) return;
      Navigator.of(context, rootNavigator: true).pop();
      if (info == null) {
        // Two different reasons this can come back empty - tell them apart
        // rather than silently doing nothing either way, which is exactly
        // what looked like a bug (tap "Résoudre", nothing visibly happens):
        // either the fetch itself failed (dbProvider.syncError set), or -
        // the far more likely case on a first-ever sync - the phone and
        // server copies turned out to be genuinely byte-identical despite
        // looking different (e.g. two WebDAV identities for the same
        // content), so DatabaseProvider already resolved it and there was
        // never anything to actually choose between.
        final error = dbProvider.syncError;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              error != null
                  ? 'Échec de la vérification du conflit : $error'
                  : 'Les deux versions étaient en fait identiques - rien à choisir, '
                      'synchronisation terminée.',
            ),
          ),
        );
        return;
      }
      final choice = await showWebDavConflictDialog(context,
          info: info, comparison: comparison);
      if (choice == null || !context.mounted) return;
      await dbProvider.resolveConflict(choice);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(dbProvider.syncError != null
              ? 'Échec de la résolution : ${dbProvider.syncError}'
              : choice == ConflictChoice.keepLocal
                  ? 'Version du téléphone envoyée sur le serveur.'
                  : 'Version du serveur récupérée.'),
        ),
      );
    case SyncStatus.remoteMissing:
      final reupload = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Fichier introuvable sur le serveur'),
          content: const Text(
            'Le fichier n\'est pas sur le serveur : il a pu être supprimé ou '
            'déplacé, ou le chemin saisi dans les paramètres est inexact. '
            'L\'envoyer depuis ce téléphone ?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Ignorer pour l\'instant'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Envoyer'),
            ),
          ],
        ),
      );
      if (reupload == null || !context.mounted) return;
      await dbProvider.resolveWebDavRemoteMissing(reupload: reupload);
  }
}

/// Shown when the phone's copy and the server's differ and only the user can
/// say which one is right (see DatabaseProvider.prepareConflictResolution) -
/// never guesses. `barrierDismissible: false`: a stray outside tap shouldn't
/// close it; "Plus tard" does, changing nothing.
Future<ConflictChoice?> showWebDavConflictDialog(
  BuildContext context, {
  required SyncConflictInfo info,
  required DatabaseComparison? comparison,
}) {
  return showDialog<ConflictChoice>(
    context: context,
    barrierDismissible: false,
    builder: (context) => AlertDialog(
      scrollable: true,
      title: const Text('Conflit de synchronisation'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Ce téléphone et le serveur ont deux versions différentes de la '
            'base. Laquelle voulez-vous garder ?',
          ),
          const SizedBox(height: 16),
          _VersionSummary(label: 'Ce téléphone', contents: comparison?.local),
          const SizedBox(height: 12),
          _VersionSummary(label: 'Serveur', contents: comparison?.remote),
          const SizedBox(height: 12),
          Text(
            'La version que vous ne choisirez pas sera d\'abord sauvegardée '
            'dans le dossier "backup" du téléphone.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Plus tard'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(ConflictChoice.keepLocal),
          child: const Text('Garder ce téléphone'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(ConflictChoice.keepRemote),
          child: const Text('Garder le serveur'),
        ),
      ],
    ),
  );
}

class _VersionSummary extends StatelessWidget {
  final String label;
  final VersionContents? contents;

  const _VersionSummary({required this.label, required this.contents});

  List<String> get _lines {
    final c = contents;
    if (c == null) return const ['Contenu illisible'];
    final count = NumberFormat.decimalPattern('fr_FR').format(c.operationCount);
    final lastEntry = c.lastManualEntry;
    return [
      '$count opérations',
      lastEntry == null
          ? 'Aucune opération saisie à la main'
          : 'Dernière opération saisie à la main : '
              '${DateFormat('dd/MM/yyyy').format(lastEntry)}',
      switch (c.onlyHere) {
        0 => 'Aucune qui manque à l\'autre version',
        1 => 'Dont 1 absente de l\'autre version',
        final n => 'Dont $n absentes de l\'autre version',
      },
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.circle, size: 8, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: Theme.of(context).textTheme.labelLarge),
              for (final line in _lines)
                Text(line, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
      ],
    );
  }
}
