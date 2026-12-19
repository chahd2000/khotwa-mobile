import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/common.dart';
import '../../l10n/strings.dart';
import '../../models/enums.dart';
import '../../services/riasec_service.dart';
import '../../state/app_state.dart';
import 'specialties_screen.dart';
import '../profile/points_screen.dart';

/// Test d'orientation RIASEC (Holland).
///
/// 1. Les affirmations (version Bac ou Prépa) sont lues dans la base.
/// 2. Une affirmation à la fois : l'étudiant choisit de 1 à 5 et passe
///    automatiquement à la suivante ; il peut revenir en arrière.
/// 3. Après la dernière, les réponses partent à la fonction serveur
///    riasec-score, qui renvoie le code, les pourcentages et les
///    domaines proposés (avec la raison de chaque proposition).
class RiasecScreen extends StatefulWidget {
  const RiasecScreen({super.key, this.startTest = false});

  /// Vrai : commencer directement le test (bouton de l'accueil).
  final bool startTest;

  @override
  State<RiasecScreen> createState() => _RiasecScreenState();
}

class _RiasecScreenState extends State<RiasecScreen> {
  late final AppState _state = context.read<AppState>();
  late final RiasecService? _service = _state.riasec;

  List<RiasecQuestion>? _questions;
  Map<String, RiasecDimension> _dimensions = const {};
  final Map<int, int> _answers = {};
  int _index = 0; // question affichée
  RiasecResult? _result;
  bool _testing = false;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  /// Charge les descriptions des profils et le dernier résultat.
  Future<void> _load() async {
    final service = _service;
    if (service == null) return;
    setState(() => _error = null);
    try {
      final dims = await service.dimensions();
      final last = widget.startTest ? null : await service.latest();
      if (!mounted) return;
      setState(() {
        _dimensions = dims;
        _result = last;
      });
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
      final qs = _questions ?? await _service!.questions(_state.student!.status);
      if (!mounted) return;
      setState(() {
        _questions = qs;
        _answers.clear();
        _index = 0;
        _testing = true;
      });
    } catch (_) {
      if (mounted) setState(() => _error = context.tr('riasec.error'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Vrai pendant le petit délai avant la question suivante : un deuxième
  /// appui est ignoré (sinon une question pourrait être sautée).
  bool _advancing = false;

  /// Réponse à la question affichée, puis question suivante (ou envoi).
  Future<void> _answer(int value) async {
    if (_advancing) return;
    final qs = _questions!;
    _advancing = true;
    setState(() => _answers[qs[_index].id] = value);
    await Future.delayed(const Duration(milliseconds: 220)); // on voit le choix
    if (!mounted) return;
    _advancing = false;

    // Prochaine question sans réponse, après celle-ci (puis depuis le début).
    final next = _nextUnanswered(qs);
    if (next != null) {
      setState(() => _index = next);
    } else {
      await _submit(); // toutes les réponses sont là
    }
  }

  int? _nextUnanswered(List<RiasecQuestion> qs) {
    for (var i = _index + 1; i < qs.length; i++) {
      if (!_answers.containsKey(qs[i].id)) return i;
    }
    for (var i = 0; i < qs.length; i++) {
      if (!_answers.containsKey(qs[i].id)) return i;
    }
    return null;
  }

  Future<void> _submit() async {
    final qs = _questions!;
    if (_answers.length < qs.length) {
      // Sécurité : on ne part jamais au serveur avec une réponse manquante.
      setState(() => _index = _nextUnanswered(qs) ?? _index);
      return;
    }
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
      _state.refresh(); // l'accueil affiche le nouveau code
      celebrateRewards(context); // +30 points la première fois
    } on RiasecException catch (e) {
      if (mounted) setState(() => _error = '${context.tr('riasec.refused')} ${e.message}');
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
      body = _questionView(context);
    } else if (_result != null) {
      body = _resultView(context, _result!);
    } else if (_error != null) {
      body = EmptyState(
        icon: Icons.error_outline_rounded,
        text: _error!,
        action: OutlinedButton(onPressed: _load, child: Text(context.tr('riasec.retry'))),
      );
    } else {
      body = const Loading();
    }
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('riasec.title'))),
      body: SafeArea(child: body),
    );
  }

