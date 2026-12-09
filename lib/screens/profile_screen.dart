import 'package:flutter/material.dart';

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

  static const _roles = {'admin': 'Administrateur / Secrétaire', 'doctor': 'Médecin', 'patient': 'Patient'};

  Future<void> _changePassword() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    final ok = await guard(context, () => api.put('/me/password', body: {
          'current_password': _current.text,
          'password': _new.text,
          'password_confirmation': _confirm.text,
        }));
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) {
      _current.clear();
      _new.clear();
      _confirm.clear();
      snack(context, 'Mot de passe modifié.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final u = auth.user!;
    return ListView(padding: const EdgeInsets.all(16), children: [
      Card(
        child: ListTile(
          leading: const CircleAvatar(child: Icon(Icons.person)),
          title: Text(auth.name),
          subtitle: Text('${u['email']}\n${_roles[auth.role] ?? auth.role}'),
          isThreeLine: true,
        ),
      ),
      const SizedBox(height: 16),
      Text('Modifier le mot de passe', style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: 12),
      Form(
        key: _form,
        child: Column(children: [
          textField(_current, 'Mot de passe actuel', validator: requiredRule, obscure: true),
          textField(_new, 'Nouveau mot de passe', validator: passwordRule, obscure: true),
          textField(_confirm, 'Confirmer',
              validator: (v) => v != _new.text ? 'Les mots de passe diffèrent' : null, obscure: true),
          SizedBox(
            width: double.infinity,
            child: FilledButton(onPressed: _busy ? null : _changePassword, child: const Text('Enregistrer')),
          ),
        ]),
      ),
      const SizedBox(height: 24),
      OutlinedButton.icon(
        onPressed: () => auth.logout(),
        icon: const Icon(Icons.logout),
        label: const Text('Se déconnecter'),
      ),
    ]);
  }
}
