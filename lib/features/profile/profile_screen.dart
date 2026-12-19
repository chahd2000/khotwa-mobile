import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../orientation/riasec_screen.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/common.dart';
import '../../l10n/labels.dart';
import '../../l10n/language_picker.dart';
import '../../l10n/locale_controller.dart';
import '../../l10n/strings.dart';
import '../../models/enums.dart';
import '../../models/profile.dart';
import '../../state/app_state.dart';
import '../orientation/orientation_entry.dart';
import '../resources/resources_screen.dart';
import '../../services/reward_service.dart';
import '../../services/riasec_service.dart';
import '../shell/main_shell.dart';
import '../shell/page_header.dart';
import 'choices_screen.dart';
import 'edit_academic_screen.dart';
import 'favorites_screen.dart';
import 'help_screen.dart';
import 'points_screen.dart';
import 'read_tips_screen.dart';
import 'settings_screen.dart';

/// Profil : résumé, raccourcis, paramètres, aide, déconnexion.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _logout(BuildContext context) async {
    final ok = await showConfirmSheet(
      context,
      title: context.tr('logout.title'),
      message: context.tr('logout.message'),
      confirmLabel: context.tr('logout.confirm'),
    );
    if (!ok || !context.mounted) return;
    await context.read<AppState>().logout();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final lang = context.watch<LocaleController>().effective;
    final student = state.student!;
    void open(Widget w) => Navigator.push(context, MaterialPageRoute(builder: (_) => w));
    final name = student.fullName.trim();
    final initials = name.isEmpty ? '?' : name.substring(0, 1).toUpperCase();

    return SafeArea(
      bottom: false,
      child: FutureBuilder<ProfileSummary>(
        key: ValueKey(state.version),
        future: state.profiles.getProfile(student),
        builder: (context, snap) {
          final p = snap.data;
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, kTabBarSpace),
            children: [
              PageHeader(title: context.tr('profile.title'), subtitle: context.tr('profile.subtitle')),
              Container(
                padding: const EdgeInsets.all(20),
                margin: const EdgeInsets.only(bottom: 14),
                decoration: BoxDecoration(
                  gradient: AppColors.brandGradient,
                  borderRadius: BorderRadius.circular(26),
                  boxShadow: const [BoxShadow(color: Color(0x331D3557), blurRadius: 24, offset: Offset(0, 10))],
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 64,
                          height: 64,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22)),
                          child: Text(initials,
                              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: AppColors.navy)),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(student.fullName,
                                  style: const TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w800)),
                              Text(student.email,
                                  textDirection: TextDirection.ltr,
                                  style: const TextStyle(color: Color(0xCCFFFFFF), fontSize: 13)),
                              const SizedBox(height: 6),
                              Wrap(spacing: 6, runSpacing: 6, children: [
                                _GlassPill(context.tr(student.status.labelKey)),
                                _GlassPill(academicLine(context, student.profile)),
                                // Code RIASEC, s'il a fait le test.
                                FutureBuilder<RiasecResult?>(
                                  future: state.riasec?.latest().catchError((_) => null) ?? Future.value(null),
                                  builder: (context, snap) => snap.data == null
                                      ? const SizedBox.shrink()
                                      : _GlassPill('RIASEC ${snap.data!.code}'),
                                ),
                              ]),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        // Points → niveau et badges.
                        _Stat(
                          value: '${student.points}',
                          label: '${RewardService.levelFor(student.points).emoji} ${context.tr('profile.points')}',
                          icon: Icons.star_rounded,
                          onTap: () => open(PointsScreen(goToTab: MainShell.of(context).goTo)),
                        ),
                        // Conseils lus → la liste des conseils lus (ou l'onglet Conseils s'il n'y en a aucun).
                        _Stat(
                          value: p == null ? '–' : '${p.articlesRead}/${p.articlesTotal}',
                          label: context.tr('profile.tipsRead'),
                          icon: Icons.menu_book_rounded,
                          onTap: () => (p?.articlesRead ?? 0) == 0
                              ? MainShell.of(context).goTo(MainShellState.tips)
                              : open(ReadTipsScreen(openAllTips: () => MainShell.of(context).goTo(MainShellState.tips))),
                        ),
                        // Papiers prêts → l'onglet Documents (avancement de chaque dossier).
                        _Stat(
                          onTap: () => MainShell.of(context).goTo(MainShellState.documents),
                          value: p == null ? '–' : '${p.documentsPercent}%',
                          label: context.tr('profile.docsReady'),
                          icon: Icons.folder_rounded,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              _Group(children: [
                _Row(
                    icon: Icons.school_outlined,
                    label: context.tr('profile.academic'),
                    onTap: () => open(EditAcademicScreen(status: student.status))),
                if (student.status != StudyStatus.licence) ...[
                  _Row(
                      icon: Icons.explore_outlined,
                      label: context.tr('profile.orientation'),
                      onTap: () => openOrientation(context)),
                  _Row(
                      icon: Icons.format_list_numbered_rounded,
                      label: context.tr('profile.choices'),
                      onTap: () => open(const ChoicesScreen())),
                ],
                _Row(
                    icon: Icons.bookmark_border_rounded,
                    label: context.tr('profile.saved'),
                    onTap: () => open(const FavoritesScreen())),
                _Row(icon: Icons.psychology_outlined, label: context.tr('profile.riasec'), onTap: () => open(const RiasecScreen())),
                _Row(
                    icon: Icons.travel_explore_rounded,
                    label: context.tr('profile.resources'),
                    onTap: () => open(const ResourcesScreen())),
              ]),
              _Group(children: [
                _Row(
                  icon: Icons.language_rounded,
                  label: context.tr('profile.language'),
                  trailing: lang.nativeName,
                  onTap: () => showLanguageSheet(context),
                ),
                _Row(icon: Icons.tune_rounded, label: context.tr('profile.settings'), onTap: () => open(const SettingsScreen())),
                _Row(icon: Icons.help_outline_rounded, label: context.tr('profile.help'), onTap: () => open(const HelpScreen())),
              ]),
              const SizedBox(height: 4),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.red,
                  side: const BorderSide(color: AppColors.redSoft, width: 1.4),
                ),
                onPressed: () => _logout(context),
                icon: const Icon(Icons.logout_rounded),
                label: Text(context.tr('logout.button')),
              ),
              const SizedBox(height: 10),
              Center(
                child: Text(context.tr(state.isCloud ? 'profile.cloud' : 'profile.local'),
                    style: Theme.of(context).textTheme.bodySmall),
              ),
              Center(
                child: Text(context.tr('content.${state.contentSource.name}'),
                    style: Theme.of(context).textTheme.bodySmall),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _GlassPill extends StatelessWidget {
  const _GlassPill(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
        decoration: BoxDecoration(color: const Color(0x2EFFFFFF), borderRadius: BorderRadius.circular(99)),
        child: Text(text, style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w700)),
      );
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label, required this.icon, required this.onTap});

  final String value;
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Expanded(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Material(
            color: const Color(0x1FFFFFFF),
            borderRadius: BorderRadius.circular(16),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
          child: Column(
            children: [
              Icon(icon, color: Colors.white, size: 18),
              const SizedBox(height: 4),
              Text(value,
                  textDirection: TextDirection.ltr,
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: Colors.white)),
              Text(label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 11.5, color: Color(0xCCFFFFFF))),
            ],
          ),
              ),
            ),
          ),
        ),
      );
}

class _Group extends StatelessWidget {
  const _Group({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => KCard(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Column(
          children: [
            for (var i = 0; i < children.length; i++) ...[
              children[i],
              if (i < children.length - 1) const Divider(indent: 64, endIndent: 16),
            ],
          ],
        ),
      );
}

class _Row extends StatelessWidget {
  const _Row({required this.icon, required this.label, required this.onTap, this.trailing});

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final String? trailing;

  @override
  Widget build(BuildContext context) => ListTile(
        leading: IconTile(background: AppColors.blueSoft, size: 38, child: Icon(icon, color: AppColors.blue, size: 19)),
        title: Text(label),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (trailing != null) Text(trailing!, style: Theme.of(context).textTheme.bodySmall),
            const Icon(Icons.chevron_right_rounded, color: AppColors.faint),
          ],
        ),
        onTap: onTap,
      );
}
