import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/common.dart';
import '../../l10n/language_picker.dart';
import '../../l10n/strings.dart';
import '../../state/app_state.dart';
import 'notifications_sheet.dart';

/// En-tête commun : grand titre, sous-titre, langue et notifications.
/// La pastille rouge n'apparaît que s'il y a du non lu.
class PageHeader extends StatelessWidget {
  const PageHeader({super.key, required this.title, this.subtitle, this.titleWidget});

  final String title;
  final String? subtitle;
  final Widget? titleWidget;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final student = state.student;
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                titleWidget ?? Text(title, style: Theme.of(context).textTheme.headlineMedium),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(subtitle!, style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 13.5)),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          const LanguageButton(),
          if (student != null) ...[
            const SizedBox(width: 8),
            FutureBuilder<bool>(
              key: ValueKey(state.version),
              future: state.notifications.hasUnread(student),
              builder: (context, snap) {
                final unread = snap.data ?? false;
                return SizedBox(
                  width: 46,
                  child: HeaderButton(
                    tooltip: context.tr(unread ? 'notif.unread' : 'notif.title'),
                    onTap: () => showNotificationsSheet(context),
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        const Icon(Icons.notifications_none_rounded, color: AppColors.navy),
                        if (unread)
                          PositionedDirectional(
                            top: -1,
                            end: -1,
                            child: Container(
                              width: 10,
                              height: 10,
                              decoration: BoxDecoration(
                                color: AppColors.red,
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white, width: 2),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}