  // =============================================================== Question
  Widget _questionView(BuildContext context) {
    final qs = _questions!;
    final q = qs[_index];
    final t = Theme.of(context).textTheme;
    if (_busy && _answers.length == qs.length) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(context.tr('riasec.computing'), style: t.bodyMedium),
          ],
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(context.tr('riasec.questionOf', {'n': _index + 1, 'total': qs.length}), style: t.bodySmall),
          const SizedBox(height: 6),
          KProgressBar((_index + 1) / qs.length, color: AppColors.blue),
          const SizedBox(height: 28),
          // L'affirmation, avec une petite animation à chaque changement.
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: SingleChildScrollView(
                key: ValueKey(q.id),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(context.tr('riasec.statementHint'), style: t.bodySmall),
                    const SizedBox(height: 10),
                    Text(q.text.on(context), style: t.titleLarge?.copyWith(height: 1.35)),
                    const SizedBox(height: 24),
                    for (var v = 5; v >= 1; v--) _choice(context, q.id, v),
                  ],
                ),
              ),
            ),
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(_error!, style: const TextStyle(color: AppColors.red)),
            ),
          Row(
            children: [
              TextButton.icon(
                onPressed: _index == 0 ? null : () => setState(() => _index--),
                icon: const Icon(Icons.arrow_back_rounded),
                label: Text(context.tr('riasec.previous')),
              ),
              const Spacer(),
              // Après un retour en arrière : avancer sans changer la réponse.
              if (_answers.containsKey(q.id) && _index < qs.length - 1)
                TextButton(
                  onPressed: () => setState(() => _index++),
                  child: Text(context.tr('riasec.next')),
                ),
              if (_answers.length == qs.length && _index == qs.length - 1)
                FilledButton(onPressed: _submit, child: Text(context.tr('riasec.submit'))),
            ],
          ),
        ],
      ),
    );
  }

  /// Un bouton de réponse : 5 = tout à fait moi … 1 = pas du tout moi.
  Widget _choice(BuildContext context, int questionId, int value) {
    final selected = _answers[questionId] == value;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: selected ? AppColors.blueSoft : AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: selected ? AppColors.blue : AppColors.greySoft, width: selected ? 2 : 1),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => _answer(value),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 14,
                  backgroundColor: selected ? AppColors.blue : AppColors.greySoft,
                  child: Text('$value',
                      style: TextStyle(fontWeight: FontWeight.w800, color: selected ? Colors.white : AppColors.navy)),
                ),
                const SizedBox(width: 12),
                Expanded(child: Text(context.tr('riasec.scale.$value'))),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // =============================================================== Résultat
  Widget _resultView(BuildContext context, RiasecResult r) {
    final t = Theme.of(context).textTheme;
    final letters = r.code.split('');
    String name(String l) => _dimensions[l]?.name.on(context) ?? l;
    final target = _state.student?.status == StudyStatus.prepa ? StudyStatus.prepa : StudyStatus.bac;

    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        // ---- Le code à 3 lettres et une phrase d'explication.
        KCard(
          child: Column(
            children: [
              Text(context.tr('riasec.yourCode'), style: t.bodyMedium),
              const SizedBox(height: 8),
              Text(letters.join(' · '),
                  textDirection: TextDirection.ltr,
                  style: t.displaySmall?.copyWith(fontWeight: FontWeight.w800, color: AppColors.navy)),
              const SizedBox(height: 6),
              Text(letters.map(name).join(' · '), style: t.titleSmall, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              Text(
                context.tr('riasec.codeExplain', {'a': name(letters[0]), 'b': name(letters[1]), 'c': name(letters[2])}),
                style: t.bodyMedium,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),

        // ---- Ce que veut dire chaque lettre du code.
        SectionTitle(context.tr('riasec.meaning')),
        for (final (i, l) in letters.indexed)
          if (_dimensions[l] case final d?)
            KCard(
              accent: i == 0 ? AppColors.blue : null,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text('${i + 1}. $l · ${d.name.on(context)}',
                            style: t.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                      ),
                      Pill('${r.scores[l] ?? 0}%', background: AppColors.blueSoft, foreground: AppColors.navy),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(d.summary.on(context), style: t.bodyMedium),
                  const SizedBox(height: 8),
                  _labelled(context, Icons.star_outline_rounded, context.tr('riasec.strengths'), d.strengths.on(context)),
                  _labelled(context, Icons.place_outlined, context.tr('riasec.environments'), d.environments.on(context)),
                ],
              ),
            ),

        // ---- Les 6 profils, en barres animées.
        SectionTitle(context.tr('riasec.allScores')),
        KCard(
          child: Column(
            children: [
              for (final l in const ['R', 'I', 'A', 'S', 'E', 'C'])
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 120,
                        child: Text('$l · ${name(l)}',
                            style: TextStyle(fontWeight: letters.contains(l) ? FontWeight.w800 : FontWeight.w500),
                            overflow: TextOverflow.ellipsis),
                      ),
                      Expanded(
                        child: KProgressBar((r.scores[l] ?? 0) / 100,
                            color: letters.contains(l) ? AppColors.blue : AppColors.faint),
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

        // ---- Les domaines proposés et POURQUOI.
        if (r.domains.isNotEmpty) ...[
          SectionTitle(context.tr('riasec.domains')),
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(context.tr('riasec.domainsExplain'), style: t.bodySmall),
          ),
          for (final d in r.domains)
            KCard(
              onTap: switch (_state.catalog.domain(target, d.code)) {
                final domain? => () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => SpecialtiesScreen(domain: domain)),
                    ),
                null => null,
              },
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(child: Text(d.name.on(context), style: t.titleSmall)),
                      const Icon(Icons.chevron_right_rounded),
                    ],
                  ),
                  if (d.description != null) ...[
                    const SizedBox(height: 4),
                    Text(d.description!.on(context), style: t.bodySmall),
                  ],
                  if (d.matchedLetters.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.blueSoft,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        context.tr('riasec.why', {'profiles': d.matchedLetters.map(name).join(' + ')}),
                        style: t.bodySmall?.copyWith(color: AppColors.navy),
                      ),
                    ),
                  ],
                ],
              ),
            ),
        ],

        // ---- Quelques spécialités tunisiennes de ces domaines.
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

  Widget _labelled(BuildContext context, IconData icon, String label, String text) => Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 16, color: AppColors.faint),
            const SizedBox(width: 6),
            Expanded(
              child: Text.rich(TextSpan(children: [
                TextSpan(text: '$label : ', style: const TextStyle(fontWeight: FontWeight.w700)),
                TextSpan(text: text),
              ])),
            ),
          ],
        ),
      );
}
