import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/link_launcher.dart';
import '../../core/widgets/common.dart';
import '../../l10n/strings.dart';
import '../../models/content.dart';
import '../chat/chat_screen.dart';
import '../orientation/riasec_screen.dart';
import '../orientation/specialties_screen.dart';
import '../resources/resources_screen.dart';

/// Affiche un bloc de contenu d'un conseil.
class ArticleBlockView extends StatelessWidget {
  const ArticleBlockView(this.block, {super.key});

  final ArticleBlock block;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 18),
        child: switch (block) {
          VideoBlock b => _VideoCard(b),
          TestimonyBlock b => _TestimonyCard(b),
          QuizBlock b => _QuizCard(b),
          ToolBlock(tool: 'pomodoro') => const _PomodoroTool(),
          ToolBlock(tool: 'breathing') => const _BreathingTool(),
          ToolBlock(tool: 'budget') => const _BudgetTool(),
          ToolBlock() => const SizedBox.shrink(),
          TipsBlock b => _TipsCard(b),
          LinksBlock b => _LinksCard(b),
          HelpBlock b => _HelpCard(b),
          ActionBlock b => _ActionButton(b),
        },
      );
}

/// Titre de bloc avec une icône.
class _BlockTitle extends StatelessWidget {
  const _BlockTitle(this.icon, this.text, {this.color = AppColors.blue});

  final IconData icon;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Row(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 8),
            Expanded(child: Text(text, style: Theme.of(context).textTheme.titleMedium)),
          ],
        ),
      );
}

// ---------------------------------------------------------------------------
// Vidéo YouTube
// ---------------------------------------------------------------------------
class _VideoCard extends StatelessWidget {
  const _VideoCard(this.v);

  final VideoBlock v;

  @override
  Widget build(BuildContext context) {
    final lang = switch (v.lang) { 'ar' => 'العربية', 'en' => 'English', 'fr' => 'Français', _ => null };
    return KCard(
      padding: EdgeInsets.zero,
      onTap: () => openExternalLink(context, v.url),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    v.thumbnail,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(color: AppColors.navy),
                  ),
                  Container(color: const Color(0x33000000)),
                  const Center(
                    child: CircleAvatar(
                      radius: 28,
                      backgroundColor: Color(0xFFFF0000),
                      child: Icon(Icons.play_arrow_rounded, color: Colors.white, size: 38),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(spacing: 6, runSpacing: 6, children: [
                  Pill.red(context.tr('block.video'), icon: Icons.smart_display_rounded),
                  if (lang != null) Pill(lang, icon: Icons.translate_rounded),
                ]),
                const SizedBox(height: 8),
                Text(v.title, style: const TextStyle(fontWeight: FontWeight.w800, height: 1.4)),
                if (v.by != null) ...[
                  const SizedBox(height: 2),
                  Text(v.by!, style: Theme.of(context).textTheme.bodySmall),
                ],
                if (v.note != null) ...[
                  const SizedBox(height: 6),
                  Text(v.note!.on(context), style: Theme.of(context).textTheme.bodyMedium),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Témoignage
// ---------------------------------------------------------------------------
class _TestimonyCard extends StatelessWidget {
  const _TestimonyCard(this.b);

  final TestimonyBlock b;

  @override
  Widget build(BuildContext context) => KCard(
        color: AppColors.mint,
        onTap: b.url == null ? null : () => openExternalLink(context, b.url),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.format_quote_rounded, color: AppColors.greenText, size: 28),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(context.tr('block.testimony'),
                      style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.greenText)),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(b.text.on(context), style: Theme.of(context).textTheme.bodyLarge),
            const SizedBox(height: 8),
            Text('— ${b.who.on(context)}', style: const TextStyle(fontWeight: FontWeight.w700)),
            if (b.url != null) ...[
              const SizedBox(height: 6),
              Text(context.tr('block.seeSource'),
                  style: const TextStyle(color: AppColors.blue, fontWeight: FontWeight.w700)),
            ],
          ],
        ),
      );
}

// ---------------------------------------------------------------------------
// Auto-évaluation
// ---------------------------------------------------------------------------
class _QuizCard extends StatefulWidget {
  const _QuizCard(this.q);

  final QuizBlock q;

  @override
  State<_QuizCard> createState() => _QuizCardState();
}

class _QuizCardState extends State<_QuizCard> {
  late final List<int?> _answers = List.filled(widget.q.questions.length, null);
  bool _showResult = false;

  bool get _complete => !_answers.contains(null);

