import 'package:flutter/material.dart';

import '../../l10n/strings.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

/// Carte blanche arrondie, bordure fine et ombre très douce.
class KCard extends StatelessWidget {
  const KCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.onTap,
    this.accent,
    this.color = AppColors.surface,
    this.margin = const EdgeInsets.only(bottom: 14),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  /// Barre colorée verticale du côté du début de lecture (urgent, non lu…).
  final Color? accent;
  final Color color;
  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppTheme.radius);
    Widget content = Padding(padding: padding, child: child);
    if (accent != null) {
      content = Stack(
        children: [
          content,
          PositionedDirectional(
            start: 0,
            top: 16,
            bottom: 16,
            child: Container(
              width: 4,
              decoration: BoxDecoration(
                color: accent,
                borderRadius: const BorderRadiusDirectional.horizontal(end: Radius.circular(4)),
              ),
            ),
          ),
        ],
      );
    }
    return Padding(
      padding: margin,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: color,
          borderRadius: radius,
          border: Border.all(color: AppColors.line),
          boxShadow: AppColors.shadow,
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: radius,
          clipBehavior: Clip.antiAlias,
          child: onTap == null ? content : InkWell(onTap: onTap, child: content),
        ),
      ),
    );
  }
}

/// Pastille (tag).
class Pill extends StatelessWidget {
  const Pill(this.text, {super.key, this.background = AppColors.greySoft, this.foreground = AppColors.muted, this.icon});

  const Pill.red(this.text, {super.key, this.icon})
      : background = AppColors.red,
        foreground = Colors.white;

  const Pill.green(this.text, {super.key, this.icon})
      : background = AppColors.greenSoft,
        foreground = AppColors.greenText;

  const Pill.amber(this.text, {super.key, this.icon})
      : background = AppColors.amberSoft,
        foreground = AppColors.amberText;

  const Pill.blue(this.text, {super.key, this.icon})
      : background = AppColors.blueSoft,
        foreground = AppColors.blue;

  final String text;
  final Color background;
  final Color foreground;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(999)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[Icon(icon, size: 13, color: foreground), const SizedBox(width: 4)],
            Flexible(
              child: Text(
                text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: foreground, height: 1.2),
              ),
            ),
          ],
        ),
      );
}

/// Barre de progression arrondie.
class KProgressBar extends StatelessWidget {
  const KProgressBar(this.value, {super.key, this.color = AppColors.green, this.track = AppColors.greySoft, this.height = 8});

  final double value;
  final Color color;
  final Color track;
  final double height;

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(99),
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: value.isNaN || value < 0 ? 0.0 : (value > 1 ? 1.0 : value)),
          duration: const Duration(milliseconds: 450),
          curve: Curves.easeOutCubic,
          builder: (context, v, _) => LinearProgressIndicator(
            value: v,
            minHeight: height,
            color: color,
            backgroundColor: track,
          ),
        ),
      );
}

/// Icône ou emoji sur fond teinté arrondi.
class IconTile extends StatelessWidget {
  const IconTile({super.key, required this.child, this.background = AppColors.amberSoft, this.size = 50});

  final Widget child;
  final Color background;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(size * 0.34)),
        child: child,
      );
}

/// Titre de section avec lien « voir tout ».
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.title, {super.key, this.action, this.onAction});

  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 14, bottom: 10),
        child: Row(
          children: [
            Expanded(
              child: Text(title, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 17.5)),
            ),
            if (action != null)
              TextButton(
                onPressed: onAction,
                style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 8), minimumSize: const Size(0, 34)),
                child: Text(action!),
              ),
          ],
        ),
      );
}

/// Avertissement discret (valeurs d'exemple, informations à vérifier).
class ExampleNote extends StatelessWidget {
  const ExampleNote(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: AppColors.surfaceAlt, borderRadius: BorderRadius.circular(14)),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.info_outline_rounded, size: 17, color: AppColors.faint),
            const SizedBox(width: 8),
            Expanded(child: Text(text, style: Theme.of(context).textTheme.bodySmall)),
          ],
        ),
      );
}

/// État vide d'une liste.
class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.icon, required this.text, this.action});

  final IconData icon;
  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) => KCard(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
        child: Column(
          children: [
            IconTile(background: AppColors.surfaceAlt, size: 60, child: Icon(icon, size: 28, color: AppColors.faint)),
            const SizedBox(height: 12),
            Text(text, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyMedium),
            if (action != null) ...[const SizedBox(height: 14), action!],
          ],
        ),
      );
}

/// Petit bouton carré arrondi pour les en-têtes (langue, notifications…).
class HeaderButton extends StatelessWidget {
  const HeaderButton({super.key, required this.child, required this.onTap, required this.tooltip});

  final Widget child;
  final VoidCallback onTap;
  final String tooltip;

  @override
  Widget build(BuildContext context) => Tooltip(
        message: tooltip,
        child: Semantics(
          button: true,
          label: tooltip,
          child: Material(
            color: AppColors.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
              side: const BorderSide(color: AppColors.line),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: SizedBox(height: 46, child: Center(child: child)),
            ),
          ),
        ),
      );
}

/// Indicateur de chargement centré.
class Loading extends StatelessWidget {
  const Loading({super.key});

  @override
  Widget build(BuildContext context) => const Padding(
        padding: EdgeInsets.all(40),
        child: Center(child: CircularProgressIndicator(strokeWidth: 2.6)),
      );
}

/// Toast : message court de confirmation.
void showToast(BuildContext context, String message, {IconData icon = Icons.check_circle_rounded}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Row(
        children: [
          Icon(icon, color: Colors.white, size: 20),
          const SizedBox(width: 10),
          Expanded(child: Text(message)),
        ],
      ),
      duration: const Duration(milliseconds: 2600),
    ));
}

/// Feuille de confirmation en bas de l'écran. Renvoie vrai si confirmé.
Future<bool> showConfirmSheet(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  String? cancelLabel,
  IconData icon = Icons.logout_rounded,
  bool destructive = true,
}) async {
  final cancel = cancelLabel ?? context.tr('common.cancel');
  final result = await showModalBottomSheet<bool>(
    context: context,
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconTile(
              background: destructive ? AppColors.redSoft : AppColors.blueSoft,
              size: 64,
              child: Icon(icon, color: destructive ? AppColors.red : AppColors.blue, size: 28),
            ),
            const SizedBox(height: 14),
            Text(title, style: Theme.of(ctx).textTheme.titleLarge, textAlign: TextAlign.center),
            const SizedBox(height: 6),
            Text(message, style: Theme.of(ctx).textTheme.bodyMedium?.copyWith(color: AppColors.muted), textAlign: TextAlign.center),
            const SizedBox(height: 22),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                style: destructive ? FilledButton.styleFrom(backgroundColor: AppColors.red) : null,
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(confirmLabel),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(onPressed: () => Navigator.pop(ctx, false), child: Text(cancel)),
            ),
          ],
        ),
      ),
    ),
  );
  return result ?? false;
}

/// Date en chiffres (jj/mm/aaaa).
String formatDate(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

/// « Fermé », « aujourd'hui », « demain », « encore 3 jours ».
String daysLeftLabel(BuildContext context, int? d) {
  if (d == null) return context.tr('days.ongoing');
  if (d < 0) return context.tr('days.closed');
  if (d == 0) return context.tr('days.today');
  if (d == 1) return context.tr('days.tomorrow');
  return context.tr('days.left', {'n': d});
}
