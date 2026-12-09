import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/widgets/common.dart';
import '../../models/orientation.dart';
import '../../l10n/strings.dart';
import '../../state/app_state.dart';
import 'question_runner.dart';
import 'results_screen.dart';

/// Test d'orientation (Bac ou Prépa selon le statut).
class TestScreen extends StatelessWidget {
  const TestScreen({super.key, required this.test});

  final OrientationTest test;

  Future<void> _finish(BuildContext context, Map<int, int> answers) async {
    final state = context.read<AppState>();
    final now = DateTime.now();
    final attempt = TestAttempt(
      testId: test.id,
      takenAt: now,
      answers: [
        for (final e in answers.entries) Answer(questionId: e.key, optionId: e.value, answeredAt: now),
      ],
    );
    final results = state.orientation.computeTopDomains(attempt, test, state.catalog.domains);
    attempt.results = [for (final r in results) MapEntry(r.domain.code, r.score)];
    await state.profiles.saveAttempt(state.student!, attempt);
    if (!context.mounted) return;
    state.refresh();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => ResultsScreen(test: test, attempt: attempt)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('test.title'))),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            KCard(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(alignment: AlignmentDirectional.centerStart, child: Pill.amber(context.tr('test.badge'))),
                  const SizedBox(height: 8),
                  Text(test.title.on(context), style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 14),
                  QuestionRunner(questions: test.questions, onDone: (a) => _finish(context, a)),
                ],
              ),
            ),
            ExampleNote(context.tr('test.note')),
          ],
        ),
      ),
    );
  }
}
