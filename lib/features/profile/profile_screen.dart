import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/common.dart';
import '../../models/profile.dart';
import '../../state/app_state.dart';
import '../shell/page_header.dart';
import 'edit_academic_screen.dart';

/// Profil : résumé, modification des données, déconnexion.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  /// Déconnexion avec feuille de confirmation (séquence UML Profil 2/2).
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
                      Text('نصائح مقروءة : ${p.articlesRead} / ${p.articlesTotal}',
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                    ],
                  ],
                ),
              ),
              KCard(
                padding: EdgeInsets.zero,
                child: ListTile(
                  leading: const Icon(Icons.school_outlined, color: AppColors.blue),
                  title: const Text('معطياتي الدراسية', style: TextStyle(fontWeight: FontWeight.w700)),
                  trailing: const Icon(Icons.chevron_right, color: AppColors.faint),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => EditAcademicScreen(status: student.status)),
                  ),
                ),
              ),
              const ExampleNote('الإعدادات، المساعدة واختبار الشخصية باش يتزادو في المرحلة الجاية.'),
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
