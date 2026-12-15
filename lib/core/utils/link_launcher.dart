import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../l10n/strings.dart';

/// Nettoie un lien venant des données : espaces retirés, « https:// »
/// ajouté s'il manque. Renvoie null si ce n'est pas une adresse web valable.
Uri? normalizeLink(String? rawUrl) {
  var url = (rawUrl ?? '').trim();
  if (url.isEmpty) return null;
  if (!url.startsWith('http://') && !url.startsWith('https://')) {
    url = 'https://$url';
  }
  final uri = Uri.tryParse(url);
  if (uri == null || uri.host.isEmpty || !uri.host.contains('.')) return null;
  return uri;
}

/// Ouvre un lien officiel dans le navigateur du téléphone (Chrome…).
///
/// - lien vide ou mal écrit : message « lien pas encore ajouté » ;
/// - le téléphone refuse de l'ouvrir : message « impossible d'ouvrir ».
Future<void> openExternalLink(BuildContext context, String? rawUrl) async {
  final uri = normalizeLink(rawUrl);
  if (uri == null) {
    _showMessage(context, context.tr('source.missing'), Icons.link_off_rounded);
    return;
  }

  var opened = false;
  try {
    opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {
    // Pas de navigateur, ou lien refusé par Android : on le dit simplement.
    opened = false;
  }

  if (!opened && context.mounted) {
    _showMessage(context, context.tr('source.openFailed'), Icons.error_outline_rounded);
  }
}

void _showMessage(BuildContext context, String message, IconData icon) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      behavior: SnackBarBehavior.floating,
      content: Row(
        children: [
          Icon(icon, color: Colors.white, size: 20),
          const SizedBox(width: 10),
          Expanded(child: Text(message)),
        ],
      ),
    ));
}
