import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/common.dart';
import '../../l10n/strings.dart';
import '../../models/enums.dart';
import '../../services/riasec_service.dart';
import '../../state/app_state.dart';
import 'specialties_screen.dart';

/// Test d'orientation RIASEC (Holland).
///
/// 1. Les 18 questions sont lues dans la base (table riasec_questions).
/// 2. L'étudiant note chaque phrase de 1 à 5.
/// 3. Les réponses partent à la fonction serveur riasec-score, qui renvoie
///    le code à 3 lettres, les 6 pourcentages et les recommandations.
class RiasecScreen extends StatefulWidget {
  const RiasecScreen({super.key});

  @override
  State<RiasecScreen> createState() => _RiasecScreenState();
}

class _RiasecScreenState extends State<RiasecScreen> {
  late final RiasecService? _service = context.read<AppState>().riasec;
  List<RiasecQuestion>? _questions;
  final Map<int, int> _answers = {};
  RiasecResult? _result;
  bool _testing = false; // vrai pendant que l'étudiant répond
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  /// Charge le dernier résultat ; sans résultat, on commence le test.
  Future<void> _load() async {
    final service = _service;
    if (service == null) return;
    try {
      final last = await service.latest();
      if (!mounted) return;
      setState(() => _result = last);
      if (last == null) await _start();
    } catch (_) {
      if (mounted) setState(() => _error = context.tr('riasec.error'));
    }
  }

  Future<void> _start() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final qs = _questions ?? await _service!.questions();
      if (!mounted) return;
      setState(() {
        _questions = qs;
        _answers.clear();
        _testing = true;
      });
    } catch (_) {
      if (mounted) setState(() => _error = context.tr('riasec.error'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _submit() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final result = await _service!.submit(_answers);
      if (!mounted) return;
      setState(() {
        _result = result;
        _testing = false;
      });
      showToast(context, context.tr('riasec.saved'));
    } catch (_) {
      if (mounted) setState(() => _error = context.tr('riasec.error'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final Widget body;
    if (_service == null) {
      body = EmptyState(icon: Icons.cloud_off_rounded, text: context.tr('riasec.onlineOnly'));
    } else if (_testing && _questions != null) {
      body = _questionsView(context);
    } else if (_result != null) {
      body = _resultView(context, _result!);
    } else if (_error != null) {
      body = EmptyState(icon: Icons.error_outline_rounded, text: _error!);
    } else {
      body = const Loading();
    }
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('riasec.title'))),
      body: SafeArea(child: body),
    );
  }

  // ------------------------------------------------------------ Questions
  Widget _questionsView(BuildContext context) {
    final qs = _questions!;
    final t = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Text(context.tr('riasec.intro'), style: t.bodyMedium),
        const SizedBox(height: 8),
        KProgressBar(_answers.length / qs.length),
        const SizedBox(height: 4),
        Text(context.tr('riasec.progress', {'n': _answers.length, 'total': qs.length}), style: t.bodySmall),
        const SizedBox(height: 14),
        for (final (i, q) in qs.indexed)
          KCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${i + 1}. ${q.text.on(context)}', style: t.titleSmall),
                const SizedBox(height: 10),
                // Échelle de 1 (pas du tout moi) à 5 (tout à fait moi).
                Row(
                  children: [
                    for (var v = 1; v <= 5; v++)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 3),
                          child: ChoiceChip(
                            label: Center(child: Text('$v')),
                            selected: _answers[q.id] == v,
                            onSelected: (_) => setState(() => _answers[q.id] = v),
                            showCheckmark: false,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Expanded(child: Text(context.tr('riasec.low'), style: t.bodySmall)),
                    Expanded(
                      child: Text(context.tr('riasec.high'), style: t.bodySmall, textAlign: TextAlign.end),
                    ),
                  ],
                ),
              ],
            ),
          ),
        if (_error != null) Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(_error!, style: const TextStyle(color: AppColors.red)),
        ),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: _busy || _answers.length < qs.length ? null : _submit,
          child: _busy
              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
              : Text(context.tr('riasec.submit')),
        ),
      ],
    );
  }

  // ------------------------------------------------------------ Résultat
  Widget _resultView(BuildContext context, RiasecResult r) {
    final t = Theme.of(context).textTheme;
    final state = context.read<AppState>();
    final target = state.student?.status == StudyStatus.prepa ? StudyStatus.prepa : StudyStatus.bac;
    const letters = ['R', 'I', 'A', 'S', 'E', 'C'];
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        // Le code à 3 lettres.
        KCard(
          child: Column(
            children: [
              Text(context.tr('riasec.yourCode'), style: t.bodyMedium),
              const SizedBox(height: 8),
              Text(r.code.split('').join(' · '),
                  textDirection: TextDirection.ltr,
                  style: t.displaySmall?.copyWith(fontWeight: FontWeight.w800, color: AppColors.navy)),
              const SizedBox(height: 6),
              Text(
                r.code.split('').map((l) => context.tr('riasec.dim.$l')).join(' · '),
                style: t.bodySmall,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
        // Les 6 barres, animées.
        KCard(
          child: Column(
            children: [
              for (final l in letters)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 110,
                        child: Text('$l · ${context.tr('riasec.dim.$l')}',
                            style: TextStyle(fontWeight: r.code.contains(l) ? FontWeight.w800 : FontWeight.w500),
                            overflow: TextOverflow.ellipsis),
                      ),
                      Expanded(
                        child: KProgressBar(
                          (r.scores[l] ?? 0) / 100,
                          color: r.code.contains(l) ? AppColors.blue : AppColors.faint,
                        ),
                      ),
                      SizedBox(
                        width: 44,
                        child: Text('${r.scores[l] ?? 0}%', textAlign: TextAlign.end, style: t.bodySmall),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        // Domaines proposés : un appui ouvre leurs spécialités.
        if (r.domains.isNotEmpty) ...[
          SectionTitle(context.tr('riasec.domains')),
          for (final d in r.domains)
            if (state.catalog.domain(target, d.code) case final domain?)
              KCard(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => SpecialtiesScreen(domain: domain)),
                ),
                child: Row(
                  children: [
                    Expanded(child: Text(d.name.on(context), style: t.titleSmall)),
                    const Icon(Icons.chevron_right_rounded),
                  ],
                ),
              ),
        ],
        if (r.specialties.isNotEmpty) ...[
          SectionTitle(context.tr('riasec.specialties')),
          for (final s in r.specialties)
            KCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(s.name.on(context), style: t.titleSmall),
                  if (s.place != null) Text(s.place!.on(context), style: t.bodySmall),
                ],
              ),
            ),
        ],
        if (r.domains.isEmpty && r.specialties.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(context.tr('riasec.redoForSuggestions'), style: t.bodySmall),
          ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: _busy ? null : _start,
          icon: const Icon(Icons.refresh_rounded),
          label: Text(context.tr('riasec.redo')),
        ),
        ExampleNote(context.tr('riasec.note')),
      ],
    );
  }
}
