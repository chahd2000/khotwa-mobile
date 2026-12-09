import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/common.dart';
import '../../l10n/strings.dart';
import '../../state/app_state.dart';
import '../orientation/question_runner.dart';

/// Test de personnalité MBTI (repris du site web).
class MbtiScreen extends StatefulWidget {
  const MbtiScreen({super.key});

  @override
  State<MbtiScreen> createState() => _MbtiScreenState();
}

class _MbtiScreenState extends State<MbtiScreen> {
  bool _retake = false;

  Future<void> _done(Map<int, int> answers) async {
    final state = context.read<AppState>();
    final code = state.orientation.computeMbti(state.catalog.mbtiQuestions, answers);
    await state.profiles.saveMbti(state.student!, code);
    if (!mounted) return;
    setState(() => _retake = false);
    state.refresh();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('profile.mbti'))),
      body: SafeArea(
        child: FutureBuilder<String?>(
          key: ValueKey(state.version),
          future: state.profiles.mbtiType(state.student!),
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            final code = snap.data;
            final type = code == null
                ? null
                : state.catalog.mbtiTypes.where((t) => t.code == code).firstOrNull;
            return ListView(
              padding: const EdgeInsets.all(18),
              children: [
                KCard(
                  padding: const EdgeInsets.all(18),
                  child: type != null && !_retake
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(type.code,
                                textDirection: TextDirection.ltr,
                                style: const TextStyle(fontSize: 40, fontWeight: FontWeight.w800, color: AppColors.blue)),
                            Text(type.name.on(context), style: Theme.of(context).textTheme.titleLarge),
                            const SizedBox(height: 8),
                            Text(context.tr('mbti.careers', {'list': type.careers.on(context)})),
                            const SizedBox(height: 14),
                            OutlinedButton.icon(
                              onPressed: () => setState(() => _retake = true),
                              icon: const Icon(Icons.refresh),
                              label: Text(context.tr('results.retake')),
                            ),
                          ],
                        )
                      : QuestionRunner(questions: state.catalog.mbtiQuestions, onDone: _done),
                ),
                ExampleNote(context.tr('mbti.note')),
              ],
            );
          },
        ),
      ),
    );
  }
}
