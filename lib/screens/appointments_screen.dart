import 'package:flutter/material.dart';

import '../state.dart';
import '../ui.dart';
import 'appointment_form_screen.dart';
import 'consultation_form_screen.dart';

class AppointmentsScreen extends StatefulWidget {
  const AppointmentsScreen({super.key});

  @override
  State<AppointmentsScreen> createState() => _AppointmentsScreenState();
}

class _AppointmentsScreenState extends State<AppointmentsScreen> {
  String _status = '';
  int _version = 0;

  void _reload() => setState(() => _version++);

  String _title(Map<String, dynamic> a) {
    final patient = (a['patient']?['user']?['full_name'] ?? '') as String;
    final doctor = (a['doctor']?['user']?['full_name'] ?? '') as String;
    if (auth.isPatient) return doctor;
    if (auth.isAdmin) return '$patient  →  $doctor';
    return patient;
  }

  Future<void> _actions(Map<String, dynamic> a) async {
    final status = a['status'] as String;
    final id = a['id'];
    final canConfirm = auth.isAdmin && status == 'pending';
    final canConsult = auth.isDoctor && status == 'confirmed';
    final canCancel = (auth.isAdmin || auth.isPatient) && (status == 'pending' || status == 'confirmed');
    final choice = await showModalBottomSheet<String>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(
            title: Text(_title(a), style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text('${fmtDate(a['appointment_date'])}  ${hhmm(a['start_time'])} - ${hhmm(a['end_time'])}'
                '${(a['reason'] ?? '').toString().isEmpty ? '' : '\n${a['reason']}'}'),
          ),
          if (!canConfirm && !canConsult && !canCancel) const ListTile(title: Text('Aucune action disponible.')),
          if (canConfirm)
            ListTile(leading: const Icon(Icons.check), title: const Text('Confirmer'), onTap: () => Navigator.pop(ctx, 'confirm')),
          if (canConsult)
            ListTile(
                leading: const Icon(Icons.assignment_add),
                title: const Text('Enregistrer la consultation'),
                onTap: () => Navigator.pop(ctx, 'consult')),
          if (canCancel)
            ListTile(leading: const Icon(Icons.cancel_outlined), title: const Text('Annuler le rendez-vous'), onTap: () => Navigator.pop(ctx, 'cancel')),
        ]),
      ),
    );
    if (choice == null || !mounted) return;

    if (choice == 'consult') {
      final done = await Navigator.of(context).push<bool>(
        MaterialPageRoute(builder: (_) => ConsultationFormScreen(appointment: a)),
      );
      if (done == true) _reload();
      return;
    }
    if (choice == 'cancel') {
      final sure = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Annuler ce rendez-vous ?'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Non')),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Oui, annuler')),
          ],
        ),
      );
      if (sure != true || !mounted) return;
    }
    final ok = await guard(context, () => api.post('/appointments/$id/$choice'));
    if (ok) _reload();
  }

  @override
  Widget build(BuildContext context) {
    const filters = {'': 'Tous', 'pending': 'En attente', 'confirmed': 'Confirmés', 'completed': 'Terminés', 'cancelled': 'Annulés'};
    return Scaffold(
      floatingActionButton: (auth.isAdmin || auth.isPatient)
          ? FloatingActionButton.extended(
              onPressed: () async {
                final created = await Navigator.of(context)
                    .push<bool>(MaterialPageRoute(builder: (_) => const AppointmentFormScreen()));
                if (created == true) _reload();
              },
              icon: const Icon(Icons.add),
              label: const Text('Rendez-vous'),
            )
          : null,
      body: Column(children: [
        SizedBox(
          height: 52,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            children: [
              for (final e in filters.entries)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(e.value),
                    selected: _status == e.key,
                    onSelected: (_) => setState(() {
                      _status = e.key;
                      _version++;
                    }),
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: ReloadableList(
            key: ValueKey('$_status-$_version'),
            loader: () => api.getList('/appointments', query: {if (_status.isNotEmpty) 'status': _status}),
            emptyText: 'Aucun rendez-vous.',
            itemBuilder: (context, a) => ListTile(
              title: Text(_title(a)),
              subtitle: Text('${fmtDate(a['appointment_date'])}  ${hhmm(a['start_time'])} - ${hhmm(a['end_time'])}'),
              trailing: StatusChip(a['status'] as String),
              onTap: () => _actions(a),
            ),
          ),
        ),
      ]),
    );
  }
}