  @override
  Widget build(BuildContext context) {
    final q = widget.q;
    final t = Theme.of(context).textTheme;
    final total = _answers.fold<int>(0, (s, a) => s + (a ?? 0));
    return KCard(
      color: AppColors.blueSoft,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _BlockTitle(Icons.quiz_rounded, q.title.on(context)),
          if (q.intro != null) Text(q.intro!.on(context), style: t.bodyMedium),
          for (var i = 0; i < q.questions.length; i++) ...[
            const SizedBox(height: 14),
            Text('${i + 1}. ${q.questions[i].on(context)}', style: const TextStyle(fontWeight: FontWeight.w700, height: 1.4)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final o in q.options)
                  ChoiceChip(
                    label: Text(o.label.on(context)),
                    selected: _answers[i] == o.score,
                    onSelected: (_) => setState(() {
                      _answers[i] = o.score;
                      _showResult = false;
                    }),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 16),
          if (_showResult && _complete) ...[
            Builder(builder: (context) {
              final r = q.resultFor(total);
              return Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(context.tr('block.quizScore', {'n': total, 'max': q.maxScore}), style: t.bodySmall),
                    const SizedBox(height: 4),
                    Text(r.title.on(context), style: t.titleMedium),
                    const SizedBox(height: 6),
                    Text(r.text.on(context), style: t.bodyMedium),
                  ],
                ),
              );
            }),
            const SizedBox(height: 8),
            Text(context.tr('block.quizNote'), style: t.bodySmall),
            TextButton.icon(
              onPressed: () => setState(() {
                _answers.fillRange(0, _answers.length, null);
                _showResult = false;
              }),
              icon: const Icon(Icons.refresh_rounded),
              label: Text(context.tr('block.quizRetry')),
            ),
          ] else
            FilledButton(
              onPressed: _complete ? () => setState(() => _showResult = true) : null,
              child: Text(context.tr(_complete ? 'block.quizSee' : 'block.quizAnswerAll')),
            ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Outil : minuteur Pomodoro (25 min de travail, 5 min de pause, longue pause après 4)
// ---------------------------------------------------------------------------
class _PomodoroTool extends StatefulWidget {
  const _PomodoroTool();

  @override
  State<_PomodoroTool> createState() => _PomodoroToolState();
}

class _PomodoroToolState extends State<_PomodoroTool> {
  static const work = 25 * 60;
  static const shortBreak = 5 * 60;
  static const longBreak = 15 * 60;

  Timer? _timer;
  bool _working = true;
  int _done = 0;
  int _left = work;

  int get _length => _working ? work : (_done % 4 == 0 && _done > 0 ? longBreak : shortBreak);

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _toggle() {
    if (_timer != null) {
      _timer!.cancel();
      setState(() => _timer = null);
      return;
    }
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        _left--;
        if (_left > 0) return;
        // Fin d'une période : on passe à la suivante et on fait vibrer le téléphone.
        HapticFeedback.heavyImpact();
        SystemSound.play(SystemSoundType.alert);
        if (_working) _done++;
        _working = !_working;
        _left = _length;
      });
    });
    setState(() {});
  }

  void _reset() {
    _timer?.cancel();
    setState(() {
      _timer = null;
      _working = true;
      _done = 0;
      _left = work;
    });
  }

  @override
  Widget build(BuildContext context) {
    final m = (_left ~/ 60).toString().padLeft(2, '0');
    final s = (_left % 60).toString().padLeft(2, '0');
    final color = _working ? AppColors.red : AppColors.green;
    return KCard(
      child: Column(
        children: [
          _BlockTitle(Icons.timer_rounded, context.tr('tool.pomodoro'), color: AppColors.red),
          SizedBox(
            width: 170,
            height: 170,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox.expand(
                  child: CircularProgressIndicator(
                    value: 1 - _left / _length,
                    strokeWidth: 10,
                    color: color,
                    backgroundColor: AppColors.greySoft,
                    strokeCap: StrokeCap.round,
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('$m:$s',
                        textDirection: TextDirection.ltr,
                        style: TextStyle(fontSize: 38, fontWeight: FontWeight.w800, color: color)),
                    Text(context.tr(_working ? 'tool.focus' : 'tool.break'), style: const TextStyle(fontWeight: FontWeight.w700)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Text(context.tr('tool.pomodoroDone', {'n': _done}), style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              FilledButton.icon(
                onPressed: _toggle,
                icon: Icon(_timer == null ? Icons.play_arrow_rounded : Icons.pause_rounded),
                label: Text(context.tr(_timer == null ? 'tool.start' : 'tool.pause')),
              ),
              const SizedBox(width: 10),
              OutlinedButton.icon(onPressed: _reset, icon: const Icon(Icons.restart_alt_rounded), label: Text(context.tr('tool.reset'))),
            ],
          ),
          const SizedBox(height: 8),
          Text(context.tr('tool.pomodoroHint'), style: Theme.of(context).textTheme.bodySmall, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Outil : respiration guidée (cohérence cardiaque : 5 s inspiration, 5 s expiration, 5 min)
// ---------------------------------------------------------------------------
class _BreathingTool extends StatefulWidget {
  const _BreathingTool();

  @override
  State<_BreathingTool> createState() => _BreathingToolState();
}

class _BreathingToolState extends State<_BreathingTool> with SingleTickerProviderStateMixin {
  static const total = 5 * 60;

  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(seconds: 5));
  Timer? _timer;
  int _elapsed = 0;
  bool _inhale = true;

  @override
  void dispose() {
    _timer?.cancel();
    _c.dispose();
    super.dispose();
  }

  void _start() {
    _elapsed = 0;
    _inhale = true;
    _c.forward(from: 0);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        _elapsed++;
        if (_elapsed >= total) {
          _stop(finished: true);
          return;
        }
        if (_elapsed % 5 == 0) {
          _inhale = !_inhale;
          HapticFeedback.selectionClick();
          _inhale ? _c.forward(from: 0) : _c.reverse(from: 1);
        }
      });
    });
    setState(() {});
  }

  void _stop({bool finished = false}) {
    _timer?.cancel();
    _timer = null;
    _c.stop();
    if (finished) HapticFeedback.heavyImpact();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final running = _timer != null;
    final left = total - _elapsed;
    return KCard(
      child: Column(
        children: [
          _BlockTitle(Icons.air_rounded, context.tr('tool.breathing')),
          SizedBox(
            height: 190,
            child: Center(
              child: AnimatedBuilder(
                animation: _c,
                builder: (_, __) {
                  final size = 90 + 90 * Curves.easeInOut.transform(_c.value);
                  return Container(
                    width: size,
                    height: size,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: AppColors.brandGradient,
                      boxShadow: AppColors.shadow,
                    ),
                    child: Text(
                      running ? context.tr(_inhale ? 'tool.inhale' : 'tool.exhale') : '5 · 5',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16),
                    ),
                  );
                },
              ),
            ),
          ),
          if (running)
            Text(context.tr('tool.timeLeft', {'m': left ~/ 60, 's': (left % 60).toString().padLeft(2, '0')}),
                style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 10),
          FilledButton.icon(
            onPressed: running ? () => _stop() : _start,
            icon: Icon(running ? Icons.stop_rounded : Icons.play_arrow_rounded),
            label: Text(context.tr(running ? 'tool.stop' : 'tool.breathStart')),
          ),
          const SizedBox(height: 8),
          Text(context.tr('tool.breathingHint'), style: Theme.of(context).textTheme.bodySmall, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Outil : budget 50/30/20 et somme par jour
// ---------------------------------------------------------------------------
class _BudgetTool extends StatefulWidget {
  const _BudgetTool();

  @override
  State<_BudgetTool> createState() => _BudgetToolState();
}

class _BudgetToolState extends State<_BudgetTool> {
  final _amount = TextEditingController(text: '300');
  final _fixed = TextEditingController(text: '0');

  @override
  void dispose() {
    _amount.dispose();
    _fixed.dispose();
    super.dispose();
  }

  double _num(TextEditingController c) => double.tryParse(c.text.replaceAll(',', '.')) ?? 0;

  @override
  Widget build(BuildContext context) {
    final total = _num(_amount);
    final fixed = _num(_fixed);
    final free = (total - fixed).clamp(0, double.infinity).toDouble();
    String dt(double v) => '${v.toStringAsFixed(v >= 100 ? 0 : 1)} DT';
    Widget row(String label, double v, Color c) => Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Row(
            children: [
              Container(width: 10, height: 10, decoration: BoxDecoration(color: c, shape: BoxShape.circle)),
              const SizedBox(width: 8),
              Expanded(child: Text(label)),
              Text(dt(v), textDirection: TextDirection.ltr, style: const TextStyle(fontWeight: FontWeight.w800)),
            ],
          ),
        );
    return KCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _BlockTitle(Icons.calculate_rounded, context.tr('tool.budget'), color: AppColors.green),
          TextField(
            controller: _amount,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(labelText: context.tr('tool.budgetMonth'), suffixText: 'DT'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _fixed,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(labelText: context.tr('tool.budgetFixed'), suffixText: 'DT'),
          ),
          const SizedBox(height: 8),
          row(context.tr('tool.budgetNeeds'), free * 0.5, AppColors.blue),
          row(context.tr('tool.budgetWants'), free * 0.3, AppColors.amber),
          row(context.tr('tool.budgetSave'), free * 0.2, AppColors.green),
          const Divider(height: 24),
          Row(
            children: [
              const Icon(Icons.today_rounded, color: AppColors.navy),
              const SizedBox(width: 8),
              Expanded(child: Text(context.tr('tool.budgetDaily'), style: const TextStyle(fontWeight: FontWeight.w800))),
              Text(dt(free * 0.8 / 30), textDirection: TextDirection.ltr,
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: AppColors.navy)),
            ],
          ),
          const SizedBox(height: 6),
          Text(context.tr('tool.budgetHint'), style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Astuces, liens, numéros d'aide, boutons vers l'app
// ---------------------------------------------------------------------------
class _TipsCard extends StatelessWidget {
  const _TipsCard(this.b);

  final TipsBlock b;

  @override
  Widget build(BuildContext context) => KCard(
        color: AppColors.amberSoft,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _BlockTitle(Icons.lightbulb_rounded, b.title.on(context), color: AppColors.amberText),
            for (final i in b.items)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 3),
                      child: Icon(Icons.check_circle_rounded, size: 18, color: AppColors.amberText),
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: Text(i.on(context), style: const TextStyle(height: 1.45))),
                  ],
                ),
              ),
          ],
        ),
      );
}

class _LinksCard extends StatelessWidget {
  const _LinksCard(this.b);

  final LinksBlock b;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _BlockTitle(Icons.link_rounded, b.title.on(context)),
          for (final l in b.items)
            KCard(
              onTap: () => openExternalLink(context, l.url),
              child: Row(
                children: [
                  const IconTile(background: AppColors.blueSoft, size: 40, child: Icon(Icons.public_rounded, color: AppColors.blue)),
                  const SizedBox(width: 12),
                  Expanded(child: Text(l.label.on(context), style: const TextStyle(fontWeight: FontWeight.w700, height: 1.35))),
                  const Icon(Icons.open_in_new_rounded, size: 18, color: AppColors.faint),
                ],
              ),
            ),
        ],
      );
}

