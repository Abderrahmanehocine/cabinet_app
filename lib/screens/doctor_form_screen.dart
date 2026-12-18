import 'package:flutter/material.dart';

import '../brand.dart';
import '../l10n.dart';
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
  late final _specialty = TextEditingController(
    text: widget.doctor?['specialty'] as String?,
  );
  late final _identifier = TextEditingController(
    text: widget.doctor?['professional_identifier'] as String?,
  );
  late final _hours = TextEditingController(
    text: widget.doctor?['working_hours'] as String?,
  );
  bool _busy = false;
  bool _showPassword = false;

  Map<String, dynamic>? get _u => widget.doctor == null
      ? null
      : Map<String, dynamic>.from(widget.doctor!['user'] as Map);
  bool get _editing => widget.doctor != null;

  @override
  void dispose() {
    for (final c in [
      _name,
      _email,
      _phone,
      _password,
      _specialty,
      _identifier,
      _hours,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _nullable(TextEditingController c) =>
      c.text.trim().isEmpty ? null : c.text.trim();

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

  Widget _field(
    TextEditingController c,
    String label,
    IconData icon, {
    String? Function(String?)? validator,
    TextInputType? keyboard,
    int maxLines = 1,
    bool obscure = false,
    Widget? suffix,
    TextInputAction action = TextInputAction.next,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: c,
        validator: validator,
        keyboardType: keyboard,
        obscureText: obscure,
        maxLines: obscure ? 1 : maxLines,
        textInputAction: action,
        style: TextStyle(color: brandText, fontWeight: FontWeight.w500),
        decoration: brandInput(label, icon: icon, suffix: suffix),
      ),
    );
  }

  Widget _section(String title, IconData icon, List<Widget> children) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 2),
      decoration: BoxDecoration(
        color: brandSurface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: brandLine),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: kMint.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(icon, size: 19, color: kTeal),
                ),
                const SizedBox(width: 10),
                Text(
                  title,
                  style: TextStyle(
                    color: brandText,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          ...children,
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: brandPaper,
      appBar: AppBar(
        backgroundColor: brandPaper,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        foregroundColor: brandText,
        centerTitle: false,
        title: Text(
          context.tr(_editing ? 'Modifier le médecin' : 'Nouveau médecin'),
          style: TextStyle(fontWeight: FontWeight.w800, color: brandText),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Form(
                key: _form,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _header(),
                    const SizedBox(height: 20),
                    _section(context.tr('Identité'), Icons.person_rounded, [
                      _field(
                        _name,
                        context.tr('Nom complet'),
                        Icons.badge_outlined,
                        validator: requiredRule,
                      ),
                      _field(
                        _email,
                        context.tr('Adresse e-mail'),
                        Icons.alternate_email_rounded,
                        validator: emailRule,
                        keyboard: TextInputType.emailAddress,
                      ),
                      _field(
                        _phone,
                        context.tr('Téléphone'),
                        Icons.phone_outlined,
                        keyboard: TextInputType.phone,
                      ),
                    ]),
                    if (!_editing)
                      _section(context.tr('Accès'), Icons.lock_rounded, [
                        _field(
                          _password,
                          context.tr('Mot de passe initial'),
                          Icons.key_rounded,
                          validator: passwordRule,
                          obscure: !_showPassword,
                          suffix: IconButton(
                            onPressed: () =>
                                setState(() => _showPassword = !_showPassword),
                            icon: Icon(
                              _showPassword
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                              color: brandText.withValues(alpha: 0.55),
                            ),
                          ),
                        ),
                      ]),
                    _section(
                      context.tr('Profil professionnel'),
                      Icons.medical_services_rounded,
                      [
                        _field(
                          _specialty,
                          context.tr('Spécialité'),
                          Icons.local_hospital_outlined,
                          validator: requiredRule,
                        ),
                        _field(
                          _identifier,
                          context.tr('Identifiant professionnel'),
                          Icons.verified_outlined,
                        ),
                        _field(
                          _hours,
                          context.tr('Horaires de travail'),
                          Icons.schedule_rounded,
                          maxLines: 2,
                          action: TextInputAction.done,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    FilledButton(
                      style: brandButton,
                      onPressed: _busy ? null : _submit,
                      child: _busy
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.4,
                                color: Colors.white,
                              ),
                            )
                          : Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.check_rounded, size: 20),
                                const SizedBox(width: 8),
                                Text(
                                  _editing
                                      ? context.tr(
                                          'Enregistrer les modifications',
                                        )
                                      : context.tr('Créer le médecin'),
                                ),
                              ],
                            ),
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

  Widget _header() {
    final name = _name.text.trim();
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [kInk, kTeal],
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: kMint,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(
              Icons.medical_services_rounded,
              size: 28,
              color: brandText,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _editing && name.isNotEmpty
                      ? name
                      : context.tr('Nouveau profil'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _editing
                      ? context.tr('Mettez à jour les informations du médecin.')
                      : context.tr(
                          'Renseignez les informations du nouveau médecin.',
                        ),
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.8),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
