import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Logo et titre en haut des écrans d'authentification.
class AuthHeader extends StatelessWidget {
  const AuthHeader({super.key, this.subtitle = 'رفيقك في الحياة الجامعية، خطوة بخطوة'});

  final String subtitle;

  @override
  Widget build(BuildContext context) => Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: const BoxDecoration(color: AppColors.blue, shape: BoxShape.circle),
            child: const Icon(Icons.explore_outlined, color: Colors.white, size: 28),
          ),
          const SizedBox(height: 10),
          const Text.rich(
            TextSpan(children: [
              TextSpan(text: 'خطوة ', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800)),
              TextSpan(
                text: 'Khotwa',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.faint),
              ),
            ]),
          ),
          const SizedBox(height: 4),
          Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 22),
        ],
      );
}

/// Champ mot de passe avec bouton afficher / masquer.
class PasswordField extends StatefulWidget {
  const PasswordField({
    super.key,
    required this.controller,
    required this.label,
    this.errorText,
    this.onSubmitted,
    this.autofillHints,
  });

  final TextEditingController controller;
  final String label;
  final String? errorText;
  final ValueChanged<String>? onSubmitted;
  final Iterable<String>? autofillHints;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _hidden = true;

  @override
  Widget build(BuildContext context) => TextField(
        controller: widget.controller,
        obscureText: _hidden,
        onSubmitted: widget.onSubmitted,
        autofillHints: widget.autofillHints,
        textDirection: TextDirection.ltr,
        decoration: InputDecoration(
          labelText: widget.label,
          errorText: widget.errorText,
          prefixIcon: const Icon(Icons.lock_outline),
          suffixIcon: IconButton(
            tooltip: _hidden ? 'ورّي كلمة العبور' : 'خبّي كلمة العبور',
            icon: Icon(_hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined),
            onPressed: () => setState(() => _hidden = !_hidden),
          ),
        ),
      );
}

/// Message d'erreur général sous un formulaire.
class FormError extends StatelessWidget {
  const FormError(this.message, {super.key});

  final String? message;

  @override
  Widget build(BuildContext context) {
    if (message == null) return const SizedBox.shrink();
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: AppColors.redSoft, borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: AppColors.red, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(message!,
                style: const TextStyle(color: AppColors.red, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}
