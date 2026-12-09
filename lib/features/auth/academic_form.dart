import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/common.dart';
import '../../l10n/strings.dart';
import '../../models/academic_profile.dart';
import '../../models/enums.dart';
import '../../models/reference.dart';
import '../../state/app_state.dart';

/// Formulaire du profil académique, qui s'adapte au statut :
/// Bac (section, gouvernorat, notes → FG), Prépa (filière, rang),
/// Licence (profil minimal). Utilisé à l'inscription et dans le profil.
class AcademicForm extends StatefulWidget {
  const AcademicForm({super.key, required this.status, this.initial});

  final StudyStatus status;
  final AcademicProfile? initial;

  @override
  State<AcademicForm> createState() => AcademicFormState();
}

class AcademicFormState extends State<AcademicForm> {
  // Bac
  BacSection _section = BacSection.maths;
  String? _region;
  final Map<String, TextEditingController> _grades = {};
  // Prépa
  PrepaTrack _track = PrepaTrack.mp;
  final _rank = TextEditingController();
  final _year = TextEditingController(text: '${DateTime.now().year}');
  // Licence
  final _field = TextEditingController();
  int _licenceYear = 1;

  String? _error;
  String? _invalidSubject;

  @override
  void initState() {
    super.initState();
    final p = widget.initial;
    if (p is BacProfile) {
      _section = p.section;
      _region = p.region;
      for (final g in p.grades) {
        _controller(g.subject).text = _fmt(g.grade);
      }
    } else if (p is PrepaProfile) {
      _track = p.track;
      _rank.text = '${p.rank}';
      _year.text = '${p.concoursYear}';
    } else if (p is LicenceProfile) {
      _field.text = p.field;
      _licenceYear = p.year;
    }
  }

  @override
  void dispose() {
    for (final c in _grades.values) {
      c.dispose();
    }
    _rank.dispose();
    _year.dispose();
    _field.dispose();
    super.dispose();
  }

  static String _fmt(double v) => v == v.roundToDouble() ? v.toStringAsFixed(0) : '$v';

  TextEditingController _controller(String subject) =>
      _grades.putIfAbsent(subject, () => TextEditingController());

  double? _gradeValue(String subject) =>
      double.tryParse((_grades[subject]?.text ?? '').replaceAll(',', '.').trim());

  /// Valide et construit le profil. Renvoie null (et affiche l'erreur) si invalide.
  AcademicProfile? buildProfile() {
    final state = context.read<AppState>();
    final now = DateTime.now();
    setState(() {
      _error = null;
      _invalidSubject = null;
    });
    switch (widget.status) {
      case StudyStatus.bac:
        if (_region == null) return _fail(context.tr('err.region'));
        final info = state.catalog.section(_section);
        final grades = {for (final s in info.subjects) s: _gradeValue(s)};
        final bad = state.fg.firstInvalid(info, grades);
        if (bad != null) {
          setState(() => _invalidSubject = bad);
          return _fail(context.tr('err.grade', {'subject': state.catalog.subjectLabel(bad).on(context)}));
        }
        final clean = grades.map((k, v) => MapEntry(k, v!));
        return BacProfile(
          section: _section,
          region: _region!,
          grades: state.fg.toSubjectGrades(info, clean),
          fg: state.fg.calculate(info, clean),
          updatedAt: now,
        );
      case StudyStatus.prepa:
        final rank = int.tryParse(_rank.text.trim());
        if (rank == null || rank < 1 || rank > 5000) {
          return _fail(context.tr('err.rank'));
        }
        final year = int.tryParse(_year.text.trim());
        if (year == null || year < 2000 || year > 2100) return _fail(context.tr('err.year'));
        return PrepaProfile(track: _track, rank: rank, concoursYear: year, updatedAt: now);
      case StudyStatus.licence:
        return LicenceProfile(field: _field.text.trim(), year: _licenceYear, updatedAt: now);
    }
  }

