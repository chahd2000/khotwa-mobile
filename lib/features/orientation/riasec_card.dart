import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/common.dart';
import '../../l10n/strings.dart';
import '../../services/riasec_service.dart';
import '../../state/app_state.dart';
import 'riasec_screen.dart';

/// Carte « Test RIASEC » (accueil et écran Orientation) : explique le test et ce qu'il
/// apporte ; une fois le test fait, affiche le code de l'étudiant.
class RiasecCard extends StatelessWidget {
  const RiasecCard({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final t = Theme.of(context).textTheme;
    return FutureBuilder<RiasecResult?>(
      key: ValueKey('riasec-${state.version}'),
      future: state.riasec?.latest().catchError((_) => null) ?? Future.value(null),
      builder: (context, snap) {
        final result = snap.data;
        return KCard(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => RiasecScreen(startTest: result == null)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.psychology_alt_outlined, color: AppColors.blue, size: 28),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(context.tr(result == null ? 'riasec.homeTitle' : 'riasec.homeDoneTitle'),
                        style: t.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                  ),
                  if (result != null)
                    Text(result.code.split('').join('·'),
                        textDirection: TextDirection.ltr,
                        style: t.titleLarge?.copyWith(fontWeight: FontWeight.w800, color: AppColors.navy)),
                ],
              ),
              const SizedBox(height: 8),
              Text(context.tr(result == null ? 'riasec.homeText' : 'riasec.homeDoneText'), style: t.bodyMedium),
              const SizedBox(height: 12),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: FilledButton.tonalIcon(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => RiasecScreen(startTest: result == null)),
                  ),
                  icon: Icon(result == null ? Icons.play_arrow_rounded : Icons.insights_rounded),
                  label: Text(context.tr(result == null ? 'riasec.homeStart' : 'riasec.homeSee')),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
