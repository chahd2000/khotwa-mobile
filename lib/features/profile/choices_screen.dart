import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/common.dart';
import '../../models/specialty.dart';
import '../../state/app_state.dart';

/// Choix ordonnés (رغباتي) : 10 pour le Bac, 5 pour la Prépa.
class ChoicesScreen extends StatelessWidget {
  const ChoicesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final student = state.student!;
    final max = state.profiles.maxChoices(student.status);
    return Scaffold(
      appBar: AppBar(title: const Text('رغباتي')),
      body: SafeArea(
        child: FutureBuilder<List<String>>(
          key: ValueKey(state.version),
          future: state.profiles.choices(student),
          builder: (context, snap) {
            final ids = snap.data ?? const <String>[];
            final items = <SpecialtyMatch>[];
            for (final id in ids) {
              for (final s in state.catalog.specialties) {
                if (s.id == id) items.add(state.search.estimate(s, student.profile));
              }
            }
            return ListView(
              padding: const EdgeInsets.all(18),
              children: [
                Text('${ids.length} / $max', style: Theme.of(context).textTheme.headlineSmall),
                Text(
                  'رتّب رغباتك من الأحب للأضمن : الرغبة الأولى هي اللي تحبها أكثر، وختّم برغبات حظها أكبر.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 12),
                if (items.isEmpty)
                  const EmptyState(
                    icon: Icons.playlist_add,
                    text: 'مازال ما زدت حتى رغبة. اعمل الاختبار وزيد الاختصاصات من صفحة كل شعبة.',
                  ),
                for (var i = 0; i < items.length; i++)
                  KCard(
                    padding: const EdgeInsets.fromLTRB(12, 10, 6, 10),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 14,
                          backgroundColor: AppColors.blueSoft,
                          child: Text('${i + 1}',
                              style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.blue)),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(items[i].specialty.fullTitle, style: const TextStyle(fontWeight: FontWeight.w700)),
                              if (items[i].chance != null)
                                Text(items[i].chance!.label,
                                    style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.chance(items[i].chance!))),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'فوق',
                          onPressed: i == 0
                              ? null
                              : () async {
                                  await state.profiles.moveChoice(student, i, i - 1);
                                  state.refresh();
                                },
                          icon: const Icon(Icons.arrow_upward),
                        ),
                        IconButton(
                          tooltip: 'تحت',
                          onPressed: i == items.length - 1
                              ? null
                              : () async {
                                  await state.profiles.moveChoice(student, i, i + 1);
                                  state.refresh();
                                },
                          icon: const Icon(Icons.arrow_downward),
                        ),
                        IconButton(
                          tooltip: 'شيل',
                          onPressed: () async {
                            await state.profiles.removeChoice(student, items[i].specialty.id);
                            state.refresh();
                          },
                          icon: const Icon(Icons.close, color: AppColors.faint),
                        ),
                      ],
                    ),
                  ),
                const ExampleNote('الحظوظ هنا تقديرية، والتسجيل الرسمي للرغبات يصير في موقع التوجيه الجامعي.'),
              ],
            );
          },
        ),
      ),
    );
  }
}
