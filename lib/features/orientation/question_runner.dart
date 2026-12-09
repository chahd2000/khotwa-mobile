import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/common.dart';
import '../../l10n/strings.dart';
import '../../models/orientation.dart';

/// Affiche les questions une par une, avec progression et retour arrière.
/// Appelle [onDone] avec les réponses (questionId → optionId).
class QuestionRunner extends StatefulWidget {
  const QuestionRunner({super.key, required this.questions, required this.onDone});

  final List<Question> questions;
  final ValueChanged<Map<int, int>> onDone;

  @override
  State<QuestionRunner> createState() => _QuestionRunnerState();
}

class _QuestionRunnerState extends State<QuestionRunner> {
  int _i = 0;
  final Map<int, int> _answers = {};

  void _choose(AnswerOption o) {
    final q = widget.questions[_i];
    setState(() => _answers[q.id] = o.id);
    Future.delayed(const Duration(milliseconds: 180), () {
      if (!mounted) return;
      if (_i < widget.questions.length - 1) {
        setState(() => _i++);
      } else {
        widget.onDone(Map.of(_answers));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final q = widget.questions[_i];
    final total = widget.questions.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Pill.blue(context.tr('test.questionOf', {'n': _i + 1, 'total': total})),
            const Spacer(),
            if (_i > 0)
              TextButton.icon(
                onPressed: () => setState(() => _i--),
                icon: const Icon(Icons.arrow_back_rounded, size: 16),
                label: Text(context.tr('test.previous')),
              ),
          ],
        ),
        const SizedBox(height: 8),
        KProgressBar(_i / total, color: AppColors.blue),
        const SizedBox(height: 18),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: Column(
            key: ValueKey(q.id),
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(q.text.on(context), style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 14),
              for (final o in q.options)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _OptionTile(
                    text: o.text.on(context),
                    selected: _answers[q.id] == o.id,
                    onTap: () => _choose(o),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({required this.text, required this.selected, required this.onTap});

  final String text;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        selected: selected,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            decoration: BoxDecoration(
              color: selected ? AppColors.blueSoft : Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: selected ? AppColors.blue : AppColors.line, width: selected ? 2 : 1),
            ),
            child: Row(
              children: [
                Expanded(child: Text(text, style: const TextStyle(fontWeight: FontWeight.w600))),
                Icon(Icons.chevron_right, color: selected ? AppColors.blue : AppColors.faint),
              ],
            ),
          ),
        ),
      );
}
