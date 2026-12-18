import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../brand.dart';
import '../l10n.dart';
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
  bool _hide = true; // UI only: show/hide both password fields

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    _confirm.dispose();
    _blood.dispose();
    super.dispose();
  }

  // Logic unchanged.
  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    final ok = await guard(
      context,
      () => auth.register({
        'full_name': _name.text.trim(),
        'email': _email.text.trim(),
        if (_phone.text.trim().isNotEmpty) 'phone': _phone.text.trim(),
        'password': _password.text,
        'password_confirmation': _confirm.text,
        if (_birth != null) 'date_of_birth': ymd(_birth!),
        if (_gender != null) 'gender': _gender,
        if (_blood.text.trim().isNotEmpty) 'blood_group': _blood.text.trim(),
      }),
    );
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).popUntil((r) => r.isFirst);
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
    Widget? suffix,
    TextInputAction action = TextInputAction.next,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: TextFormField(
      controller: c,
      validator: validator,
      keyboardType: keyboard,
      obscureText: obscure,
      textInputAction: action,
      decoration: brandInput(label, icon: icon, suffix: suffix),
    ),
  );

  Widget _eye() => IconButton(
    tooltip: context.tr(_hide ? 'Afficher' : 'Masquer'),
    icon: Icon(
      _hide ? Icons.visibility_outlined : Icons.visibility_off_outlined,
      color: Colors.grey.shade600,
    ),
    onPressed: () => setState(() => _hide = !_hide),
  );

  Widget _header() {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 28, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            IconButton(
              tooltip: context.tr('Retour'),
              style: IconButton.styleFrom(
                backgroundColor: Colors.white.withValues(alpha: 0.14),
              ),
              icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
              onPressed: () => Navigator.of(context).maybePop(),
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.only(left: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.tr('Créez votre\ncompte patient.'),
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      height: 1.1,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -1,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    context.tr(
                      'Quelques informations suffisent pour prendre rendez-vous.',
                    ),
                    style: TextStyle(
                      fontSize: 15,
                      color: Colors.white.withValues(alpha: 0.75),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sheet() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: brandPaper,
        borderRadius: BorderRadius.vertical(top: Radius.circular(36)),
      ),
      child: SafeArea(
        top: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 28),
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
                      context.tr('Téléphone (facultatif)'),
                      Icons.phone_outlined,
                      keyboard: TextInputType.phone,
                    ),
                    brandSection(context.tr('Sécurité')),
                    _field(
                      _password,
                      context.tr('Mot de passe'),
                      Icons.lock_outline_rounded,
                      validator: passwordRule,
                      obscure: _hide,
                      suffix: _eye(),
                    ),
                    _field(
                      _confirm,
                      context.tr('Confirmer le mot de passe'),
                      Icons.check_circle_outline_rounded,
                      validator: (v) => v != _password.text
                          ? context.tr('Les mots de passe diffèrent')
                          : null,
                      obscure: _hide,
                    ),
                    brandSection(context.tr('Informations médicales')),
                    pickerTile(
                      icon: Icons.cake_outlined,
                      label: context.tr('Date de naissance'),
                      value: _birth == null ? null : fmtDate(ymd(_birth!)),
                      onTap: () async {
                        final d = await pickDate(
                          context,
                          initial: DateTime(1990),
                          first: DateTime(1900),
                          last: DateTime.now(),
                        );
                        if (d != null) setState(() => _birth = d);
                      },
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<String>(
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
                    const SizedBox(height: 14),
                    _field(
                      _blood,
                      context.tr('Groupe sanguin (facultatif, ex. O+)'),
                      Icons.bloodtype_outlined,
                      action: TextInputAction.done,
                    ),
                    const SizedBox(height: 10),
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
                          : Text(context.tr('Créer mon compte')),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          context.tr('Déjà un compte ?'),
                          style: TextStyle(color: Colors.grey.shade700),
                        ),
                        TextButton(
                          onPressed: () => Navigator.of(context).maybePop(),
                          child: Text(context.tr('Se connecter')),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: kInk,
        body: LayoutBuilder(
          builder: (context, viewport) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: viewport.maxHeight),
              child: IntrinsicHeight(
                child: Column(
                  children: [
                    _header(),
                    Expanded(child: _sheet()),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
