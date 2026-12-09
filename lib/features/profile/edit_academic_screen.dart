import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/widgets/common.dart';
import '../../models/enums.dart';
import '../../services/auth_service.dart';
import '../../l10n/strings.dart';
import '../../state/app_state.dart';
import '../auth/academic_form.dart';

/// Modification du nom et du profil académique.
/// Le statut d'étude (BAC / PREPA / LICENCE) reste celui de l'inscription.
class EditAcademicScreen extends StatefulWidget {
  const EditAcademicScreen({super.key, required this.status});

  final StudyStatus status;

  @override
  State<EditAcademicScreen> createState() => _EditAcademicScreenState();
}

class _EditAcademicScreenState extends State<EditAcademicScreen> {
  final _formKey = GlobalKey<AcademicFormState>();
  late final TextEditingController _name =
      TextEditingController(text: context.read<AppState>().student!.fullName);
  String? _nameError;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final state = context.read<AppState>();
    final student = state.student!;
    final nameKey = AuthService.validateName(_name.text);
    setState(() => _nameError = nameKey == null ? null : context.tr(nameKey));
    if (_nameError != null) return;
    final profile = _formKey.currentState?.buildProfile();
    if (profile == null) return;
    await state.profiles.updateName(student, _name.text);
    await state.profiles.updateAcademicProfile(student, profile);
    if (!mounted) return;
    state.refresh();
    showToast(context, context.tr('edit.saved'));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final student = context.read<AppState>().student!;
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('profile.academic'))),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            KCard(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: _name,
                    decoration: InputDecoration(
                      labelText: context.tr('auth.fullName'),
                      errorText: _nameError,
                      prefixIcon: const Icon(Icons.person_outline),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(context.tr('edit.statusNote', {'status': context.tr(widget.status.labelKey)}),
                      style: Theme.of(context).textTheme.bodySmall),
                  AcademicForm(key: _formKey, status: widget.status, initial: student.profile),
                  const SizedBox(height: 16),
                  FilledButton(onPressed: _save, child: Text(context.tr('edit.save'))),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
