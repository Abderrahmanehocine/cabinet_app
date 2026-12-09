import 'package:flutter/material.dart';

import '../state.dart';
import '../ui.dart';

/// Création (doctor == null) ou modification d'un médecin par l'administrateur.
class DoctorFormScreen extends StatefulWidget {
  const DoctorFormScreen({super.key, this.doctor});
  final Map<String, dynamic>? doctor;

  @override
  State<DoctorFormScreen> createState() => _DoctorFormScreenState();
}

class _DoctorFormScreenState extends State<DoctorFormScreen> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: _u?['full_name'] as String?);
  late final _email = TextEditingController(text: _u?['email'] as String?);
  late final _phone = TextEditingController(text: _u?['phone'] as String?);
  final _password = TextEditingController();
  late final _specialty = TextEditingController(text: widget.doctor?['specialty'] as String?);
  late final _identifier = TextEditingController(text: widget.doctor?['professional_identifier'] as String?);
  late final _hours = TextEditingController(text: widget.doctor?['working_hours'] as String?);
  bool _busy = false;

  Map<String, dynamic>? get _u =>
      widget.doctor == null ? null : Map<String, dynamic>.from(widget.doctor!['user'] as Map);
  bool get _editing => widget.doctor != null;

  String? _nullable(TextEditingController c) => c.text.trim().isEmpty ? null : c.text.trim();

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    final body = <String, dynamic>{
      'full_name': _name.text.trim(),
      'email': _email.text.trim(),
      'phone': _nullable(_phone),
      'specialty': _specialty.text.trim(),
      'professional_identifier': _nullable(_identifier),
      'working_hours': _nullable(_hours),
      if (!_editing) 'password': _password.text,
    };
    final ok = await guard(context, () async {
      if (_editing) {
        await api.put('/doctors/${widget.doctor!['id']}', body: body);
      } else {
        await api.post('/doctors', body: body);
      }
    });
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop(true);
    } else {
      setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_editing ? 'Modifier le médecin' : 'Nouveau médecin')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Form(
              key: _form,
              child: Column(children: [
                textField(_name, 'Nom complet', validator: requiredRule),
                textField(_email, 'Adresse e-mail', validator: emailRule, keyboard: TextInputType.emailAddress),
                textField(_phone, 'Téléphone', keyboard: TextInputType.phone),
                if (!_editing) textField(_password, 'Mot de passe initial', validator: passwordRule, obscure: true),
                textField(_specialty, 'Spécialité', validator: requiredRule),
                textField(_identifier, 'Identifiant professionnel'),
                textField(_hours, 'Horaires de travail', maxLines: 2),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(onPressed: _busy ? null : _submit, child: const Text('Enregistrer')),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
