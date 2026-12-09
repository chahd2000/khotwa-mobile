import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/common.dart';
import '../../l10n/strings.dart';
import '../../state/app_state.dart';

/// Aide : questions fréquentes (UML : HelpEntry).
class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final entries = context.read<AppState>().profiles.getHelpEntries();
    final lang = context.lang;
    final categories = <String>{for (final e in entries) e.category.of(lang)};
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('profile.help'))),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            for (final c in categories) ...[
              SectionTitle(c),
              KCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    for (final e in entries.where((x) => x.category.of(lang) == c))
                      ExpansionTile(
                        title: Text(e.question.of(lang), style: const TextStyle(fontWeight: FontWeight.w700)),
                        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                        expandedAlignment: AlignmentDirectional.centerStart,
                        children: [Text(e.answer.of(lang), style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.muted))],
                      ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
