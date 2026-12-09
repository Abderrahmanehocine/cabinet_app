import 'package:flutter/material.dart';

import '../state.dart';
import '../ui.dart';
import 'patient_form_screen.dart';

class PatientDetailScreen extends StatefulWidget {
  const PatientDetailScreen({super.key, required this.patientId});
  final int patientId;

  @override
  State<PatientDetailScreen> createState() => _PatientDetailScreenState();
}

class _PatientDetailScreenState extends State<PatientDetailScreen> {
  late Future<Map<String, dynamic>> _future = _load();
  bool _changed = false;

  Future<Map<String, dynamic>> _load() async {
    final patient = Map<String, dynamic>.from(await api.get('/patients/${widget.patientId}') as Map);
    List<dynamic> history = [];
    if (auth.isDoctor) {
      history = await api.getList('/consultations', query: {'patient_id': '${widget.patientId}'});
    }
    return {'patient': patient, 'history': history};
  }

  Future<void> _deactivate() async {
    final sure = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Désactiver ce compte ?'),
        content: const Text('Le patient ne pourra plus se connecter. Ses données médicales sont conservées.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Annuler')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Désactiver')),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    final ok = await guard(context, () => api.delete('/patients/${widget.patientId}'));
    if (ok && mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope<bool>(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) Navigator.of(context).pop(_changed);
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Fiche patient')),
        body: FutureBuilder<Map<String, dynamic>>(
          future: _future,
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) return const Center(child: CircularProgressIndicator());
            if (snap.hasError) return Center(child: Text(errText(snap.error!)));
            final p = Map<String, dynamic>.from(snap.data!['patient'] as Map);
            final u = Map<String, dynamic>.from(p['user'] as Map);
            final history = snap.data!['history'] as List<dynamic>;
            Widget row(String label, Object? v) => ListTile(
                  dense: true,
                  title: Text(label, style: const TextStyle(color: Colors.grey)),
                  subtitle: Text((v == null || '$v'.isEmpty) ? '—' : '$v'),
                );
            return ListView(children: [
              row('Nom complet', u['full_name']),
              row('E-mail', u['email']),
              row('Téléphone', u['phone']),
              row('Date de naissance', fmtDate(p['date_of_birth'] as String?)),
              row('Sexe', p['gender']),
              row('Adresse', p['address']),
              row('Groupe sanguin', p['blood_group']),
              if (auth.isAdmin)
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Wrap(spacing: 12, children: [
                    FilledButton.icon(
                      icon: const Icon(Icons.edit),
                      label: const Text('Modifier'),
                      onPressed: () async {
                        final done = await Navigator.of(context)
                            .push<bool>(MaterialPageRoute(builder: (_) => PatientFormScreen(patient: p)));
                        if (done == true) {
                          _changed = true;
                          setState(() => _future = _load());
                        }
                      },
                    ),
                    OutlinedButton.icon(
                      icon: const Icon(Icons.block),
                      label: const Text('Désactiver'),
                      onPressed: _deactivate,
                    ),
                  ]),
                ),
              if (auth.isDoctor) ...[
                const Divider(),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text('Historique des consultations', style: Theme.of(context).textTheme.titleMedium),
                ),
                if (history.isEmpty) const ListTile(title: Text('Aucune consultation.')),
                for (final c in history)
                  ListTile(
                    leading: const Icon(Icons.assignment),
                    title: Text('${c['diagnosis']}'),
                    subtitle: Text(fmtDate(c['consultation_date'] as String?)),
                  ),
              ],
            ]);
          },
        ),
      ),
    );
  }
}
