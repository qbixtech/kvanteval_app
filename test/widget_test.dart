import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kvanteval/main.dart';
import 'package:kvanteval/models/evaluation.dart';
import 'package:kvanteval/models/kvantum.dart';
import 'package:kvanteval/services/report_builder.dart';
import 'package:kvanteval/state/app_state.dart';

void main() {
  test('calculates weighted score and grade (universal profile)', () {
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

  test('all 18 kvantum profiles keep weight sum at 6.5 (max 26)', () {
    expect(Kvantum.values.length, 18);
    expect(Kvantum.neuro.label, 'Нейроквантум');
    for (final kvantum in Kvantum.values) {
      final sum = competencies.fold<double>(
        0,
        (acc, competency) => acc + competency.weightFor(kvantum),
      );
      expect(sum, closeTo(6.5, 1e-9), reason: kvantum.id);
    }
  });

  test('kvantum weights change the total score', () {
    final scores = {
      'product': 4,
      'tech': 4,
      'research': 3,
      'communication': 3,
      'independence': 2,
      'perspectives': 3,
    };

    expect(calculateTotalScore(scores), closeTo(21.75, 1e-9));
    expect(
      calculateTotalScore(scores, kvantum: Kvantum.it),
      closeTo(22.0, 1e-9),
    );
    expect(
      calculateTotalScore(scores, kvantum: Kvantum.neuro),
      closeTo(21.5, 1e-9),
    );
  });

  test('project JSON roundtrip keeps kvantum', () {
    final project = ProjectEvaluation(
      id: '1',
      title: 'Test',
      leader: 'Ivanov',
      authors: 'Petrov',
      type: ProjectType.individual,
      teamCount: 1,
      scores: emptyScores(),
      comment: '',
      createdAt: DateTime(2026, 12, 30),
      updatedAt: DateTime(2026, 12, 30),
      kvantum: Kvantum.neuro,
    );

    final restored = ProjectEvaluation.fromJson(project.toJson());

    expect(restored.kvantum, Kvantum.neuro);
    expect(restored.title, 'Test');
    expect(restored.totalScore, 0);
  });

  test('CSV contains kvantum column and weighted formula', () {
    final project = ProjectEvaluation(
      id: '1',
      title: 'AI-агент',
      leader: 'Иванов',
      authors: 'Петров',
      type: ProjectType.team,
      teamCount: 3,
      scores: {
        'product': 4,
        'tech': 4,
        'research': 3,
        'communication': 3,
        'independence': 2,
        'perspectives': 3,
      },
      comment: '',
      createdAt: DateTime(2026, 12, 30),
      updatedAt: DateTime(2026, 12, 30),
      kvantum: Kvantum.neuro,
    );

    final csv = buildCsv([project]);

    expect(csv, contains('Квантум'));
    expect(csv, contains('Нейроквантум'));
    expect(csv, contains('×2.0'));
    expect(csv, contains('21,5'));
    expect(csv, contains('Экспертный'));
  });

  testWidgets('renders app shell and opens settings on a wide screen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final state = AppState();
    await state.load();
    await tester.pumpWidget(KvantevalApp(state: state));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Кванториум Оценка'), findsWidgets);
    expect(find.text('Проекты'), findsWidgets);

    await tester.tap(find.text('Настройки').first);
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('ОФОРМЛЕНИЕ'), findsOneWidget);
    expect(find.text('Тема'), findsOneWidget);
  });
}
