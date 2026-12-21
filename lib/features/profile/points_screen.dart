import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/config/app_config.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/common.dart';
import '../../l10n/strings.dart';
import '../../services/reward_service.dart';
import '../../state/app_state.dart';
import '../chat/chat_screen.dart';
import '../orientation/riasec_screen.dart';
import '../shell/main_shell.dart';

/// Vérifie les récompenses gagnées et affiche « Bravo ! +X points ».
Future<void> celebrateRewards(BuildContext context) async {
  final state = context.read<AppState>();
  final won = await state.checkRewards();
  if (won.isEmpty || !context.mounted) return;
  final points = won.fold<int>(0, (sum, k) => sum + _pointsFor(k));
  showToast(context, context.tr('reward.won', {'n': points}), icon: Icons.emoji_events_rounded);
}

int _pointsFor(String key) => switch (key) {
      'riasec' => RewardService.riasecPoints,
      'news_saved' => RewardService.newsSavedPoints,
      'chat' => RewardService.chatPoints,
      _ => key.startsWith('dossier_') ? RewardService.dossierPoints : 0,
    };

/// Mes points : niveau, badge, comment gagner des points.
class PointsScreen extends StatefulWidget {
  const PointsScreen({super.key, required this.goToTab});

  /// Ouvre un onglet de l'app (Conseils, Actualités, Documents…).
  final void Function(int tab) goToTab;

  @override
  State<PointsScreen> createState() => _PointsScreenState();
}

class _PointsScreenState extends State<PointsScreen> {
  @override
  void initState() {
    super.initState();
    // Donne les points des actions déjà faites avant l'arrivée des badges.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) celebrateRewards(context);
    });
  }

  void _tab(int tab) {
    Navigator.pop(context);
    widget.goToTab(tab);
  }

  void _open(Widget w) => Navigator.push(context, MaterialPageRoute(builder: (_) => w));

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final student = state.student!;
    final points = student.points;
    final level = RewardService.levelFor(points);
    final next = RewardService.nextLevel(points);
    final t = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('reward.title'))),
      body: SafeArea(
        child: FutureBuilder<(Set<String>, int, Set<int>)>(
          key: ValueKey(state.version),
          future: () async {
            final earned = await state.rewards.earned(student);
            final reads = (await state.profiles.getProfile(student)).articlesRead;
            final checked = await state.vault.checkedPapers(student);
            return (earned, reads, checked);
          }(),
          builder: (context, snap) {
            final earned = snap.data?.$1 ?? const <String>{};
            final reads = snap.data?.$2 ?? 0;
            final checked = snap.data?.$3 ?? const <int>{};
            final dossiers = state.vault.getCategories();
            final dossiersDone = dossiers.where((c) => state.vault.categoryProgress(c, checked).complete).length;

            return ListView(
              padding: const EdgeInsets.all(18),
              children: [
                // ---- Niveau actuel ----
                Container(
                  padding: const EdgeInsets.all(20),
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(gradient: AppColors.brandGradient, borderRadius: BorderRadius.circular(26)),
                  child: Column(
                    children: [
                      Text(level.emoji, style: const TextStyle(fontSize: 46)),
                      const SizedBox(height: 6),
                      Text(context.tr('reward.level.${level.key}'),
                          style: const TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 2),
                      Text(context.tr('common.points', {'n': points}),
                          style: const TextStyle(color: Color(0xE6FFFFFF), fontSize: 14, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 14),
                      KProgressBar(RewardService.progressToNext(points),
                          color: const Color(0xFF6EE7B7), track: const Color(0x40FFFFFF)),
                      const SizedBox(height: 8),
                      Text(
                        next == null
                            ? context.tr('reward.max')
                            : context.tr('reward.toNext', {
                                'n': next.minPoints - points,
                                'level': '${next.emoji} ${context.tr('reward.level.${next.key}')}',
                              }),
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white, fontSize: 13),
                      ),
                    ],
                  ),
                ),

                // ---- Comment gagner des points ----
                SectionTitle(context.tr('reward.howTitle')),
                _Earn(
                  icon: Icons.menu_book_rounded,
                  label: context.tr('reward.earn.tips'),
                  points: '+${AppConfig.pointsPerArticle}',
                  status: '$reads/${state.content.articlesFor(student.status).length}',
                  done: reads >= state.content.articlesFor(student.status).length,
                  onTap: () => _tab(MainShellState.tips),
                ),
                _Earn(
                  icon: Icons.psychology_alt_outlined,
                  label: context.tr('reward.earn.riasec'),
                  points: '+${RewardService.riasecPoints}',
                  done: earned.contains('riasec'),
                  onTap: () => _open(const RiasecScreen(startTest: true)),
                ),
                _Earn(
                  icon: Icons.folder_rounded,
                  label: context.tr('reward.earn.dossier'),
                  points: '+${RewardService.dossierPoints}',
                  status: '$dossiersDone/${dossiers.length}',
                  done: dossiersDone >= dossiers.length,
                  onTap: () => _tab(MainShellState.documents),
                ),
                _Earn(
                  icon: Icons.bookmark_add_rounded,
                  label: context.tr('reward.earn.news'),
                  points: '+${RewardService.newsSavedPoints}',
                  done: earned.contains('news_saved'),
                  onTap: () => _tab(MainShellState.news),
                ),
                if (state.chat != null)
                  _Earn(
                    icon: Icons.support_agent_rounded,
                    label: context.tr('reward.earn.chat'),
                    points: '+${RewardService.chatPoints}',
                    done: earned.contains('chat'),
                    onTap: () => _open(const ChatScreen()),
                  ),

                // ---- Badges ----
                SectionTitle(context.tr('reward.badgesTitle')),
                for (final l in RewardService.levels)
                  Opacity(
                    opacity: points >= l.minPoints ? 1 : 0.45,
                    child: KCard(
                      child: Row(
                        children: [
                          Text(l.emoji, style: const TextStyle(fontSize: 30)),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(context.tr('reward.level.${l.key}'),
                                    style: const TextStyle(fontWeight: FontWeight.w800)),
                                Text(context.tr('reward.level.${l.key}.text'), style: t.bodySmall),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          points >= l.minPoints
                              ? const Icon(Icons.check_circle_rounded, color: AppColors.green)
                              : Text('${l.minPoints}',
                                  textDirection: TextDirection.ltr,
                                  style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.muted)),
                        ],
                      ),
                    ),
                  ),
                ExampleNote(context.tr('reward.note')),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Une façon de gagner des points.
class _Earn extends StatelessWidget {
  const _Earn({
    required this.icon,
    required this.label,
    required this.points,
    required this.done,
    required this.onTap,
    this.status,
  });

  final IconData icon;
  final String label;
  final String points;
  final bool done;
  final VoidCallback onTap;

  /// Avancement, ex. « 2/9 ».
  final String? status;

  @override
  Widget build(BuildContext context) => KCard(
        onTap: onTap,
        child: Row(
          children: [
            IconTile(
              background: done ? AppColors.greenSoft : AppColors.blueSoft,
              size: 46,
              child: Icon(done ? Icons.check_rounded : icon, color: done ? AppColors.green : AppColors.blue),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: const TextStyle(fontWeight: FontWeight.w700, height: 1.35)),
                  if (status != null)
                    Text(status!, textDirection: TextDirection.ltr, style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Pill.amber(points, icon: Icons.star_rounded),
          ],
        ),
      );
}
