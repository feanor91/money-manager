import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:money_manager/widgets/undo_snack_bar.dart';

/// The "Opération supprimée. - Annuler" message used to stay on screen for
/// good: Flutter keeps a SnackBar that has an action until it is dismissed
/// (SnackBar.persist defaults to true then), whatever its duration says.
void main() {
  late ScaffoldMessengerState messenger;

  Future<void> pumpHost(WidgetTester tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Builder(builder: (context) {
          messenger = ScaffoldMessenger.of(context);
          return const SizedBox();
        }),
      ),
    ));
  }

  // The SnackBar's own timer only starts once its entrance animation is over.
  Future<void> showAndLetItSettle(WidgetTester tester, String message,
      {VoidCallback? onUndo}) async {
    showUndoSnackBar(messenger, message: message, onUndo: onUndo ?? () {});
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('stays 30 seconds, then goes away by itself', (tester) async {
    await pumpHost(tester);
    await showAndLetItSettle(tester, 'Opération supprimée.');
    expect(find.text('Opération supprimée.'), findsOneWidget);

    await tester.pump(const Duration(seconds: 28));
    expect(find.text('Opération supprimée.'), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.text('Opération supprimée.'), findsNothing);
  });

  testWidgets('"Annuler" runs the undo', (tester) async {
    await pumpHost(tester);
    var undone = 0;
    await showAndLetItSettle(tester, 'Opération supprimée.',
        onUndo: () => undone++);

    await tester.tap(find.text('Annuler'));
    await tester.pump();

    expect(undone, 1);
  });

  testWidgets('a second deletion replaces the first message at once instead '
      'of waiting 30 seconds behind it', (tester) async {
    await pumpHost(tester);
    await showAndLetItSettle(tester, 'Première suppression');
    await showAndLetItSettle(tester, 'Deuxième suppression');
    await tester.pumpAndSettle();

    expect(find.text('Première suppression'), findsNothing);
    expect(find.text('Deuxième suppression'), findsOneWidget);
  });
}
