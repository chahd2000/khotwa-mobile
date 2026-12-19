import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/strings.dart';
import '../../state/app_state.dart';
import 'common.dart';

/// « Tirer pour rafraîchir » : relit le contenu dans la base Supabase.
///
/// Une actualité ajoutée par l'équipe dans le Table Editor apparaît
/// dès que l'étudiant tire la liste vers le bas, sans redémarrer l'app.
class ContentRefresh extends StatelessWidget {
  const ContentRefresh({super.key, required this.child});

  /// Une liste qui défile (ListView…).
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async {
        final state = context.read<AppState>();
        if (!state.isCloud) return; // mode local : rien à relire
        final ok = await state.reloadContent();
        if (!ok && context.mounted) {
          showToast(context, context.tr('content.offline'), icon: Icons.cloud_off_rounded);
        }
      },
      child: child,
    );
  }
}
