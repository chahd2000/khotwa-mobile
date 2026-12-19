import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/content_refresh.dart';
import '../../l10n/strings.dart';
import '../../state/app_state.dart';
import '../shell/main_shell.dart';
import '../shell/page_header.dart';
import 'checklist_screen.dart';

/// Coffre de documents : progression globale et par dossier.
class VaultScreen extends StatelessWidget {
  const VaultScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return SafeArea(
      bottom: false,
      child: FutureBuilder<Set<int>>(
        key: ValueKey(state.version),
        future: state.vault.checkedPapers(state.student!),
        builder: (context, snap) {
          final checked = snap.data ?? const <int>{};
          final overall = state.vault.overallProgress(checked);
          final pct = (overall.percent() * 100).round();
          return ContentRefresh(
              child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 16, 20, kTabBarSpace),
            children: [
              PageHeader(title: context.tr('docs.title'), subtitle: context.tr('docs.subtitle')),
              Container(
                margin: const EdgeInsets.only(bottom: 18),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: AppColors.brandGradient,
                  borderRadius: BorderRadius.circular(26),
                  boxShadow: const [BoxShadow(color: Color(0x331D3557), blurRadius: 24, offset: Offset(0, 10))],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(context.tr('docs.overall'), style: const TextStyle(color: Color(0xCCFFFFFF), fontSize: 13)),
                          const SizedBox(height: 4),
                          Text(context.tr('docs.count', {'done': overall.done, 'total': overall.total}),
                              style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
                          const SizedBox(height: 12),
                          KProgressBar(overall.percent(), color: const Color(0xFF6EE7B7), track: const Color(0x40FFFFFF)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Container(
                      width: 70,
                      height: 70,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(color: Color(0x26FFFFFF), shape: BoxShape.circle),
                      child: Text('$pct%',
                          textDirection: TextDirection.ltr,
                          style: const TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w800)),
                    ),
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
                              background: p.complete ? AppColors.greenSoft : AppColors.surfaceAlt,
                              size: 54,
                              child: Text(c.icon, style: const TextStyle(fontSize: 24)),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(c.name.on(context), style: const TextStyle(fontWeight: FontWeight.w800, height: 1.35)),
                                  const SizedBox(height: 2),
                                  Text(c.description.on(context),
                                      style: Theme.of(context).textTheme.bodySmall,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            p.complete
                                ? const Icon(Icons.check_circle_rounded, color: AppColors.green, size: 26)
                                : Text('${p.done}/${p.total}',
                                    textDirection: TextDirection.ltr,
                                    style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.muted)),
                          ],
                        ),
                        const SizedBox(height: 12),
                        KProgressBar(p.percent()),
                      ],
                    ),
                  );
                }),
              ExampleNote(context.tr('docs.note')),
            ],
          ),
            );
        },
      ),
    );
  }
}
