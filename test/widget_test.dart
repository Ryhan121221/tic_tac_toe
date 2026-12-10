import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:tic_tac_toe/main.dart';

void main() {
  testWidgets('plays a round and shows the winner',
      (WidgetTester tester) async {
    await tester.pumpWidget(const TicTacToeApp());

    expect(find.text('TIC TAC TOE'), findsWidgets);

    Future<void> tapCell(int index) async {
      await tester.tap(find.byKey(ValueKey<String>('cell-$index')));
      await tester.pump(const Duration(milliseconds: 450));
    }

    // X: 0, 1, 2 / O: 3, 4 -> X wins the top row.
    await tapCell(0);
    await tapCell(3);
    await tapCell(1);
    await tapCell(4);
    await tapCell(2);

    await tester.pump(const Duration(seconds: 2));

    expect(find.text('PLAYER X WINS!'), findsOneWidget);
  });

  testWidgets('new round clears the board', (WidgetTester tester) async {
    await tester.pumpWidget(const TicTacToeApp());

    await tester.tap(find.byKey(const ValueKey<String>('cell-4')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('PLAYER O TURN'), findsOneWidget);

    await tester.tap(find.text('NEW ROUND'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('PLAYER X TURN'), findsOneWidget);
  });
}
