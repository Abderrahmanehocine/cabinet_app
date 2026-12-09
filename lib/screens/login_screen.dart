import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../state.dart';
import '../ui.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    await guard(context, () => auth.login(_email.text.trim(), _password.text));
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Form(
                key: _form,
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.local_hospital, size: 64, color: Theme.of(context).colorScheme.primary),
                  const SizedBox(height: 8),
                  Text('Cabinet Médical', style: Theme.of(context).textTheme.headlineMedium),
                  const SizedBox(height: 32),
                  textField(_email, 'Adresse e-mail', validator: emailRule, keyboard: TextInputType.emailAddress),
                  textField(_password, 'Mot de passe', validator: requiredRule, obscure: true),
                  const SizedBox(height: 4),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _busy ? null : _submit,
                      child: _busy
                          ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                          : const Text('Se connecter'),
                    ),
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const RegisterScreen())),
                    child: const Text('Créer un compte patient'),
                  ),
                  if (kDebugMode)
                    const Padding(
                      padding: EdgeInsets.only(top: 16),
                      child: Text('Démo : admin@cabinet.test, karim@cabinet.test, amine@cabinet.test\nMot de passe : password123',
                          textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: Colors.grey)),
                    ),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
