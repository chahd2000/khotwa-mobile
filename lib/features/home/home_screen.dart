import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../orientation/riasec_card.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/content_refresh.dart';
import '../../l10n/labels.dart';
import '../../l10n/strings.dart';
import '../../models/enums.dart';
import '../../state/app_state.dart';
import '../news/news_detail_screen.dart';
import '../orientation/orientation_entry.dart';
import '../orientation/specialties_screen.dart';
import '../resources/resources_screen.dart';
import '../shell/main_shell.dart';
import '../shell/page_header.dart';
import '../tips/article_screen.dart';

/// Accueil : test d'orientation, dernière actualité, conseil de la semaine.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final student = state.student!;
    final latest = state.content.getLatestNews(1, student.status);
    final tip = state.content.getWeeklyTip(student.status);
    final hasTest = state.orientation.hasTest(student.status);
    final t = Theme.of(context).textTheme;

    return SafeArea(
      bottom: false,
      child: ContentRefresh(
        child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 16, 20, kTabBarSpace),
        children: [
          PageHeader(
            title: 'Khotwa',
            titleWidget: Row(
              children: [
                Image.asset('assets/images/logo_mark.png', height: 34),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(context.tr('home.hello', {'name': firstName(student.fullName)}),
                      style: t.headlineSmall, overflow: TextOverflow.ellipsis),
                ),
              ],
            ),
            subtitle: context.tr('app.tagline'),
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Pill.blue(context.tr(student.status.labelKey), icon: Icons.school_rounded),
              Pill(academicLine(context, student.profile), icon: Icons.analytics_outlined),
              Pill.amber(context.tr('common.points', {'n': student.points}), icon: Icons.star_rounded),
            ],
          ),
          const SizedBox(height: 18),
          _Hero(
            title: context.tr(hasTest ? 'home.heroTitle' : 'home.heroTitleLicence'),
            text: context.tr(hasTest ? 'home.heroText' : 'home.heroTextLicence'),
            button: context.tr(hasTest ? 'home.heroButton' : 'home.heroButtonLicence'),
            onTap: () => hasTest
                ? openOrientation(context)
                : MainShell.of(context).goTo(MainShellState.news, filter: 'ingenieur'),
          ),
          const SizedBox(height: 6),
          const RiasecCard(),
          // Raccourcis : Orientation, Ressources, et la progression du coffre de documents.
          FutureBuilder<Set<int>>(
            key: ValueKey('vault-${state.version}'),
            future: state.vault.checkedPapers(student),
            builder: (context, snap) {
              final p = state.vault.overallProgress(snap.data ?? const <int>{});
              return _QuickActions(
                items: [
                  (Icons.school_rounded, context.tr('home.quickSpecialties'), null,
                      () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SpecialtiesScreen()))),
                  (Icons.travel_explore_rounded, context.tr('home.quickResources'), null,
                      () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ResourcesScreen()))),
                  (Icons.folder_rounded, context.tr('tab.documents'), '${p.done}/${p.total}',
                      () => MainShell.of(context).goTo(MainShellState.documents)),
                ],
              );
            },
          ),
          SectionTitle(
            context.tr('home.latestNews'),
            action: context.tr('common.seeAll'),
            onAction: () => MainShell.of(context).goTo(MainShellState.news),
          ),
          if (latest.isEmpty)
            EmptyState(icon: Icons.event_available_outlined, text: context.tr('home.noDeadlines'))
          else
            Builder(builder: (context) {
              final n = latest.first;
              final urgent = state.content.isUrgent(n);
              final d = n.daysLeft(DateTime.now());
              return KCard(
                accent: urgent ? AppColors.red : null,
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => NewsDetailScreen(item: n))),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        if (urgent) Pill.red(context.tr('news.urgent')) else Pill.blue(n.categoryName.on(context)),
                        const Spacer(),
                        Icon(Icons.schedule_rounded, size: 15, color: urgent ? AppColors.red : AppColors.faint),
                        const SizedBox(width: 4),
                        Text(daysLeftLabel(context, d),
                            style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: urgent ? AppColors.red : AppColors.muted)),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(n.title.on(context), style: t.titleMedium),
                    const SizedBox(height: 4),
                    Text(n.summary.on(context), style: t.bodySmall, maxLines: 2, overflow: TextOverflow.ellipsis),
                  ],
                ),
              );
            }),
          SectionTitle(
            context.tr('home.weeklyTip'),
            action: context.tr('common.more'),
            onAction: () => MainShell.of(context).goTo(MainShellState.tips),
          ),
          KCard(
            color: AppColors.amberSoft,
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ArticleScreen(article: tip.article))),
            child: Row(
              children: [
                IconTile(background: Colors.white, size: 56, child: Text(tip.article.emoji, style: const TextStyle(fontSize: 26))),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(tip.article.title.on(context), style: const TextStyle(fontWeight: FontWeight.w800, height: 1.4)),
                      const SizedBox(height: 4),
                      Text('${readingLabel(context, tip.article.readingMinutes)} · ${tip.article.category.name.on(context)}',
                          style: t.bodySmall),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded, color: AppColors.amberText),
              ],
            ),
          ),
          if (student.status == StudyStatus.licence) ExampleNote(context.tr('home.licenceNote')),
        ],
        ),
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.title, required this.text, required this.button, required this.onTap});

  final String title;
  final String text;
  final String button;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          gradient: AppColors.brandGradient,
          boxShadow: const [BoxShadow(color: Color(0x331D3557), blurRadius: 26, offset: Offset(0, 12))],
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            PositionedDirectional(
              end: -30,
              bottom: -30,
              child: Opacity(opacity: 0.16, child: Image.asset('assets/images/logo_mark.png', width: 170)),
            ),
            Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: const Color(0x26FFFFFF), borderRadius: BorderRadius.circular(99)),
                    child: Text(context.tr('home.heroBadge'),
                        style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
                  ),
                  const SizedBox(height: 12),
                  Text(title,
                      style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800, height: 1.3)),
                  const SizedBox(height: 8),
                  Text(text, style: const TextStyle(color: Color(0xE6FFFFFF), fontSize: 14, height: 1.5)),
                  const SizedBox(height: 18),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppColors.navy,
                      minimumSize: const Size(48, 48),
                    ),
                    onPressed: onTap,
                    icon: const Icon(Icons.arrow_forward_rounded, size: 19),
                    label: Text(button),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
}

class _QuickActions extends StatelessWidget {
  const _QuickActions({required this.items});

  /// Icône, titre, petit texte en dessous (ex. « 8/14 ») et action.
  final List<(IconData, String, String?, VoidCallback)> items;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 8),
        // Même hauteur pour les 3 raccourcis, même si l'un a une ligne en plus.
        child: IntrinsicHeight(
          child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < items.length; i++) ...[
              if (i > 0) const SizedBox(width: 10),
              Expanded(
                child: Material(
                  color: AppColors.surface,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                    side: const BorderSide(color: AppColors.line),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: items[i].$4,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(items[i].$1, color: AppColors.blue),
                          const SizedBox(height: 6),
                          Text(items[i].$2,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5)),
                          if (items[i].$3 != null)
                            Text(items[i].$3!,
                                textDirection: TextDirection.ltr,
                                style: const TextStyle(fontSize: 11.5, color: AppColors.muted, fontWeight: FontWeight.w700)),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
          ),
        ),
      );
}
