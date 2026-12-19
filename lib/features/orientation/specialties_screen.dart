import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/config/app_config.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/content_refresh.dart';
import '../../core/widgets/source_card.dart';
import '../../models/enums.dart';
import '../../models/reference.dart';
import '../../models/specialty.dart';
import '../../l10n/strings.dart';
import '../../state/app_state.dart';

/// Spécialités d'un domaine (ou toutes si [domain] est null), avec
/// recherche, filtres domaine / région / ville / probabilité et estimation
/// de la probabilité d'affectation.
class SpecialtiesScreen extends StatefulWidget {
  const SpecialtiesScreen({super.key, this.domain, this.embedded = false});

  final Domain? domain;

  /// Vrai quand l'écran est affiché dans l'écran Orientation (sans sa propre barre de titre).
  final bool embedded;

  @override
  State<SpecialtiesScreen> createState() => _SpecialtiesScreenState();
}

class _SpecialtiesScreenState extends State<SpecialtiesScreen> {
  late SpecialtyFilter _filter = SpecialtyFilter(domainCode: widget.domain?.code);
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _addChoice(Specialty s) async {
    final state = context.read<AppState>();
    final error = await state.profiles.addChoice(state.student!, s.id);
    if (!mounted) return;
    state.refresh();
    showToast(context, context.tr(error ?? 'choices.added', {'n': state.profiles.maxChoices(state.student!.status)}),
        icon: error == null ? Icons.playlist_add_check_rounded : Icons.info_outline_rounded);
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final student = state.student!;
    final domain = widget.domain;
    final all = state.search.inDomain(student.status, _filter.domainCode);
    // Domaines proposés en filtre (seulement quand on affiche toutes les spécialités).
    final domains = domain != null
        ? const <Domain>[]
        : state.catalog.domains
            .where((d) => d.target == student.status && state.search.inDomain(student.status, d.code).isNotEmpty)
            .toList();
    final regions = {for (final s in all) s.institution.region}.toList()..sort();
    final cities = {
      for (final s in all)
        if (_filter.region == null || s.institution.region == _filter.region) s.cityKey
    }.toList()
      ..sort();
    final cityNames = {for (final s in all) s.cityKey: s.institution.city};
    final matches = state.search.search(_filter, student.profile);
    final counts = <AdmissionChance, int>{};
    for (final m in state.search.search(SpecialtyFilter(domainCode: _filter.domainCode, query: _filter.query), student.profile)) {
      if (m.chance != null) counts[m.chance!] = (counts[m.chance!] ?? 0) + 1;
    }
    final isBac = student.status == StudyStatus.bac;

    final body = FutureBuilder<List<String>>(
          key: ValueKey(state.version),
          future: state.profiles.choices(student),
          builder: (context, snap) {
            final choices = snap.data ?? const <String>[];
            final max = state.profiles.maxChoices(student.status);
            return ContentRefresh(
              child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(18),
              children: [
                // ---- Recherche ----
                TextField(
                  controller: _search,
                  textInputAction: TextInputAction.search,
                  onChanged: (v) => setState(() => _filter = _filter.copyWith(query: v)),
                  decoration: InputDecoration(
                    hintText: context.tr('spec.search'),
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _filter.query.isEmpty
                        ? null
                        : IconButton(
                            tooltip: context.tr('common.clear'),
                            icon: const Icon(Icons.close_rounded),
                            onPressed: () => setState(() {
                              _search.clear();
                              _filter = _filter.copyWith(query: '');
                            }),
                          ),
                  ),
                ),
                const SizedBox(height: 10),
                if (domains.isNotEmpty) ...[
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        ChoiceChip(
                          label: Text(context.tr('spec.allDomains')),
                          selected: _filter.domainCode == null,
                          onSelected: (_) => setState(() => _filter = _filter.copyWith(clearDomain: true)),
                        ),
                        for (final d in domains)
                          Padding(
                            padding: const EdgeInsetsDirectional.only(start: 6),
                            child: ChoiceChip(
                              label: Text(d.name.on(context)),
                              selected: _filter.domainCode == d.code,
                              onSelected: (_) => setState(() => _filter = _filter.copyWith(domainCode: d.code)),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
                KCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (domain != null) ...[
                        Text(domain.description.on(context), style: Theme.of(context).textTheme.bodyMedium),
                        const SizedBox(height: 6),
                        Text(context.tr('domain.careers', {'list': domain.careers.on(context)}),
                            style: Theme.of(context).textTheme.bodySmall),
                      ] else
                        Text(context.tr('spec.intro', {'n': all.length}), style: Theme.of(context).textTheme.bodyMedium),
                      if (counts.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            for (final c in AdmissionChance.values)
                              if (counts[c] != null) _ChanceChip(chance: c, suffix: ' : ${counts[c]}'),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                // ---- Filtres ----
                Row(
                  children: [
                    Expanded(
                      child: _Dropdown(
                        label: context.tr('filter.region'),
                        value: _filter.region,
                        items: {for (final r in regions) r: state.catalog.region(r)?.name.on(context) ?? r},
                        onChanged: (v) => setState(() => _filter =
                            _filter.copyWith(region: v, clearRegion: v == null, clearCity: true)),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _Dropdown(
                        label: context.tr('filter.city'),
                        value: _filter.city,
                        items: {for (final c in cities) c: cityNames[c]?.on(context) ?? c},
                        onChanged: (v) => setState(() => _filter = _filter.copyWith(city: v, clearCity: v == null)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      ChoiceChip(
                        label: Text(context.tr('common.all')),
                        selected: _filter.chance == null,
                        onSelected: (_) => setState(() => _filter = _filter.copyWith(clearChance: true)),
                      ),
                      for (final c in AdmissionChance.values)
                        Padding(
                          padding: const EdgeInsetsDirectional.only(start: 6),
                          child: ChoiceChip(
                            label: Text(context.tr(c.labelKey)),
                            selected: _filter.chance == c,
                            selectedColor: AppColors.chanceSoft(c),
                            onSelected: (_) => setState(() => _filter = _filter.copyWith(chance: c)),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                if (matches.isEmpty)
                  EmptyState(icon: Icons.filter_alt_off_outlined, text: context.tr('spec.empty')),
                for (final m in matches)
                  _MatchCard(
                    match: m,
                    isBac: isBac,
                    choiceIndex: choices.indexOf(m.specialty.id),
                    choicesFull: choices.length >= max,
                    max: max,
                    onAdd: () => _addChoice(m.specialty),
                  ),
                KCard(
                  child: Text(
                    isBac
                        ? context.tr('spec.howBac', {
                            'sure': AppConfig.bacThresholds.sure.toStringAsFixed(0),
                            'probable': AppConfig.bacThresholds.probable.toStringAsFixed(0),
                            'uncertain': AppConfig.bacThresholds.uncertain.toStringAsFixed(0),
                          })
                        : context.tr('spec.howPrepa'),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
                SourceCard(
                  label: context.tr('spec.source'),
                  url: 'https://www.orientation.tn',
                  checkedAt: AppConfig.sourcesCheckedAt,
                ),
                ExampleNote(context.tr('spec.note')),
              ],
            ),
            );
          },
        );
    if (widget.embedded) return body;
    return Scaffold(
      appBar: AppBar(title: Text(domain?.name.on(context) ?? context.tr('spec.title'))),
      body: SafeArea(child: body),
    );
  }
}

class _Dropdown extends StatelessWidget {
  const _Dropdown({required this.label, required this.value, required this.items, required this.onChanged});

  final String label;
  final String? value;
  final Map<String, String> items;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) => DropdownButtonFormField<String?>(
        value: items.containsKey(value) ? value : null,
        isExpanded: true,
        decoration: InputDecoration(labelText: label, isDense: true),
        items: [
          DropdownMenuItem<String?>(value: null, child: Text(context.tr('common.all'))),
          for (final e in items.entries) DropdownMenuItem<String?>(value: e.key, child: Text(e.value)),
        ],
        onChanged: onChanged,
      );
}

class _ChanceChip extends StatelessWidget {
  const _ChanceChip({required this.chance, this.suffix = ''});

  final AdmissionChance chance;
  final String suffix;

  @override
  Widget build(BuildContext context) => Pill(
        '${context.tr(chance.labelKey)}$suffix',
        background: AppColors.chanceSoft(chance),
        foreground: chance == AdmissionChance.unlikely ? AppColors.muted : AppColors.chance(chance),
      );
}

class _MatchCard extends StatelessWidget {
  const _MatchCard({
    required this.match,
    required this.isBac,
    required this.choiceIndex,
    required this.choicesFull,
    required this.max,
    required this.onAdd,
  });

  final SpecialtyMatch match;
  final bool isBac;
  final int choiceIndex;
  final bool choicesFull;
  final int max;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final s = match.specialty;
    final small = Theme.of(context).textTheme.bodySmall;
    Widget? action;
    if (match.isEstimated) {
      if (choiceIndex >= 0) {
        action = Pill.green(context.tr('spec.inChoices', {'n': choiceIndex + 1}), icon: Icons.check_rounded);
      } else if (choicesFull) {
        action = Text(context.tr('spec.choicesFull', {'n': max}), style: small);
      } else {
        action = OutlinedButton.icon(
          onPressed: onAdd,
          icon: const Icon(Icons.playlist_add_rounded, size: 18),
          label: Text(context.tr('spec.addChoice')),
        );
      }
    }
    return KCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(s.institution.name.on(context), style: small, maxLines: 1, overflow: TextOverflow.ellipsis)),
              if (match.chance != null) _ChanceChip(chance: match.chance!),
              if (match.issue == MatchIssue.notEligible) Pill(context.tr('spec.notEligible')),
              if (match.issue == MatchIssue.missingData) Pill(context.tr('spec.missingData')),
            ],
          ),
          const SizedBox(height: 6),
          Text(s.name.on(context), style: Theme.of(context).textTheme.titleMedium),
          Row(children: [
            const Icon(Icons.place_outlined, size: 15, color: AppColors.faint),
            const SizedBox(width: 4),
            Expanded(child: Text(s.institution.city.on(context), style: small, overflow: TextOverflow.ellipsis)),
          ]),
          if (match.isEstimated) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(12)),
              child: isBac ? _bacNumbers(context) : _prepaNumbers(context),
            ),
          ],
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: Text(_footnote(context), style: small)),
              if (action != null) action,
            ],
          ),
        ],
      ),
    );
  }

  String _footnote(BuildContext context) {
    final c = match.criterion;
    if (c is BacCriterion) {
      return '${context.tr(match.specialty.geoBonus ? 'spec.bonusYes' : 'spec.bonusNo')} · ${context.tr('spec.formula')} ${c.formula}';
    }
    if (c is PrepaCriterion) return '${c.track.code}${c.estimated ? ' · ${context.tr('spec.estimated')}' : ''}';
    return '';
  }

  Widget _num(BuildContext context, String label, String value) => Expanded(
        child: Column(
          children: [
            Text(label, style: Theme.of(context).textTheme.bodySmall, textAlign: TextAlign.center),
            Text(value,
                textDirection: TextDirection.ltr,
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
          ],
        ),
      );

  Widget _bacNumbers(BuildContext context) {
    final c = match.criterion as BacCriterion;
    final diff = match.margin!;
    return Row(
      children: [
        _num(context, context.tr(match.bonusApplied ? 'spec.yourScoreBonus' : 'spec.yourScore'), '${match.studentScore}'),
        _num(context, context.tr('spec.lastAdmitted', {'year': c.year}), '${c.minScore}'),
        _num(context, context.tr('spec.gap'), '${diff > 0 ? "+" : ""}$diff'),
      ],
    );
  }

  Widget _prepaNumbers(BuildContext context) {
    final c = match.criterion as PrepaCriterion;
    return Row(
      children: [
        _num(context, context.tr('spec.yourRank'), '#${match.studentRank}'),
        _num(context, context.tr('spec.lastRank', {'year': c.year}), '#${c.maxRank}'),
        _num(context, context.tr('spec.seats'), '${c.seats ?? "—"}'),
      ],
    );
  }
}
