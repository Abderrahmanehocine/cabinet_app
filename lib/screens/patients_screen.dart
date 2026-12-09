import 'package:flutter/material.dart';

import '../state.dart';
import '../ui.dart';
import 'patient_detail_screen.dart';
import 'patient_form_screen.dart';

class PatientsScreen extends StatefulWidget {
  const PatientsScreen({super.key});

  @override
  State<PatientsScreen> createState() => _PatientsScreenState();
}

class _PatientsScreenState extends State<PatientsScreen> {
  final _search = TextEditingController();
  String _q = '';
  int _version = 0;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _reload() => setState(() => _version++);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: auth.isAdmin
          ? FloatingActionButton.extended(
              onPressed: () async {
                final done = await Navigator.of(context)
                    .push<bool>(MaterialPageRoute(builder: (_) => const PatientFormScreen()));
                if (done == true) _reload();
              },
              icon: const Icon(Icons.person_add),
              label: const Text('Patient'),
            )
          : null,
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: TextField(
            controller: _search,
            textInputAction: TextInputAction.search,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              hintText: 'Rechercher (nom, e-mail, téléphone)',
              border: OutlineInputBorder(),
              isDense: true,
            ),
            onSubmitted: (v) => setState(() {
              _q = v.trim();
              _version++;
            }),
          ),
        ),
        Expanded(
          child: ReloadableList(
            key: ValueKey('$_q-$_version'),
            loader: () => api.getList('/patients', query: {if (_q.isNotEmpty) 'q': _q}),
            emptyText: 'Aucun patient.',
            itemBuilder: (context, p) {
              final u = Map<String, dynamic>.from(p['user'] as Map);
              final active = u['is_active'] != false;
              return ListTile(
                leading: CircleAvatar(child: Text('${u['full_name']}'.isEmpty ? '?' : '${u['full_name']}'[0])),
                title: Text('${u['full_name']}'),
                subtitle: Text('${u['email']}${active ? '' : '  (désactivé)'}'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () async {
                  final changed = await Navigator.of(context)
                      .push<bool>(MaterialPageRoute(builder: (_) => PatientDetailScreen(patientId: p['id'] as int)));
                  if (changed == true) _reload();
                },
              );
            },
          ),
        ),
      ]),
    );
  }
}
