import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/widgets/common.dart';
import '../../state/app_state.dart';

/// Aide : questions fréquentes (UML : HelpEntry).
class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final entries = context.read<AppState>().profiles.getHelpEntries();
    final categories = <String>{for (final e in entries) e.category};
    return Scaffold(
      appBar: AppBar(title: const Text('المساعدة')),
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
                    for (final e in entries.where((x) => x.category == c))
                      ExpansionTile(
                        shape: const Border(),
                        title: Text(e.question, style: const TextStyle(fontWeight: FontWeight.w700)),
                        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                        expandedAlignment: AlignmentDirectional.centerStart,
                        children: [Text(e.answer)],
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
