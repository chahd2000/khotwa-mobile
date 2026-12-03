import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/common.dart';
import '../../models/enums.dart';
import '../../models/profile.dart';
import '../../state/app_state.dart';
import '../orientation/orientation_entry.dart';
import '../shell/page_header.dart';
import 'choices_screen.dart';
import 'edit_academic_screen.dart';
import 'favorites_screen.dart';
import 'help_screen.dart';
import 'mbti_screen.dart';
import 'settings_screen.dart';

/// Profil : résumé, raccourcis, paramètres, aide, déconnexion.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _logout(BuildContext context) async {
    final ok = await showConfirmSheet(
      context,
      title: 'تحب تخرج من حسابك؟',
      message: 'معلوماتك تبقى محفوظة. كي ترجع، باش نبعثولك كود جديد في الإيميل.',
      confirmLabel: 'إي، اخرج',
    );
    if (!ok || !context.mounted) return;
    await context.read<AppState>().logout();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final student = state.student!;
    void open(Widget w) => Navigator.push(context, MaterialPageRoute(builder: (_) => w));

    return SafeArea(
      child: FutureBuilder<ProfileSummary>(
        key: ValueKey(state.version),
        future: state.profiles.getProfile(student),
        builder: (context, snap) {
          final p = snap.data;
          return ListView(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
            children: [
              const PageHeader(title: 'حسابي 👤', subtitle: 'ملفك الشخصي'),
              KCard(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Container(
                      width: 76,
                      height: 76,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(colors: [AppColors.blue, AppColors.navy]),
                      ),
                      child: const Center(child: Text('🎓', style: TextStyle(fontSize: 34))),
                    ),
                    const SizedBox(height: 10),
                    Text(student.fullName, style: Theme.of(context).textTheme.titleLarge),
                    Text(student.email,
                        textDirection: TextDirection.ltr, style: Theme.of(context).textTheme.bodySmall),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      alignment: WrapAlignment.center,
                      children: [
                        Pill.blue(student.status.label),
                        if (p != null) Pill(p.academicLine),
                        Pill.amber('نقاطك : ${student.points} ⭐'),
                      ],
                    ),
                    if (p != null) ...[
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          _Stat(value: '${p.articlesRead}/${p.articlesTotal}', label: 'نصائح مقروءة'),
                          _Stat(value: '${p.documentsPercent}%', label: 'أوراق جاهزة'),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              KCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    _Row(
                      icon: Icons.school_outlined,
                      label: 'معطياتي الدراسية',
                      onTap: () => open(EditAcademicScreen(status: student.status)),
                    ),
                    if (student.status != StudyStatus.licence) ...[
                      _Row(icon: Icons.explore_outlined, label: 'اختبار التوجيه ونتائجي', onTap: () => openOrientation(context)),
                      _Row(icon: Icons.format_list_numbered, label: 'رغباتي', onTap: () => open(const ChoicesScreen())),
                    ],
                    _Row(icon: Icons.bookmark_border, label: 'الآجال المحفوظة', onTap: () => open(const FavoritesScreen())),
                    _Row(icon: Icons.psychology_outlined, label: 'شخصيتي (MBTI)', onTap: () => open(const MbtiScreen())),
                  ],
                ),
              ),
              KCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    _Row(icon: Icons.tune, label: 'الإعدادات والإشعارات', onTap: () => open(const SettingsScreen())),
                    _Row(icon: Icons.help_outline, label: 'المساعدة', onTap: () => open(const HelpScreen()), last: true),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              FilledButton.icon(
                style: FilledButton.styleFrom(backgroundColor: AppColors.red),
                onPressed: () => _logout(context),
                icon: const Icon(Icons.logout_rounded),
                label: const Text('تسجيل الخروج'),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => Expanded(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14)),
          child: Column(
            children: [
              Text(value,
                  textDirection: TextDirection.ltr,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.blue)),
              Text(label, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
      );
}

class _Row extends StatelessWidget {
  const _Row({required this.icon, required this.label, required this.onTap, this.last = false});

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool last;

  @override
  Widget build(BuildContext context) => Column(
        children: [
          ListTile(
            leading: Icon(icon, color: AppColors.blue),
            title: Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
            trailing: const Icon(Icons.chevron_right, color: AppColors.faint),
            onTap: onTap,
          ),
          if (!last) const Divider(indent: 16, endIndent: 16),
        ],
      );
}
