import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

/// Carte blanche arrondie (20 px) utilisée partout.
class KCard extends StatelessWidget {
  const KCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.accent,
    this.margin = const EdgeInsets.only(bottom: 12),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  /// Bordure colorée du côté du début de lecture (droite en RTL).
  final Color? accent;
  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppTheme.radius);
    Widget content = Padding(padding: padding, child: child);
    if (accent != null) {
      content = Container(
        decoration: BoxDecoration(
          border: BorderDirectional(start: BorderSide(color: accent!, width: 4)),
        ),
        child: content,
      );
    }
    return Padding(
      padding: margin,
      child: Material(
        color: Colors.white,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        elevation: 0,
        shadowColor: const Color(0x0B1D3557),
        child: onTap == null ? content : InkWell(onTap: onTap, child: content),
      ),
    );
  }
}

/// Pastille (tag).
class Pill extends StatelessWidget {
  const Pill(this.text, {super.key, this.background = AppColors.greySoft, this.foreground = AppColors.muted});

  const Pill.red(this.text, {super.key})
      : background = AppColors.red,
        foreground = Colors.white;

  const Pill.green(this.text, {super.key})
      : background = AppColors.greenSoft,
        foreground = AppColors.greenText;

  const Pill.amber(this.text, {super.key})
      : background = AppColors.amberSoft,
        foreground = AppColors.amberText;

  const Pill.blue(this.text, {super.key})
      : background = AppColors.blueSoft,
        foreground = AppColors.blue;

  final String text;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
        decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(999)),
        child: Text(text,
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: foreground)),
      );
}

/// Barre de progression verte.
class KProgressBar extends StatelessWidget {
  const KProgressBar(this.value, {super.key, this.color = AppColors.green, this.track = const Color(0xFFEDF2EF)});

  final double value;
  final Color color;
  final Color track;

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(99),
        child: LinearProgressIndicator(
          value: value.isNaN || value < 0 ? 0.0 : (value > 1 ? 1.0 : value),
          minHeight: 7,
          color: color,
          backgroundColor: track,
        ),
      );
}

/// Pastille d'icône sur fond teinté.
class IconTile extends StatelessWidget {
  const IconTile({super.key, required this.child, this.background = AppColors.amberSoft, this.size = 48});

  final Widget child;
  final Color background;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(16)),
        child: child,
      );
}

/// Titre de section avec lien « voir plus ».
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.title, {super.key, this.action, this.onAction});

  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 8, bottom: 8),
        child: Row(
          children: [
            Expanded(child: Text(title, style: Theme.of(context).textTheme.titleMedium)),
            if (action != null) TextButton(onPressed: onAction, child: Text(action!)),
          ],
        ),
      );
}

/// Avertissement « valeurs d'exemple » (règle : ne jamais inventer de
/// données officielles).
class ExampleNote extends StatelessWidget {
  const ExampleNote(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.info_outline, size: 16, color: AppColors.faint),
            const SizedBox(width: 6),
            Expanded(child: Text(text, style: Theme.of(context).textTheme.bodySmall)),
          ],
        ),
      );
}

/// État vide ou erreur dans une liste.
class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.icon, required this.text, this.action});

  final IconData icon;
  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) => KCard(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(icon, size: 36, color: AppColors.faint),
            const SizedBox(height: 10),
            Text(text, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyMedium),
            if (action != null) ...[const SizedBox(height: 12), action!],
          ],
        ),
      );
}

/// Toast : message court de confirmation.
void showToast(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Row(
        children: [
          const Icon(Icons.info_outline, color: Colors.white, size: 18),
          const SizedBox(width: 8),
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
  String cancelLabel = 'إلغاء',
  IconData icon = Icons.logout_rounded,
  bool destructive = true,
}) async {
  final result = await showModalBottomSheet<bool>(
    context: context,
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconTile(
              background: destructive ? AppColors.redSoft : AppColors.blueSoft,
              size: 56,
              child: Icon(icon, color: destructive ? AppColors.red : AppColors.blue),
            ),
            const SizedBox(height: 12),
            Text(title, style: Theme.of(ctx).textTheme.titleLarge, textAlign: TextAlign.center),
            const SizedBox(height: 6),
            Text(message, style: Theme.of(ctx).textTheme.bodyMedium, textAlign: TextAlign.center),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                style: destructive ? FilledButton.styleFrom(backgroundColor: AppColors.red) : null,
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(confirmLabel),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(cancelLabel),
              ),
            ),
          ],
        ),
      ),
    ),
  );
  return result ?? false;
}

/// Date en chiffres (jj/mm/aaaa), affichée en sens gauche-droite.
String formatDate(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

/// « باقي 3 أيام », « غدوة », « اليوم », « تسكّرت ».
String daysLeftLabel(int d) {
  if (d < 0) return 'تسكّرت';
  if (d == 0) return 'اليوم';
  if (d == 1) return 'غدوة';
  if (d == 2) return 'باقي يومين';
  return 'باقي $d ${d <= 10 ? "أيام" : "يوم"}';
}
