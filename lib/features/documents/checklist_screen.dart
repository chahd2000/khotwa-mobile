import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/common.dart';
import '../../state/app_state.dart';

/// Liste des pièces d'une catégorie, à cocher, avec les infos administratives.
class ChecklistScreen extends StatelessWidget {
  const ChecklistScreen({super.key, required this.categoryId});

  final int categoryId;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final c = state.vault.getCategory(categoryId);
    final info = c.adminInfo;
    return Scaffold(
      appBar: AppBar(title: Text(c.name, maxLines: 1, overflow: TextOverflow.ellipsis)),
      body: SafeArea(
        child: FutureBuilder<Set<int>>(
          key: ValueKey(state.version),
          future: state.vault.checkedPapers(state.student!),
          builder: (context, snap) {
            final checked = snap.data ?? const <int>{};
            final p = state.vault.categoryProgress(c, checked);
            return ListView(
              padding: const EdgeInsets.all(18),
              children: [
                KCard(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          IconTile(
                            background: p.complete ? AppColors.greenSoft : AppColors.blueSoft,
                            child: Text(c.icon, style: const TextStyle(fontSize: 22)),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(c.name, style: Theme.of(context).textTheme.titleLarge),
                                Text('${p.done} / ${p.total} مكتملة', style: Theme.of(context).textTheme.bodySmall),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      KProgressBar(p.percent()),
                      const SizedBox(height: 12),
                      Text(c.intro, style: Theme.of(context).textTheme.bodyMedium),
                      const SizedBox(height: 14),
                      Text('الوثائق اللي لازمك تحضّرها (علّم اللي حضّرتها) :',
                          style: Theme.of(context).textTheme.titleMedium),
                      for (final paper in c.papers)
                        CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          controlAffinity: ListTileControlAffinity.leading,
                          value: checked.contains(paper.id),
                          onChanged: (v) async {
                            await state.vault.toggleItem(state.student!, paper, v ?? false);
                            state.refresh();
                            final after = state.vault.categoryProgress(
                              c,
                              v == true ? ({...checked, paper.id}) : (checked.difference({paper.id})),
                            );
                            if (after.complete && context.mounted) showToast(context, 'الملف جاهز بالكامل ✅');
                          },
                          title: Text(
                            paper.label,
                            style: checked.contains(paper.id)
                                ? const TextStyle(
                                    decoration: TextDecoration.lineThrough, color: AppColors.faint)
                                : null,
                          ),
                        ),
                    ],
                  ),
                ),
                if (info.items.isNotEmpty || info.officialSourceUrl != null || info.sourceLabel != null)
                  KCard(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('معلومات إضافية', style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: 6),
                        for (final x in info.items)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(
                                  width: 110,
                                  child: Text(x.label, style: Theme.of(context).textTheme.bodySmall),
                                ),
                                Expanded(child: Text(x.text, style: const TextStyle(fontWeight: FontWeight.w700))),
                              ],
                            ),
                          ),
                        const Divider(height: 20),
                        Text(
                          info.updatedAt != null
                              ? 'المصدر الرسمي · تم التثبّت منو بتاريخ ${formatDate(info.updatedAt!)}'
                              : 'المصدر الرسمي · مازال ما تثبّتناش من التاريخ',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(height: 6),
                        OutlinedButton.icon(
                          onPressed: () async {
                            final url = info.officialSourceUrl;
                            if (url == null) {
                              showToast(context, 'الرابط الرسمي مازال ما تزادش.');
                              return;
                            }
                            await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
                          },
                          icon: const Icon(Icons.open_in_new),
                          label: Text(info.sourceLabel ?? 'المصدر الرسمي'),
                        ),
                      ],
                    ),
                  ),
                const ExampleNote('المعلومات الإدارية تتبدّل. راجع الجهة الرسمية المختصّة قبل ما تحضّر الملف.'),
              ],
            );
          },
        ),
      ),
    );
  }
}