  AcademicProfile? _fail(String message) {
    setState(() => _error = message);
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final state = context.read<AppState>();
    final content = switch (widget.status) {
      StudyStatus.bac => _bac(state),
      StudyStatus.prepa => _prepa(),
      StudyStatus.licence => _licence(),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        content,
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Row(
              children: [
                const Icon(Icons.error_outline_rounded, color: AppColors.red, size: 18),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(_error!,
                      style: const TextStyle(color: AppColors.red, fontWeight: FontWeight.w600)),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _label(String t) => Padding(
        padding: const EdgeInsets.only(top: 14, bottom: 8),
        child: Text(t, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
      );

  Widget _bac(AppState state) {
    final info = state.catalog.section(_section);
    final ready = info.subjects.every((s) {
      final v = _gradeValue(s);
      return v != null && v >= 0 && v <= 20;
    });
    final grades = {for (final s in info.subjects) s: _gradeValue(s) ?? 0.0};
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _label(context.tr('form.section')),
        DropdownButtonFormField<BacSection>(
          value: _section,
          isExpanded: true,
          items: [
            for (final s in state.catalog.sections)
              DropdownMenuItem(value: s.section, child: Text(s.name.on(context))),
          ],
          onChanged: (v) => setState(() => _section = v ?? _section),
        ),
        _label(context.tr('form.region')),
        DropdownButtonFormField<String>(
          value: _region,
          isExpanded: true,
          hint: Text(context.tr('form.regionHint')),
          items: [
            for (final r in state.catalog.regions) DropdownMenuItem(value: r.id, child: Text(r.name.on(context))),
          ],
          onChanged: (v) => setState(() => _region = v),
        ),
        _label(context.tr('form.grades')),
        _GradesGrid(
          info: info,
          labelOf: (code) => state.catalog.subjectLabel(code).on(context),
          coefLabel: (c) => context.tr('form.coef', {'n': c == c.roundToDouble() ? c.toInt() : c}),
          errorLabel: context.tr('form.gradeRange'),
          controllerOf: _controller,
          invalid: _invalidSubject,
          onChanged: () => setState(() {}),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: AppColors.blueSoft, borderRadius: BorderRadius.circular(14)),
          child: Row(
            children: [
              Expanded(child: Text(context.tr('form.yourFg'), style: const TextStyle(fontWeight: FontWeight.w700))),
              Text(
                ready ? '${state.fg.calculate(info, grades)}' : '—',
                textDirection: TextDirection.ltr,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.blue),
              ),
            ],
          ),
        ),
        ExampleNote(context.tr('form.fgNote')),
      ],
    );
  }

  Widget _prepa() => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _label(context.tr('form.track')),
          SegmentedButton<PrepaTrack>(
            segments: [
              for (final t in PrepaTrack.values) ButtonSegment(value: t, label: Text(t.code)),
            ],
            selected: {_track},
            onSelectionChanged: (s) => setState(() => _track = s.first),
          ),
          const SizedBox(height: 4),
          Text(context.tr(_track.labelKey), style: Theme.of(context).textTheme.bodySmall),
          _label(context.tr('form.rank')),
          TextField(
            controller: _rank,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: InputDecoration(hintText: context.tr('form.rankHint'), prefixIcon: const Icon(Icons.tag_rounded)),
          ),
          _label(context.tr('form.year')),
          TextField(
            controller: _year,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: const InputDecoration(prefixIcon: Icon(Icons.event_outlined)),
          ),
        ],
      );

  Widget _licence() => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ExampleNote(context.tr('form.licenceNote')),
          _label(context.tr('form.field')),
          TextField(
            controller: _field,
            decoration: InputDecoration(hintText: context.tr('form.fieldHint'), prefixIcon: const Icon(Icons.school_outlined)),
          ),
          _label(context.tr('form.licenceYear')),
          SegmentedButton<int>(
            segments: const [
              ButtonSegment(value: 1, label: Text('1')),
              ButtonSegment(value: 2, label: Text('2')),
              ButtonSegment(value: 3, label: Text('3')),
            ],
            selected: {_licenceYear},
            onSelectionChanged: (s) => setState(() => _licenceYear = s.first),
          ),
        ],
      );
}

class _GradesGrid extends StatelessWidget {
  const _GradesGrid({
    required this.info,
    required this.labelOf,
    required this.coefLabel,
    required this.errorLabel,
    required this.controllerOf,
    required this.invalid,
    required this.onChanged,
  });

  final BacSectionInfo info;
  final String Function(String) labelOf;
  final String Function(double) coefLabel;
  final String errorLabel;
  final TextEditingController Function(String) controllerOf;
  final String? invalid;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      final w = (c.maxWidth - 10) / 2;
      return Wrap(
        spacing: 10,
        runSpacing: 10,
        children: [
          for (final s in info.subjects)
            SizedBox(
              width: w,
              child: TextField(
                controller: controllerOf(s),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
                onChanged: (_) => onChanged(),
                decoration: InputDecoration(
                  labelText: labelOf(s),
                  helperText: info.coefficients[s] != null ? coefLabel(info.coefficients[s]!) : ' ',
                  errorText: invalid == s ? errorLabel : null,
                  isDense: true,
                ),
              ),
            ),
        ],
      );
    });
  }
}