class _HelpCard extends StatelessWidget {
  const _HelpCard(this.b);

  final HelpBlock b;

  Future<void> _call(BuildContext context, String phone) async {
    final ok = await launchUrl(Uri(scheme: 'tel', path: phone)).catchError((_) => false);
    if (!ok && context.mounted) showToast(context, phone, icon: Icons.phone_rounded);
  }

  @override
  Widget build(BuildContext context) => KCard(
        color: AppColors.redSoft,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _BlockTitle(Icons.support_rounded, b.title.on(context), color: AppColors.red),
            for (final h in b.items)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(h.label.on(context), style: const TextStyle(fontWeight: FontWeight.w800)),
                          if (h.note != null) Text(h.note!.on(context), style: Theme.of(context).textTheme.bodySmall),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(backgroundColor: AppColors.red),
                      onPressed: () => _call(context, h.phone),
                      icon: const Icon(Icons.phone_rounded, size: 18),
                      label: Text(h.phone, textDirection: TextDirection.ltr),
                    ),
                  ],
                ),
              ),
          ],
        ),
      );
}

class _ActionButton extends StatelessWidget {
  const _ActionButton(this.b);

  final ActionBlock b;

  @override
  Widget build(BuildContext context) {
    final Widget? screen = switch (b.target) {
      'riasec' => const RiasecScreen(),
      'specialties' => const SpecialtiesScreen(),
      'chat' => const ChatScreen(),
      'resources' => const ResourcesScreen(),
      _ => null,
    };
    if (screen == null) return const SizedBox.shrink();
    final icon = switch (b.target) {
      'riasec' => Icons.psychology_alt_rounded,
      'specialties' => Icons.school_rounded,
      'chat' => Icons.support_agent_rounded,
      _ => Icons.travel_explore_rounded,
    };
    return OutlinedButton.icon(
      style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(50)),
      onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => screen)),
      icon: Icon(icon),
      label: Text(b.label.on(context)),
    );
  }
}
