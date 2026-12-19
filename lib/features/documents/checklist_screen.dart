import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/source_card.dart';
import '../../l10n/strings.dart';
import '../../state/app_state.dart';
import '../profile/points_screen.dart';

/// Liste des pièces d'un dossier, à cocher, avec les infos administratives.
class ChecklistScreen extends StatelessWidget {
  const ChecklistScreen({super.key, required this.categoryId});

  final int categoryId;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final c = state.vault.getCategory(categoryId);
    final info = c.adminInfo;
    final t = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(c.name.on(context), maxLines: 1, overflow: TextOverflow.ellipsis)),
      body: SafeArea(
        child: FutureBuilder<Set<int>>(
          key: ValueKey(state.version),
          future: state.vault.checkedPapers(state.student!),
          builder: (context, snap) {
            final checked = snap.data ?? const <int>{};
            final p = state.vault.categoryProgress(c, checked);
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
              children: [
                Row(
                  children: [
                    IconTile(
                      background: p.complete ? AppColors.greenSoft : AppColors.blueSoft,
                      size: 60,
                      child: Text(c.icon, style: const TextStyle(fontSize: 28)),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(c.name.on(context), style: t.titleLarge),
                          Text(context.tr('docs.done', {'done': p.done, 'total': p.total}), style: t.bodySmall),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                KProgressBar(p.percent(), height: 10),
                const SizedBox(height: 16),
                Text(c.intro.on(context), style: t.bodyMedium?.copyWith(color: AppColors.muted)),
                const SizedBox(height: 16),
                KCard(
                  padding: const EdgeInsets.fromLTRB(8, 14, 8, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: Text(context.tr('docs.toPrepare'), style: t.titleMedium),
                      ),
                      const SizedBox(height: 6),
                      for (final paper in c.papers)
                        CheckboxListTile(
                          controlAffinity: ListTileControlAffinity.leading,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          value: checked.contains(paper.id),
                          onChanged: (v) async {
                            await state.vault.toggleItem(state.student!, paper, v ?? false);
                            state.refresh();
                            final after = state.vault.categoryProgress(
                              c,
                              v == true ? ({...checked, paper.id}) : (checked.difference({paper.id})),
                            );
                            if (after.complete && context.mounted) {
                              showToast(context, context.tr('docs.ready'), icon: Icons.celebration_rounded);
                              await Future<void>.delayed(const Duration(milliseconds: 1800));
                              if (context.mounted) await celebrateRewards(context); // +20 points par dossier complet
                            }
                          },
                          title: Text(
                            paper.label.on(context),
                            style: checked.contains(paper.id)
                                ? const TextStyle(decoration: TextDecoration.lineThrough, color: AppColors.faint)
                                : const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                    ],
                  ),
                ),
                if (info.items.isNotEmpty)
                  KCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(context.tr('docs.info'), style: t.titleMedium),
                        const SizedBox(height: 10),
                        for (final x in info.items)
                          Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(color: AppColors.surfaceAlt, borderRadius: BorderRadius.circular(14)),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(x.label.on(context), style: t.bodySmall),
                                const SizedBox(height: 2),
                                Text(x.text.on(context), style: const TextStyle(fontWeight: FontWeight.w700)),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                SourceCard(
                  label: info.sourceLabel?.on(context) ?? context.tr('source.official'),
                  url: info.officialSourceUrl,
                  checkedAt: info.updatedAt,
                ),
                ExampleNote(context.tr('docs.detailNote')),
              ],
            );
          },
        ),
      ),
    );
  }
}
