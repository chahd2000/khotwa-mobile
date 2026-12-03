import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../state/app_state.dart';
import 'notifications_sheet.dart';

/// En-tête commun : titre, sous-titre, cloche des notifications.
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
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                titleWidget ?? Text(title, style: Theme.of(context).textTheme.headlineSmall),
                if (subtitle != null) Text(subtitle!, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          if (student != null)
            FutureBuilder<bool>(
              key: ValueKey(state.version),
              future: state.notifications.hasUnread(student),
              builder: (context, snap) {
                final unread = snap.data ?? false;
                return Semantics(
                  label: unread ? 'الإشعارات، فما جديد' : 'الإشعارات',
                  button: true,
                  child: Material(
                    color: Colors.white,
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () => showNotificationsSheet(context),
                      child: SizedBox(
                        width: 44,
                        height: 44,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            const Icon(Icons.notifications_none_rounded, color: AppColors.navy),
                            if (unread)
                              const PositionedDirectional(
                                top: 10,
                                end: 11,
                                child: CircleAvatar(radius: 4.5, backgroundColor: AppColors.red),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}
