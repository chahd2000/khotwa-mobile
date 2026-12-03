import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/common.dart';
import 'page_header.dart';

/// Écran provisoire pour un module prévu dans la deuxième moitié du projet.
/// Il garde la place de l'onglet et montre ce qui arrive.
class ComingSoonScreen extends StatelessWidget {
  const ComingSoonScreen({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.planned,
  });

  final String title;
  final String subtitle;
  final IconData icon;

  /// Fonctions prévues, affichées en liste.
  final List<String> planned;

  @override
  Widget build(BuildContext context) => SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
          children: [
            PageHeader(title: title, subtitle: subtitle),
            KCard(
              padding: const EdgeInsets.all(22),
              child: Column(
                children: [
                  IconTile(
                    background: AppColors.blueSoft,
                    size: 64,
                    child: Icon(icon, color: AppColors.blue, size: 32),
                  ),
                  const SizedBox(height: 12),
                  const Pill.amber('قيد التطوير'),
                  const SizedBox(height: 10),
                  Text('الجزء هذا باش يكون جاهز في المرحلة الجاية.',
                      textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyMedium),
                  const SizedBox(height: 14),
                  for (final p in planned)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        children: [
                          const Icon(Icons.radio_button_unchecked, size: 16, color: AppColors.faint),
                          const SizedBox(width: 8),
                          Expanded(child: Text(p)),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      );
}
