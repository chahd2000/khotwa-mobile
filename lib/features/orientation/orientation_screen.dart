import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/common.dart';
import '../../l10n/strings.dart';
import '../../models/enums.dart';
import '../../state/app_state.dart';
import 'riasec_card.dart';
import 'specialties_screen.dart';

/// Orientation : un seul endroit pour les spécialités (recherche, filtres,
/// probabilité d'affectation) et le test RIASEC.
class OrientationScreen extends StatefulWidget {
  const OrientationScreen({super.key, this.showTest = false});

  /// Ouvre directement la partie « Test RIASEC ».
  final bool showTest;

  @override
  State<OrientationScreen> createState() => _OrientationScreenState();
}

class _OrientationScreenState extends State<OrientationScreen> {
  late int _part = widget.showTest ? 1 : 0;

  @override
  Widget build(BuildContext context) {
    final student = context.watch<AppState>().student!;
    final hasSpecialties = student.status != StudyStatus.licence;
    final part = hasSpecialties ? _part : 1;

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('orientation.title'))),
      body: SafeArea(
        child: Column(
          children: [
            if (hasSpecialties)
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 6, 18, 4),
                child: SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<int>(
                    showSelectedIcon: false,
                    segments: [
                      ButtonSegment(
                        value: 0,
                        icon: const Icon(Icons.school_outlined),
                        label: Text(context.tr('orientation.specialties')),
                      ),
                      ButtonSegment(
                        value: 1,
                        icon: const Icon(Icons.psychology_alt_outlined),
                        label: Text(context.tr('orientation.test')),
                      ),
                    ],
                    selected: {part},
                    onSelectionChanged: (v) => setState(() => _part = v.first),
                  ),
                ),
              ),
            Expanded(
              child: part == 0
                  ? const SpecialtiesScreen(embedded: true)
                  : ListView(
                      padding: const EdgeInsets.all(18),
                      children: [
                        const RiasecCard(),
                        KCard(
                          color: AppColors.surfaceAlt,
                          child: Text(context.tr('orientation.testHelp'),
                              style: Theme.of(context).textTheme.bodySmall),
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
