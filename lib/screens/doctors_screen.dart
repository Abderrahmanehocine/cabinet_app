import 'package:flutter/material.dart';

import '../state.dart';
import '../ui.dart';
import 'appointment_form_screen.dart';
import 'doctor_form_screen.dart';

class DoctorsScreen extends StatefulWidget {
  const DoctorsScreen({super.key});

  @override
  State<DoctorsScreen> createState() => _DoctorsScreenState();
}

class _DoctorsScreenState extends State<DoctorsScreen> {
  int _version = 0;

  void _reload() => setState(() => _version++);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: auth.isAdmin
          ? FloatingActionButton.extended(
              onPressed: () async {
                final done = await Navigator.of(context)
                    .push<bool>(MaterialPageRoute(builder: (_) => const DoctorFormScreen()));
                if (done == true) _reload();
              },
              icon: const Icon(Icons.add),
              label: const Text('Médecin'),
            )
          : null,
      body: ReloadableList(
        key: ValueKey(_version),
        loader: () => api.getList('/doctors'),
        emptyText: 'Aucun médecin.',
        itemBuilder: (context, d) {
          final u = Map<String, dynamic>.from(d['user'] as Map);
          return ListTile(
            leading: const CircleAvatar(child: Icon(Icons.medical_services)),
            title: Text('${u['full_name']}'),
            subtitle: Text('${d['specialty']}${(d['working_hours'] ?? '').toString().isEmpty ? '' : '\n${d['working_hours']}'}'),
            isThreeLine: (d['working_hours'] ?? '').toString().isNotEmpty,
            trailing: auth.isPatient
                ? const Icon(Icons.event_available)
                : (auth.isAdmin ? const Icon(Icons.edit_outlined) : null),
            onTap: () async {
              if (auth.isPatient) {
                final created = await Navigator.of(context).push<bool>(
                    MaterialPageRoute(builder: (_) => AppointmentFormScreen(doctorId: d['id'] as int)));
                if (created == true && context.mounted) snack(context, 'Retrouvez-le dans « Rendez-vous ».');
              } else if (auth.isAdmin) {
                final done = await Navigator.of(context)
                    .push<bool>(MaterialPageRoute(builder: (_) => DoctorFormScreen(doctor: d)));
                if (done == true) _reload();
              }
            },
          );
        },
      ),
    );
  }
}
