import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/common.dart';
import '../../models/enums.dart';
import '../../models/orientation.dart';
import '../../l10n/strings.dart';
import '../../state/app_state.dart';
import 'specialties_screen.dart';
import 'test_screen.dart';

/// Résultat : top 5 domaines (Bac) ou top 3 (Prépa).
class ResultsScreen extends StatelessWidget {
  const ResultsScreen({super.key, required this.test, required this.attempt});

  final OrientationTest test;
  final TestAttempt attempt;

  @override
  Widget build(BuildContext context) {
    final state = context.read<AppState>();
    final results = state.orientation.computeTopDomains(attempt, test, state.catalog.domains);
    final topLabel = context.tr(test.targetStatus == StudyStatus.bac ? 'results.topBac' : 'results.topPrepa', {'n': test.topN});
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('results.title'))),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            Text(topLabel, style: Theme.of(context).textTheme.headlineSmall),
            Text(context.tr('results.subtitle', {'date': formatDate(attempt.takenAt)}),
                style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 14),
            for (final r in results)
              KCard(
                accent: r.rank == 1 ? AppColors.green : null,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => SpecialtiesScreen(domain: r.domain)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 14,
                          backgroundColor: r.rank == 1 ? AppColors.green : AppColors.blueSoft,
                          child: Text('${r.rank}',
                              style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: r.rank == 1 ? Colors.white : AppColors.blue)),
                        ),
                        const SizedBox(width: 10),
                        Expanded(child: Text(r.domain.name.on(context), style: Theme.of(context).textTheme.titleMedium)),
                        Text('${r.score.round()}%',
                            textDirection: TextDirection.ltr,
                            style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.blue)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    KProgressBar(r.score / 100),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: Text(context.tr('domain.careers', {'list': r.domain.careers.on(context)}),
                              style: Theme.of(context).textTheme.bodySmall, maxLines: 2, overflow: TextOverflow.ellipsis),
                        ),
                        const Icon(Icons.chevron_right, color: AppColors.faint),
                      ],
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () => Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => TestScreen(test: test)),
              ),
              icon: const Icon(Icons.refresh_rounded),
              label: Text(context.tr('results.retake')),
            ),
            ExampleNote(context.tr('results.note')),
          ],
        ),
      ),
    );
  }
}
