import 'package:flutter/material.dart';

/// How long the "Annuler" message stays on screen after something is deleted
/// (2026-12-03 user request: 30 seconds, then it goes away).
const undoSnackBarDuration = Duration(seconds: 30);

/// A "supprimé - Annuler" message that goes away by itself after
/// [undoSnackBarDuration].
///
/// `persist: false` is the point: Flutter keeps any SnackBar that carries an
/// action on screen until the user dismisses it (`persist` defaults to true
/// whenever there is an action), so the plain `duration` alone never took
/// effect and the message stayed there for good.
///
/// Takes the [ScaffoldMessengerState] rather than a context so the caller can
/// grab it *before* closing the sheet it is called from. A message already
/// showing is replaced at once instead of queued: with 30 seconds each, a
/// second deletion would otherwise wait half a minute for its own "Annuler".
void showUndoSnackBar(
  ScaffoldMessengerState messenger, {
  required String message,
  required VoidCallback onUndo,
}) {
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        duration: undoSnackBarDuration,
        persist: false,
        action: SnackBarAction(label: 'Annuler', onPressed: onUndo),
      ),
    );
}
