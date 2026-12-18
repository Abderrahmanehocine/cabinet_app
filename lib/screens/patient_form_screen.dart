import 'package:flutter/material.dart';

import '../brand.dart';
import '../l10n.dart';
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
  late final _address = TextEditingController(
    text: widget.patient?['address'] as String?,
  );
  late final _blood = TextEditingController(
    text: widget.patient?['blood_group'] as String?,
  );
  DateTime? _birth;
  String? _gender;
  bool _busy = false;

  Map<String, dynamic>? get _u => widget.patient == null
      ? null
      : Map<String, dynamic>.from(widget.patient!['user'] as Map);
  bool get _editing => widget.patient != null;

  @override
  void initState() {
    super.initState();
    final dob = widget.patient?['date_of_birth'] as String?;
    if (dob != null && dob.length >= 10) {
      _birth = DateTime.tryParse(dob.substring(0, 10));
    }
    final g = widget.patient?['gender'] as String?;
    _gender = (g == 'M' || g == 'F') ? g : null;
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    _address.dispose();
    _blood.dispose();
    super.dispose();
  }

  // Logic unchanged.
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

  Widget _field(
    TextEditingController c,
    String label,
    IconData icon, {
    String? Function(String?)? validator,
    TextInputType? keyboard,
    bool obscure = false,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: TextFormField(
      controller: c,
      validator: validator,
      keyboardType: keyboard,
      obscureText: obscure,
      decoration: brandInput(label, icon: icon),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: brandPaper,
      appBar: AppBar(
        backgroundColor: brandPaper,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        foregroundColor: brandText,
        title: Text(
          context.tr(_editing ? 'Modifier le patient' : 'Nouveau patient'),
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Form(
              key: _form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  brandSection(context.tr('Identité')),
                  _field(
                    _name,
                    context.tr('Nom complet'),
                    Icons.person_outline_rounded,
                    validator: requiredRule,
                  ),
                  _field(
                    _email,
                    context.tr('Adresse e-mail'),
                    Icons.mail_outline_rounded,
                    validator: emailRule,
                    keyboard: TextInputType.emailAddress,
                  ),
                  _field(
                    _phone,
                    context.tr('Téléphone'),
                    Icons.phone_outlined,
                    keyboard: TextInputType.phone,
                  ),
                  if (!_editing)
                    _field(
                      _password,
                      context.tr('Mot de passe initial'),
                      Icons.lock_outline_rounded,
                      validator: passwordRule,
                      obscure: true,
                    ),
                  brandSection(context.tr('Informations médicales')),
                  pickerTile(
                    icon: Icons.cake_outlined,
                    label: context.tr('Date de naissance'),
                    value: _birth == null ? null : fmtDate(ymd(_birth!)),
                    onTap: () async {
                      final d = await pickDate(
                        context,
                        initial: _birth ?? DateTime(1990),
                        first: DateTime(1900),
                        last: DateTime.now(),
                      );
                      if (d != null) setState(() => _birth = d);
                    },
                  ),
                  const SizedBox(height: 14),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: DropdownButtonFormField<String>(
                      initialValue: _gender,
                      dropdownColor: brandSurface,
                      borderRadius: BorderRadius.circular(16),
                      decoration: brandInput(
                        context.tr('Sexe'),
                        icon: Icons.wc_rounded,
                      ),
                      items: [
                        DropdownMenuItem(
                          value: 'M',
                          child: Text(context.tr('Masculin')),
                        ),
                        DropdownMenuItem(
                          value: 'F',
                          child: Text(context.tr('Féminin')),
                        ),
                      ],
                      onChanged: (v) => setState(() => _gender = v),
                    ),
                  ),
                  _field(_address, context.tr('Adresse'), Icons.home_outlined),
                  _field(
                    _blood,
                    context.tr('Groupe sanguin (ex. O+)'),
                    Icons.bloodtype_outlined,
                  ),
                  const SizedBox(height: 14),
                  FilledButton(
                    style: brandButton,
                    onPressed: _busy ? null : _submit,
                    child: _busy
                        ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          )
                        : Text(context.tr('Enregistrer')),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
