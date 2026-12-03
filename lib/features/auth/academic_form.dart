import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/common.dart';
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
        if (_region == null) return _fail('اختار الولاية متاعك.');
        final info = state.catalog.section(_section);
        final grades = {for (final s in info.subjects) s: _gradeValue(s)};
        final bad = state.fg.firstInvalid(info, grades);
        if (bad != null) {
          setState(() => _invalidSubject = bad);
          return _fail('أدخل عدد بين 0 و20 في ${state.catalog.subjectLabel(bad)}.');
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
          return _fail('اكتب ترتيبك (رقم صحيح من 1 لـ5000).');
        }
        final year = int.tryParse(_year.text.trim());
        if (year == null || year < 2000 || year > 2100) return _fail('اكتب عام المناظرة (مثال : 2026).');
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
                const Icon(Icons.error_outline, color: AppColors.red, size: 18),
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
        padding: const EdgeInsets.only(top: 12, bottom: 6),
        child: Text(t, style: const TextStyle(fontWeight: FontWeight.w700)),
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
        _label('نوع الباك (الشعبة)'),
        DropdownButtonFormField<BacSection>(
          value: _section,
          isExpanded: true,
          items: [
            for (final s in state.catalog.sections)
              DropdownMenuItem(value: s.section, child: Text(s.name)),
          ],
          onChanged: (v) => setState(() => _section = v ?? _section),
        ),
        _label('الولاية (ولاية المعهد اللي نجحت منو)'),
        DropdownButtonFormField<String>(
          value: _region,
          isExpanded: true,
          hint: const Text('اختار الولاية'),
          items: [
            for (final r in state.catalog.regions) DropdownMenuItem(value: r.id, child: Text(r.name)),
          ],
          onChanged: (v) => setState(() => _region = v),
        ),
        _label('الأعداد متاعك (من 20)'),
        _GradesGrid(
          info: info,
          labelOf: state.catalog.subjectLabel,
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
              const Expanded(child: Text('السكور FG متاعك', style: TextStyle(fontWeight: FontWeight.w700))),
              Text(
                ready ? '${state.fg.calculate(info, grades)}' : '—',
                textDirection: TextDirection.ltr,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.blue),
              ),
            ],
          ),
        ),
        const ExampleNote('المعاملات أمثلة مأخوذة من دليل التوجيه. النتيجة تقريبية، تثبّت منها في الدليل الرسمي.'),
      ],
    );
  }

  Widget _prepa() => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _label('الشعبة التحضيرية'),
          SegmentedButton<PrepaTrack>(
            segments: [
              for (final t in PrepaTrack.values) ButtonSegment(value: t, label: Text(t.code)),
            ],
            selected: {_track},
            onSelectionChanged: (s) => setState(() => _track = s.first),
          ),
          const SizedBox(height: 4),
          Text(_track.label, style: Theme.of(context).textTheme.bodySmall),
          _label('الترتيب متاعك في المناظرة الوطنية (Rang)'),
          TextField(
            controller: _rank,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: const InputDecoration(hintText: 'مثال : 120', prefixIcon: Icon(Icons.tag)),
          ),
          _label('عام المناظرة'),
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
          const ExampleNote('لطلبة الإجازة، ما فماش اختبار ولا اختصاصات توّا. تنجم تتبّع المناظرات والفرص في «الأخبار».'),
          _label('الاختصاص (اختياري)'),
          TextField(
            controller: _field,
            decoration: const InputDecoration(hintText: 'مثال : إعلامية التصرف', prefixIcon: Icon(Icons.school_outlined)),
          ),
          _label('العام'),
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
    required this.controllerOf,
    required this.invalid,
    required this.onChanged,
  });

  final BacSectionInfo info;
  final String Function(String) labelOf;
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
                  helperText: info.coefficients[s] != null ? 'معامل ${info.coefficients[s]}' : ' ',
                  errorText: invalid == s ? 'بين 0 و20' : null,
                  isDense: true,
                ),
              ),
            ),
        ],
      );
    });
  }
}
