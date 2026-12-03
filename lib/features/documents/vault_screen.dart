import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/common.dart';
import '../../state/app_state.dart';
import '../shell/page_header.dart';
import 'checklist_screen.dart';

/// Coffre de documents : progression globale et par catégorie.
class VaultScreen extends StatelessWidget {
  const VaultScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return SafeArea(
      child: FutureBuilder<Set<int>>(
        key: ValueKey(state.version),
        future: state.vault.checkedPapers(state.student!),
        builder: (context, snap) {
          final checked = snap.data ?? const <int>{};
          final overall = state.vault.overallProgress(checked);
          return ListView(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
            children: [
              const PageHeader(title: 'خزنة الوثائق 🗂️', subtitle: 'حضّر أوراقك الإدارية خطوة بخطوة.'),
              Container(
                margin: const EdgeInsets.only(bottom: 14),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: AppColors.navy, borderRadius: BorderRadius.circular(20)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('تقدّمك الكلّي', style: TextStyle(color: Color(0xBFFFFFFF), fontSize: 12)),
                              Text('${overall.done} / ${overall.total} وثيقة',
                                  style: const TextStyle(
                                      color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
                            ],
                          ),
                        ),
                        const Icon(Icons.fact_check_outlined, color: Color(0xB3FFFFFF), size: 32),
                      ],
                    ),
                    const SizedBox(height: 12),
                    KProgressBar(overall.percent(), color: const Color(0xFF6EE7B7), track: const Color(0x59FFFFFF)),
                  ],
                ),
              ),
              for (final c in state.vault.getCategories())
                Builder(builder: (context) {
                  final p = state.vault.categoryProgress(c, checked);
                  return KCard(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => ChecklistScreen(categoryId: c.id)),
                    ),
                    child: Column(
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
                                  Text(c.name, style: const TextStyle(fontWeight: FontWeight.w800)),
                                  Text(c.description,
                                      style: Theme.of(context).textTheme.bodySmall,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis),
                                ],
                              ),
                            ),
                            Text('${p.done}/${p.total}',
                                textDirection: TextDirection.ltr,
                                style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    color: p.complete ? AppColors.green : AppColors.muted)),
                          ],
                        ),
                        const SizedBox(height: 10),
                        KProgressBar(p.percent()),
                        if (p.complete)
                          const Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: Padding(
                              padding: EdgeInsets.only(top: 6),
                              child: Pill.green('الملف جاهز ✅'),
                            ),
                          ),
                      ],
                    ),
                  );
                }),
              const ExampleNote(
                  'تنبيه : القوائم والمعاليم في التطبيق أمثلة. تثبّت من الشروط الرسمية قبل أي إجراء.'),
            ],
          );
        },
      ),
    );
  }
}
