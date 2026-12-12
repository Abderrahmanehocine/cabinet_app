import 'package:flutter/material.dart';

import '../brand.dart';
import '../state.dart';
import '../ui.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _form = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _new = TextEditingController();
  final _confirm = TextEditingController();
  bool _busy = false;
  bool _hide = true; // UI only: show/hide the three password fields

  static const _roles = {
    'admin': 'Administrateur / Secrétaire',
    'doctor': 'Médecin',
    'patient': 'Patient',
  };

  @override
  void dispose() {
    _current.dispose();
    _new.dispose();
    _confirm.dispose();
    super.dispose();
  }

  // Logic unchanged.
  Future<void> _changePassword() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    final ok = await guard(
      context,
      () => api.put(
        '/me/password',
        body: {
          'current_password': _current.text,
          'password': _new.text,
          'password_confirmation': _confirm.text,
        },
      ),
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) {
      _current.clear();
      _new.clear();
      _confirm.clear();
      snack(context, 'Mot de passe modifié.');
    }
  }

  String _initials(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    final first = parts.first[0];
    final second = parts.length > 1 ? parts.last[0] : '';
    return (first + second).toUpperCase();
  }

  Widget _eye() => IconButton(
    tooltip: _hide ? 'Afficher' : 'Masquer',
    icon: Icon(
      _hide ? Icons.visibility_outlined : Icons.visibility_off_outlined,
      color: Colors.grey.shade600,
    ),
    onPressed: () => setState(() => _hide = !_hide),
  );

  @override
  Widget build(BuildContext context) {
    final u = auth.user!;
    return Scaffold(
      backgroundColor: kPaper,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
            children: [
              // ---- Identity card ----
              Container(
                padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
                decoration: BoxDecoration(
                  color: kInk,
                  borderRadius: BorderRadius.circular(28),
                ),
                child: Column(
                  children: [
                    Container(
                      width: 76,
                      height: 76,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        color: kMint,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        _initials(auth.name),
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: kInk,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      auth.name,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${u['email']}',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white.withValues(alpha: 0.75),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: kMint.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        _roles[auth.role] ?? auth.role,
                        style: const TextStyle(
                          color: kMint,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // ---- Password card ----
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: kLine),
                ),
                child: Form(
                  key: _form,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.lock_outline_rounded,
                            size: 20,
                            color: kTeal,
                          ),
                          SizedBox(width: 10),
                          Text(
                            'Modifier le mot de passe',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              color: kInk,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      TextFormField(
                        controller: _current,
                        obscureText: _hide,
                        validator: requiredRule,
                        textInputAction: TextInputAction.next,
                        decoration: brandInput(
                          'Mot de passe actuel',
                          icon: Icons.key_rounded,
                          suffix: _eye(),
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _new,
                        obscureText: _hide,
                        validator: passwordRule,
                        textInputAction: TextInputAction.next,
                        decoration: brandInput(
                          'Nouveau mot de passe',
                          icon: Icons.lock_outline_rounded,
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _confirm,
                        obscureText: _hide,
                        validator: (v) => v != _new.text
                            ? 'Les mots de passe diffèrent'
                            : null,
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) {
                          if (!_busy) _changePassword();
                        },
                        decoration: brandInput(
                          'Confirmer',
                          icon: Icons.check_circle_outline_rounded,
                        ),
                      ),
                      const SizedBox(height: 22),
                      FilledButton(
                        style: brandButton,
                        onPressed: _busy ? null : _changePassword,
                        child: _busy
                            ? const SizedBox(
                                height: 22,
                                width: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: Colors.white,
                                ),
                              )
                            : const Text('Enregistrer'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // ---- Logout ----
              SizedBox(
                height: 54,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red.shade600,
                    backgroundColor: Colors.white,
                    side: BorderSide(color: Colors.red.shade200),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onPressed: () => auth.logout(),
                  icon: const Icon(Icons.logout_rounded, size: 20),
                  label: const Text('Se déconnecter'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
