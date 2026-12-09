import 'package:flutter/material.dart';

import '../state.dart';
import '../ui.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  final _blood = TextEditingController();
  DateTime? _birth;
  String? _gender;
  bool _busy = false;

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    final ok = await guard(context, () => auth.register({
          'full_name': _name.text.trim(),
          'email': _email.text.trim(),
          if (_phone.text.trim().isNotEmpty) 'phone': _phone.text.trim(),
          'password': _password.text,
          'password_confirmation': _confirm.text,
          if (_birth != null) 'date_of_birth': ymd(_birth!),
          if (_gender != null) 'gender': _gender,
          if (_blood.text.trim().isNotEmpty) 'blood_group': _blood.text.trim(),
        }));
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).popUntil((r) => r.isFirst);
    } else {
      setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Créer un compte patient')),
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
                textField(_phone, 'Téléphone (facultatif)', keyboard: TextInputType.phone),
                textField(_password, 'Mot de passe', validator: passwordRule, obscure: true),
                textField(_confirm, 'Confirmer le mot de passe',
                    validator: (v) => v != _password.text ? 'Les mots de passe diffèrent' : null, obscure: true),
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      final d = await pickDate(context,
                          initial: DateTime(1990), first: DateTime(1900), last: DateTime.now());
                      if (d != null) setState(() => _birth = d);
                    },
                    icon: const Icon(Icons.cake_outlined),
                    label: Text(_birth == null ? 'Date de naissance' : fmtDate(ymd(_birth!))),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: DropdownButtonFormField<String>(
                    initialValue: _gender,
                    decoration: const InputDecoration(labelText: 'Sexe', border: OutlineInputBorder()),
                    items: const [
                      DropdownMenuItem(value: 'M', child: Text('Masculin')),
                      DropdownMenuItem(value: 'F', child: Text('Féminin')),
                    ],
                    onChanged: (v) => setState(() => _gender = v),
                  ),
                ),
                textField(_blood, 'Groupe sanguin (facultatif, ex. O+)'),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _busy ? null : _submit,
                    child: const Text('Créer mon compte'),
                  ),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
