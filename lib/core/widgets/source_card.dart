import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../l10n/strings.dart';
import '../theme/app_colors.dart';
import 'common.dart';

/// Ouvre un lien dans le navigateur ; affiche un message s'il manque ou échoue.
Future<void> openLink(BuildContext context, String? url) async {
  if (url == null || url.isEmpty) {
    showToast(context, context.tr('source.missing'), icon: Icons.link_off_rounded);
    return;
  }
  final ok = await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  if (!ok && context.mounted) showToast(context, context.tr('source.openFailed'), icon: Icons.error_outline_rounded);
}

/// Bloc « Source » : organisme, date de vérification et bouton d'ouverture.
/// Sans lien, il indique clairement que la source reste à ajouter.
class SourceCard extends StatelessWidget {
  const SourceCard({super.key, required this.label, required this.url, this.checkedAt});

  final String label;
  final String? url;
  final DateTime? checkedAt;

  @override
  Widget build(BuildContext context) {
    final missing = url == null || url!.isEmpty;
    final t = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: missing ? AppColors.amberSoft : AppColors.surfaceAlt,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          IconTile(
            background: Colors.white,
            size: 44,
            child: Icon(missing ? Icons.link_off_rounded : Icons.verified_outlined,
                color: missing ? AppColors.amberText : AppColors.blue),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.tr('source.title'), style: t.bodySmall),
                Text(label, style: const TextStyle(fontWeight: FontWeight.w800)),
                if (missing)
                  Text(context.tr('source.toAdd'), style: t.bodySmall?.copyWith(color: AppColors.amberText))
                else if (checkedAt != null)
                  Text(context.tr('source.checked', {'date': formatDate(checkedAt!)}), style: t.bodySmall),
              ],
            ),
          ),
          if (!missing)
            IconButton.filledTonal(
              tooltip: context.tr('source.open'),
              onPressed: () => openLink(context, url),
              icon: const Icon(Icons.open_in_new_rounded),
            ),
        ],
      ),
    );
  }
}
