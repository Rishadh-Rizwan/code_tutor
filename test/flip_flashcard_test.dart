/*import 'package:code_tutor/data/models/flashcard.dart';
import 'package:code_tutor/presentation/widgets/flip_flashcard.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('tapping FlipFlashcard reveals code snippet and note',
          (WidgetTester tester) async {
        final card = Flashcard(
          id: 1,
          language: 'Python',
          title: 'List Comprehension',
          codeSnippet: '[x * 2 for x in nums]',
          note: 'Concise transform over iterables',
          isSynced: 0,
          updatedAt: '2026-12-19T00:00:00.000Z',
        );

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SizedBox(
                height: 300,
                child: FlipFlashcard(card: card),
              ),
            ),
          ),
        );

        expect(find.text('List Comprehension'), findsOneWidget);
        expect(find.text('Offline'), findsOneWidget);

        await tester.tap(find.byType(FlipFlashcard));
        await tester.pumpAndSettle();

        expect(find.text('[x * 2 for x in nums]'), findsOneWidget);
        expect(find.text('Concise transform over iterables'), findsOneWidget);
      });
}*/