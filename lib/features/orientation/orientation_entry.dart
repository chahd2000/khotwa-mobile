import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/widgets/common.dart';
import '../../l10n/strings.dart';
import '../../state/app_state.dart';
import 'results_screen.dart';
import 'test_screen.dart';

/// Ouvre le test du statut de l'étudiant, ou ses derniers résultats.
Future<void> openOrientation(BuildContext context) async {
  final state = context.read<AppState>();
  final student = state.student!;
  final test = state.catalog.testFor(student.status);
  if (test == null) {
    showToast(context, context.tr('test.none'), icon: Icons.info_outline_rounded);
    return;
  }
  final last = await state.profiles.lastAttempt(student, test.id);
  if (!context.mounted) return;
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => last == null ? TestScreen(test: test) : ResultsScreen(test: test, attempt: last),
    ),
  );
}
