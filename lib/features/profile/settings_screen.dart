import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/common.dart';
import '../../l10n/language_picker.dart';
import '../../l10n/locale_controller.dart';
import '../../l10n/strings.dart';
import '../../models/profile.dart';
import '../../services/auth_service.dart';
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
    _load();
  }

  Future<void> _load() async {
    final state = context.read<AppState>();
    UserSettings s;
    try {
      s = await state.profiles.getSettings(state.student!);
    } catch (_) {
      s = const UserSettings();
    }
    if (!mounted) return;
    setState(() {
      _settings = s;
      _prefs.text = s.orientationPreferences;
    });
  }

  @override
  void dispose() {
    _prefs.dispose();
    super.dispose();
  }

  Future<void> _update(UserSettings s) async {
    final state = context.read<AppState>();
    setState(() => _settings = s);
    await state.profiles.updateSettings(state.student!, s);
    if (!mounted) return;
    state.refresh();
    showToast(context, context.tr('settings.saved'));
  }

  Future<void> _deleteAccount() async {
    final ok = await showConfirmSheet(
      context,
      icon: Icons.delete_outline_rounded,
      title: context.tr('delete.title'),
      message: context.tr('delete.message'),
      confirmLabel: context.tr('delete.confirm'),
    );
    if (!ok || !mounted) return;
    final state = context.read<AppState>();
    final messenger = ScaffoldMessenger.of(context);
    final errorText = context.tr('err.network');
    Navigator.of(context).popUntil((r) => r.isFirst);
    try {
      await state.deleteAccount();
    } on AuthException catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(errorText)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = _settings;
    final lang = context.watch<LocaleController>().effective;
    final t = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('settings.title'))),
      body: SafeArea(
        child: s == null
            ? const Loading()
            : ListView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
                children: [
                  KCard(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Column(
                      children: [
                        SwitchListTile(
                          secondary: const IconTile(
                            background: AppColors.blueSoft,
                            size: 38,
                            child: Icon(Icons.notifications_none_rounded, color: AppColors.blue, size: 19),
                          ),
                          title: Text(context.tr('settings.notifications')),
                          subtitle: Text(context.tr('settings.notificationsText'), style: t.bodySmall),
                          value: s.notificationsEnabled,
                          onChanged: (v) => _update(s.copyWith(notificationsEnabled: v)),
                        ),
                        const Divider(indent: 64, endIndent: 16),
                        ListTile(
                          leading: const IconTile(
                            background: AppColors.blueSoft,
                            size: 38,
                            child: Icon(Icons.language_rounded, color: AppColors.blue, size: 19),
                          ),
                          title: Text(context.tr('profile.language')),
                          subtitle: Text(lang.nativeName, style: t.bodySmall),
                          trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.faint),
                          onTap: () => showLanguageSheet(context),
                        ),
                      ],
                    ),
                  ),
                  KCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(context.tr('settings.prefs'), style: t.titleMedium),
                        const SizedBox(height: 4),
                        Text(context.tr('settings.prefsHint'), style: t.bodySmall),
                        const SizedBox(height: 12),
                        TextField(controller: _prefs, maxLines: 3),
                        const SizedBox(height: 12),
                        FilledButton(
                          onPressed: () => _update(s.copyWith(orientationPreferences: _prefs.text.trim())),
                          child: Text(context.tr('common.save')),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  KCard(
                    color: AppColors.redSoft,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(context.tr('delete.zone'), style: t.titleMedium?.copyWith(color: AppColors.red)),
                        const SizedBox(height: 4),
                        Text(context.tr('delete.zoneText'), style: t.bodySmall),
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.red,
                            side: const BorderSide(color: AppColors.red),
                          ),
                          onPressed: _deleteAccount,
                          icon: const Icon(Icons.delete_outline_rounded),
                          label: Text(context.tr('delete.button')),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
