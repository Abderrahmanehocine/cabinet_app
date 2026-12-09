import 'package:flutter/material.dart';

import '../state.dart';
import '../ui.dart';

class AppointmentFormScreen extends StatefulWidget {
  const AppointmentFormScreen({super.key, this.doctorId});

  /// Médecin présélectionné (depuis la liste des médecins).
  final int? doctorId;

  @override
  State<AppointmentFormScreen> createState() => _AppointmentFormScreenState();
}

class _AppointmentFormScreenState extends State<AppointmentFormScreen> {
  List<dynamic> _doctors = [];
  List<dynamic> _patients = [];
  bool _loading = true;
  String? _loadError;
  int? _doctorId;
  int? _patientId;
  DateTime? _date;
  TimeOfDay? _start;
  TimeOfDay? _end;
  final _reason = TextEditingController();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _doctorId = widget.doctorId;
    _load();
  }

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      _doctors = await api.getList('/doctors');
      if (auth.isAdmin) _patients = await api.getList('/patients');
    } catch (e) {
      _loadError = errText(e);
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _pickStart() async {
    final t = await showTimePicker(context: context, initialTime: _start ?? const TimeOfDay(hour: 9, minute: 0));
    if (t == null) return;
    setState(() {
      _start = t;
      // Durée par défaut : 30 minutes.
      final minutes = t.hour * 60 + t.minute + 30;
      if (_end == null && minutes < 24 * 60) _end = TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60);
    });
  }

  Future<void> _submit() async {
    if (_doctorId == null || (auth.isAdmin && _patientId == null)) {
      snack(context, 'Sélectionnez le médecin${auth.isAdmin ? ' et le patient' : ''}.', error: true);
      return;
    }
    if (_date == null || _start == null || _end == null) {
      snack(context, 'Choisissez la date et les heures.', error: true);
      return;
    }
    if (_end!.hour * 60 + _end!.minute <= _start!.hour * 60 + _start!.minute) {
      snack(context, 'L\'heure de fin doit être après l\'heure de début.', error: true);
      return;
    }
    setState(() => _saving = true);
    final ok = await guard(context, () => api.post('/appointments', body: {
          'doctor_id': _doctorId,
          if (auth.isAdmin) 'patient_id': _patientId,
          'appointment_date': ymd(_date!),
          'start_time': fmtTod(_start!),
          'end_time': fmtTod(_end!),
          if (_reason.text.trim().isNotEmpty) 'reason': _reason.text.trim(),
        }));
    if (!mounted) return;
    if (ok) {
      snack(context, 'Rendez-vous enregistré (en attente de confirmation).');
      Navigator.of(context).pop(true);
    } else {
      setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nouveau rendez-vous')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _loadError != null
              ? Center(child: Text(_loadError!))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 480),
                      child: Column(children: [
                        if (auth.isAdmin)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: DropdownButtonFormField<int>(
                              initialValue: _patientId,
                              isExpanded: true,
                              decoration: const InputDecoration(labelText: 'Patient', border: OutlineInputBorder()),
                              items: [
                                for (final p in _patients)
                                  DropdownMenuItem(value: p['id'] as int, child: Text('${p['user']['full_name']}')),
                              ],
                              onChanged: (v) => setState(() => _patientId = v),
                            ),
                          ),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: DropdownButtonFormField<int>(
                            initialValue: _doctorId,
                            isExpanded: true,
                            decoration: const InputDecoration(labelText: 'Médecin', border: OutlineInputBorder()),
                            items: [
                              for (final d in _doctors)
                                DropdownMenuItem(
                                    value: d['id'] as int, child: Text('${d['user']['full_name']} — ${d['specialty']}')),
                            ],
                            onChanged: (v) => setState(() => _doctorId = v),
                          ),
                        ),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: () async {
                              final d = await pickDate(context, initial: _date);
                              if (d != null) setState(() => _date = d);
                            },
                            icon: const Icon(Icons.calendar_today),
                            label: Text(_date == null ? 'Choisir la date' : fmtDate(ymd(_date!))),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _pickStart,
                              icon: const Icon(Icons.schedule),
                              label: Text(_start == null ? 'Début' : fmtTod(_start!)),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () async {
                                final t = await showTimePicker(
                                    context: context, initialTime: _end ?? const TimeOfDay(hour: 9, minute: 30));
                                if (t != null) setState(() => _end = t);
                              },
                              icon: const Icon(Icons.schedule),
                              label: Text(_end == null ? 'Fin' : fmtTod(_end!)),
                            ),
                          ),
                        ]),
                        const SizedBox(height: 12),
                        textField(_reason, 'Motif (facultatif)', maxLines: 3),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton(onPressed: _saving ? null : _submit, child: const Text('Enregistrer')),
                        ),
                      ]),
                    ),
                  ),
                ),
    );
  }
}
