import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/common.dart';
import '../../models/profile.dart';
import '../../state/app_state.dart';

/// Paramètres (UML : UserSettings) et suppression du compte.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  UserSettings? _settings;
  final _prefs = TextEditingController();

  @override
  void initState() {
    super.initState();
    final state = context.read<AppState>();
    state.profiles.getSettings(state.student!).then((s) {
      if (!mounted) return;
      setState(() {
        _settings = s;
        _prefs.text = s.orientationPreferences;
      });
    });
  }

  @override
  void dispose() {
    _prefs.dispose();
    super.dispose();
  }

  Future<void> _update(UserSettings s, {bool toast = true}) async {
    final state = context.read<AppState>();
    setState(() => _settings = s);
    await state.profiles.updateSettings(state.student!, s);
    if (!mounted) return;
    state.refresh();
    if (toast) showToast(context, 'تسجّلت الإعدادات ✓');
  }

  Future<void> _deleteAccount() async {
    final ok = await showConfirmSheet(
      context,
      icon: Icons.delete_outline,
      title: 'تحب تمسح حسابك؟',
      message: 'باش تتمسح كل معلوماتك نهائيا : النتائج، الرغبات، الأوراق والنقاط.',
      confirmLabel: 'إي، امسح حسابي',
    );
    if (!ok || !mounted) return;
    final state = context.read<AppState>();
    Navigator.of(context).popUntil((r) => r.isFirst);
    await state.deleteAccount();
  }

  @override
  Widget build(BuildContext context) {
    final s = _settings;
    return Scaffold(
      appBar: AppBar(title: const Text('الإعدادات')),
      body: SafeArea(
        child: s == null
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.all(18),
                children: [
                  KCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        SwitchListTile(
                          title: const Text('الإشعارات', style: TextStyle(fontWeight: FontWeight.w700)),
                          subtitle: const Text('الآجال القريبة، الأخبار العاجلة ونصيحة الأسبوع.'),
                          value: s.notificationsEnabled,
                          activeTrackColor: AppColors.green,
                          onChanged: (v) => _update(s.copyWith(notificationsEnabled: v)),
                        ),
                        const Divider(indent: 16, endIndent: 16),
                        const ListTile(
                          title: Text('اللغة', style: TextStyle(fontWeight: FontWeight.w700)),
                          subtitle: Text('الدارجة التونسية (من اليمين لليسار)'),
                          trailing: Pill('ar-TN'),
                        ),
                      ],
                    ),
                  ),
                  KCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text('تفضيلات التوجيه', style: TextStyle(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 4),
                        Text('مثال : نحب نقرا في سوسة ولا تونس، نحب الإعلامية.',
                            style: Theme.of(context).textTheme.bodySmall),
                        const SizedBox(height: 8),
                        TextField(controller: _prefs, maxLines: 3),
                        const SizedBox(height: 10),
                        FilledButton(
                          onPressed: () => _update(s.copyWith(orientationPreferences: _prefs.text.trim())),
                          child: const Text('سجّل'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextButton.icon(
                    style: TextButton.styleFrom(foregroundColor: AppColors.red),
                    onPressed: _deleteAccount,
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('امسح حسابي'),
                  ),
                ],
              ),
      ),
    );
  }
}
