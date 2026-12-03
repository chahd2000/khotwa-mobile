import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/config/app_config.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/common.dart';
import '../../models/enums.dart';
import '../../models/reference.dart';
import '../../models/specialty.dart';
import '../../state/app_state.dart';

/// Spécialités d'un domaine, avec filtres région / ville / probabilité
/// et estimation de la probabilité d'affectation.
class SpecialtiesScreen extends StatefulWidget {
  const SpecialtiesScreen({super.key, required this.domain});

  final Domain domain;

  @override
  State<SpecialtiesScreen> createState() => _SpecialtiesScreenState();
}

class _SpecialtiesScreenState extends State<SpecialtiesScreen> {
  late SpecialtyFilter _filter = SpecialtyFilter(domainCode: widget.domain.code);

  Future<void> _addChoice(Specialty s) async {
    final state = context.read<AppState>();
    final error = await state.profiles.addChoice(state.student!, s.id);
    if (!mounted) return;
    state.refresh();
    showToast(context, error ?? 'تزادت لرغباتك ✓');
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final student = state.student!;
    final all = state.search.inDomain(student.status, widget.domain.code);
    final regions = {for (final s in all) s.institution.region}.toList()..sort();
    final cities = {
      for (final s in all)
        if (_filter.region == null || s.institution.region == _filter.region) s.institution.city
    }.toList()
      ..sort();
    final matches = state.search.search(_filter, student.profile);
    final counts = <AdmissionChance, int>{};
    for (final m in state.search.search(SpecialtyFilter(domainCode: widget.domain.code), student.profile)) {
      if (m.chance != null) counts[m.chance!] = (counts[m.chance!] ?? 0) + 1;
    }
    final isBac = student.status == StudyStatus.bac;

    return Scaffold(
      appBar: AppBar(title: Text(widget.domain.name)),
      body: SafeArea(
        child: FutureBuilder<List<String>>(
          key: ValueKey(state.version),
          future: state.profiles.choices(student),
          builder: (context, snap) {
            final choices = snap.data ?? const <String>[];
            final max = state.profiles.maxChoices(student.status);
            return ListView(
              padding: const EdgeInsets.all(18),
              children: [
                KCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(widget.domain.description, style: Theme.of(context).textTheme.bodyMedium),
                      const SizedBox(height: 6),
                      Text('المهن : ${widget.domain.careers}', style: Theme.of(context).textTheme.bodySmall),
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
                        label: 'الولاية',
                        value: _filter.region,
                        items: {for (final r in regions) r: state.catalog.region(r)?.name ?? r},
                        onChanged: (v) => setState(() => _filter =
                            _filter.copyWith(region: v, clearRegion: v == null, clearCity: true)),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _Dropdown(
                        label: 'المدينة',
                        value: _filter.city,
                        items: {for (final c in cities) c: c},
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
                        label: const Text('الكل'),
                        selected: _filter.chance == null,
                        onSelected: (_) => setState(() => _filter = _filter.copyWith(clearChance: true)),
                      ),
                      for (final c in AdmissionChance.values)
                        Padding(
                          padding: const EdgeInsetsDirectional.only(start: 6),
                          child: ChoiceChip(
                            label: Text(c.label),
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
                  const EmptyState(
                    icon: Icons.filter_alt_off_outlined,
                    text: 'ما فماش اختصاصات بالفلاتر هاذم. بدّل الولاية ولا الحظ.',
                  ),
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
                        ? 'كيفاش نحسبو حظوظك؟ نحسبو السكور T متاعك (FG + مواد الشعبة) ونقارنوه بسكور آخر موجّه : '
                            'مضمون (+${AppConfig.bacThresholds.sure.toStringAsFixed(0)} وأكثر)، '
                            'ممكن برشا (من +${AppConfig.bacThresholds.probable.toStringAsFixed(0)})، '
                            'مش مضمون (من ${AppConfig.bacThresholds.uncertain.toStringAsFixed(0)})، صعيب (أقل). '
                            'الزيادة 7% تتحسب كان الشعبة في نفس المنطقة متاع ولايتك.'
                        : 'كيفاش نحسبو حظوظك؟ نقارنو ترتيبك بترتيب آخر مقبول : مضمون (أقل من 80% منو)، '
                            'ممكن برشا (لين 100%)، مش مضمون (لين 115%)، صعيب (أكثر).',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
                const ExampleNote('السكورات والترتيبات أمثلة من دليل 2025، لازم تتثبّت منها. النتيجة تقديرية موش وعد.'),
              ],
            );
          },
        ),
      ),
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
          const DropdownMenuItem<String?>(value: null, child: Text('الكل')),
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
        '${chance.label}$suffix',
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
        action = Pill.green('✓ في رغباتك (#${choiceIndex + 1})');
      } else if (choicesFull) {
        action = Text('رغباتك كاملة ($max/$max)', style: small);
      } else {
        action = OutlinedButton(onPressed: onAdd, child: const Text('زيدها لرغباتي'));
      }
    }
    return KCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(s.institution.name, style: small, maxLines: 1, overflow: TextOverflow.ellipsis)),
              if (match.chance != null) _ChanceChip(chance: match.chance!),
              if (match.issue == MatchIssue.notEligible) const Pill('شعبتك ما تقبلهاش'),
              if (match.issue == MatchIssue.missingData) const Pill('ناقصة معطيات'),
            ],
          ),
          const SizedBox(height: 6),
          Text(s.name, style: Theme.of(context).textTheme.titleMedium),
          Text('📍 ${s.institution.city}', style: small),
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
              Expanded(child: Text(_footnote(), style: small)),
              if (action != null) action,
            ],
          ),
        ],
      ),
    );
  }

  String _footnote() {
    final c = match.criterion;
    if (c is BacCriterion) {
      return '${match.specialty.geoBonus ? "فيها زيادة 7%" : "ما فيهاش زيادة 7%"} · المعادلة : ${c.formula}';
    }
    if (c is PrepaCriterion) return '${c.track.code}${c.estimated ? " · تقديري" : ""}';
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
        _num(context, match.bonusApplied ? 'سكورك (+7%)' : 'سكورك', '${match.studentScore}'),
        _num(context, 'آخر موجّه ${c.year}', '${c.minScore}'),
        _num(context, 'الفارق', '${diff > 0 ? "+" : ""}$diff'),
      ],
    );
  }

  Widget _prepaNumbers(BuildContext context) {
    final c = match.criterion as PrepaCriterion;
    return Row(
      children: [
        _num(context, 'ترتيبك', '#${match.studentRank}'),
        _num(context, 'آخر مقبول ${c.year}', '#${c.maxRank}'),
        _num(context, 'المقاعد', '${c.seats ?? "—"}'),
      ],
    );
  }
}
