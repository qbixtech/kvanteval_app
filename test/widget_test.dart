import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_kvant_app/main.dart';
import 'package:flutter_kvant_app/models/evaluation.dart';

void main() {
  test('calculates weighted score and grade', () {
    final scores = {
      'product': 4,
      'tech': 4,
      'research': 3,
      'communication': 3,
      'independence': 2,
      'perspectives': 2,
    };

    expect(calculateTotalScore(scores), 21);
    expect(gradeFor(21).label, 'Экспертный');
  });

  testWidgets('renders main evaluation shell', (tester) async {
    await tester.pumpWidget(const KvantoriumEvalApp());
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pump();

    expect(find.byType(TextField), findsOneWidget);
    expect(find.text('Проекты'), findsWidgets);
    expect(find.text('Добавить проект'), findsWidgets);
    expect(find.byIcon(Icons.analytics_outlined), findsOneWidget);
  });
}
