import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/common.dart';
import '../../models/enums.dart';
import '../../services/profile_service.dart';
import '../../state/app_state.dart';
import '../news/news_detail_screen.dart';
import '../shell/coming_soon_screen.dart';
import '../shell/main_shell.dart';
import '../shell/page_header.dart';
import '../tips/article_screen.dart';

/// Accueil : bouton du test, dernière actualité, conseil de la semaine.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final student = state.student!;
    final firstName = student.fullName.split(' ').first;
    final latest = state.content.getLatestNews(1, student.status);
    final tip = state.content.getWeeklyTip();
    final hasTest = student.status != StudyStatus.licence;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
        children: [
          const PageHeader(
            title: 'خطوة',
            subtitle: 'رفيقك في الحياة الجامعية',
            titleWidget: Text.rich(TextSpan(children: [
              TextSpan(
                text: 'خطوة ',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppColors.blue),
              ),
              TextSpan(text: 'Khotwa', style: TextStyle(fontSize: 13, color: AppColors.faint)),
            ])),
          ),
          Text('مرحبا، $firstName 👋', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            children: [
              Pill.blue('مسارك : ${student.status.label}'),
              Pill(ProfileService.academicLine(student.profile)),
              Pill.amber('نقاطك : ${student.points} ⭐'),
            ],
          ),
          const SizedBox(height: 14),
          _Hero(
            title: hasTest ? 'اكتشف مسارك\nمن غير توتر 🌿' : 'تبّع الفرص\nاللي تلائمك 🌿',
            text: hasTest
                ? 'اعمل الاختبار واعرف الاختصاصات اللي تلائمك، مع حظوظك في كل وحدة.'
                : 'مناظرات، ماسترات وقراية في الخارج، في بلاصة وحدة.',
            button: hasTest ? 'ابدأ اختبار التوجيه' : 'شوف المناظرات',
            onTap: () => hasTest
                ? Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const _OrientationSoon()),
                  )
                : MainShell.of(context).goTo(MainShellState.news, filter: 'ingenieur'),
          ),
          SectionTitle(
            'آخر الأخبار',
            action: 'كل الأخبار',
            onAction: () => MainShell.of(context).goTo(MainShellState.news),
          ),
          if (latest.isEmpty)
            const EmptyState(icon: Icons.event_available_outlined, text: 'ما فماش آجال قريبة لمستواك.')
          else
            Builder(builder: (context) {
              final n = latest.first;
              final urgent = state.content.isUrgent(n);
              final d = n.daysLeft(DateTime.now());
              return KCard(
                accent: urgent ? AppColors.red : null,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => NewsDetailScreen(item: n)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        if (urgent) const Pill.red('عاجل') else Pill.blue(n.categoryName),
                        const Spacer(),
                        Text(daysLeftLabel(d), style: Theme.of(context).textTheme.bodySmall),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(n.title, style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text(n.summary, style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              );
            }),
          SectionTitle(
            'نصيحة الأسبوع ✨',
            action: 'المزيد',
            onAction: () => MainShell.of(context).goTo(MainShellState.tips),
          ),
          KCard(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => ArticleScreen(article: tip.article)),
            ),
            child: Row(
              children: [
                IconTile(child: Text(tip.article.emoji, style: const TextStyle(fontSize: 22))),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(tip.article.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                      Text('${tip.article.readingLabel} قراءة · ${tip.article.category.name}',
                          style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: AppColors.faint),
              ],
            ),
          ),
          if (student.status == StudyStatus.licence)
            const ExampleNote('لطلبة الإجازة، الاختبار والاختصاصات مازالو ما تحدّدوش.'),
        ],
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
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: const LinearGradient(
            begin: AlignmentDirectional.topStart,
            end: AlignmentDirectional.bottomEnd,
            colors: [AppColors.navy, AppColors.blue],
          ),
        ),
        child: Stack(
          children: [
            const PositionedDirectional(
              end: -10,
              bottom: -20,
              child: Icon(Icons.explore_outlined, size: 110, color: Color(0x1AFFFFFF)),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('خطوة صغيرة، فرق كبير', style: TextStyle(color: Color(0xCCFFFFFF), fontSize: 12)),
                const SizedBox(height: 6),
                Text(title,
                    style: const TextStyle(
                        color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800, height: 1.5)),
                const SizedBox(height: 6),
                Text(text, style: const TextStyle(color: Color(0xDDFFFFFF), fontSize: 13)),
                const SizedBox(height: 14),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.navy,
                    minimumSize: const Size(48, 44),
                  ),
                  onPressed: onTap,
                  icon: const Icon(Icons.arrow_forward, size: 18),
                  label: Text(button),
                ),
              ],
            ),
          ],
        ),
      );
}

/// Le test d'orientation et les spécialités arrivent dans la deuxième moitié.
class _OrientationSoon extends StatelessWidget {
  const _OrientationSoon();

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('اختبار التوجيه')),
        body: const ComingSoonScreen(
          title: 'اختبار التوجيه 🧭',
          subtitle: 'اعرف الاختصاصات اللي تلائمك.',
          icon: Icons.explore_outlined,
          planned: [
            'اختبار للباك (أحسن 5 شعب) وللتحضيرية (أحسن 3)',
            'الاختصاصات حسب الولاية والمدينة',
            'حظوظك : مضمون، ممكن برشا، مش مضمون، صعيب',
            'رغباتي : ترتيب الاختيارات',
          ],
        ),
      );
}
