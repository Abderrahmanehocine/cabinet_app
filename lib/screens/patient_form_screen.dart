import 'package:flutter/material.dart';

import '../state.dart';
import '../ui.dart';

/// Création (patient == null) ou modification d'une fiche patient par l'administrateur.
class PatientFormScreen extends StatefulWidget {
  const PatientFormScreen({super.key, this.patient});
  final Map<String, dynamic>? patient;

  @override
  State<PatientFormScreen> createState() => _PatientFormScreenState();
}

class _PatientFormScreenState extends State<PatientFormScreen> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: _u?['full_name'] as String?);
  late final _email = TextEditingController(text: _u?['email'] as String?);
  late final _phone = TextEditingController(text: _u?['phone'] as String?);
  late final _password = TextEditingController();
  late final _address = TextEditingController(text: widget.patient?['address'] as String?);
  late final _blood = TextEditingController(text: widget.patient?['blood_group'] as String?);
  DateTime? _birth;
  String? _gender;
  bool _busy = false;

  Map<String, dynamic>? get _u =>
      widget.patient == null ? null : Map<String, dynamic>.from(widget.patient!['user'] as Map);
  bool get _editing => widget.patient != null;

  @override
  void initState() {
    super.initState();
    final dob = widget.patient?['date_of_birth'] as String?;
    if (dob != null && dob.length >= 10) _birth = DateTime.tryParse(dob.substring(0, 10));
    final g = widget.patient?['gender'] as String?;
    _gender = (g == 'M' || g == 'F') ? g : null;
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    final body = <String, dynamic>{
      'full_name': _name.text.trim(),
      'email': _email.text.trim(),
      'phone': _phone.text.trim().isEmpty ? null : _phone.text.trim(),
      'date_of_birth': _birth == null ? null : ymd(_birth!),
      'gender': _gender,
      'address': _address.text.trim().isEmpty ? null : _address.text.trim(),
      'blood_group': _blood.text.trim().isEmpty ? null : _blood.text.trim(),
      if (!_editing) 'password': _password.text,
    };
    final ok = await guard(context, () async {
      if (_editing) {
        await api.put('/patients/${widget.patient!['id']}', body: body);
      } else {
        await api.post('/patients', body: body);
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
      appBar: AppBar(title: Text(_editing ? 'Modifier le patient' : 'Nouveau patient')),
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
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final d = await pickDate(context,
                            initial: _birth ?? DateTime(1990), first: DateTime(1900), last: DateTime.now());
                        if (d != null) setState(() => _birth = d);
                      },
                      icon: const Icon(Icons.cake_outlined),
                      label: Text(_birth == null ? 'Date de naissance' : fmtDate(ymd(_birth!))),
                    ),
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
                textField(_address, 'Adresse'),
                textField(_blood, 'Groupe sanguin (ex. O+)'),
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
