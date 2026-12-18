import 'package:flutter/material.dart';

import '../brand.dart';
import '../l10n.dart';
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
    final t = await showTimePicker(
      context: context,
      initialTime: _start ?? const TimeOfDay(hour: 9, minute: 0),
    );
    if (t == null) return;
    setState(() {
      _start = t;
      // Durée par défaut : 30 minutes.
      final minutes = t.hour * 60 + t.minute + 30;
      if (_end == null && minutes < 24 * 60) {
        _end = TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60);
      }
    });
  }

  Future<void> _submit() async {
    if (_doctorId == null || (auth.isAdmin && _patientId == null)) {
      snack(
        context,
        context.tr('Sélectionnez le médecin{patient}.', {
          'patient': auth.isAdmin ? context.tr(' et le patient') : '',
        }),
        error: true,
      );
      return;
    }
    if (_date == null || _start == null || _end == null) {
      snack(
        context,
        context.tr('Choisissez la date et les heures.'),
        error: true,
      );
      return;
    }
    if (_end!.hour * 60 + _end!.minute <= _start!.hour * 60 + _start!.minute) {
      snack(
        context,
        context.tr('L\'heure de fin doit être après l\'heure de début.'),
        error: true,
      );
      return;
    }
    setState(() => _saving = true);
    final ok = await guard(
      context,
      () => api.post(
        '/appointments',
        body: {
          'doctor_id': _doctorId,
          if (auth.isAdmin) 'patient_id': _patientId,
          'appointment_date': ymd(_date!),
          'start_time': fmtTod(_start!),
          'end_time': fmtTod(_end!),
          if (_reason.text.trim().isNotEmpty) 'reason': _reason.text.trim(),
        },
      ),
    );
    if (!mounted) return;
    if (ok) {
      snack(
        context,
        context.tr('Rendez-vous enregistré (en attente de confirmation).'),
      );
      Navigator.of(context).pop(true);
    } else {
      setState(() => _saving = false);
    }
  }

  // ---- UI helpers ----

  Widget _section(String text) => Padding(
    padding: const EdgeInsets.only(top: 24, bottom: 10),
    child: Text(
      text.toUpperCase(),
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w800,
        color: kTeal,
        letterSpacing: 1,
      ),
    ),
  );

  Widget _tile({
    required IconData icon,
    required String label,
    required String? value,
    required VoidCallback onTap,
  }) {
    final has = value != null;
    return Material(
      color: brandSurface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: has ? kTeal : brandLine, width: has ? 1.5 : 1),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          child: Row(
            children: [
              Icon(icon, size: 22, color: kTeal),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      value ?? trGlobal('Choisir'),
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: has ? brandText : Colors.grey.shade500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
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
        title: Text(
          context.tr('Nouveau rendez-vous'),
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _loadError != null
          ? Center(child: Text(_loadError!))
          : SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _section(context.tr('Participants')),
                      if (auth.isAdmin)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: DropdownButtonFormField<int>(
                            initialValue: _patientId,
                            isExpanded: true,
                            dropdownColor: brandSurface,
                            borderRadius: BorderRadius.circular(16),
                            decoration: brandInput(
                              context.tr('Patient'),
                              icon: Icons.person_outline_rounded,
                            ),
                            items: [
                              for (final p in _patients)
                                DropdownMenuItem(
                                  value: p['id'] as int,
                                  child: Text('${p['user']['full_name']}'),
                                ),
                            ],
                            onChanged: (v) => setState(() => _patientId = v),
                          ),
                        ),
                      DropdownButtonFormField<int>(
                        initialValue: _doctorId,
                        isExpanded: true,
                        dropdownColor: brandSurface,
                        borderRadius: BorderRadius.circular(16),
                        decoration: brandInput(
                          context.tr('Médecin'),
                          icon: Icons.medical_services_outlined,
                        ),
                        items: [
                          for (final d in _doctors)
                            DropdownMenuItem(
                              value: d['id'] as int,
                              child: Text(
                                '${d['user']['full_name']} — ${d['specialty']}',
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                        ],
                        onChanged: (v) => setState(() => _doctorId = v),
                      ),
                      _section(context.tr('Date et heure')),
                      _tile(
                        icon: Icons.calendar_today_rounded,
                        label: context.tr('Date'),
                        value: _date == null ? null : fmtDate(ymd(_date!)),
                        onTap: () async {
                          final d = await pickDate(context, initial: _date);
                          if (d != null) setState(() => _date = d);
                        },
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _tile(
                              icon: Icons.schedule_rounded,
                              label: context.tr('Début'),
                              value: _start == null ? null : fmtTod(_start!),
                              onTap: _pickStart,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _tile(
                              icon: Icons.schedule_rounded,
                              label: context.tr('Fin'),
                              value: _end == null ? null : fmtTod(_end!),
                              onTap: () async {
                                final t = await showTimePicker(
                                  context: context,
                                  initialTime:
                                      _end ??
                                      const TimeOfDay(hour: 9, minute: 30),
                                );
                                if (t != null) setState(() => _end = t);
                              },
                            ),
                          ),
                        ],
                      ),
                      _section(context.tr('Motif')),
                      TextFormField(
                        controller: _reason,
                        maxLines: 3,
                        decoration: brandInput(
                          context.tr('Motif (facultatif)'),
                        ),
                      ),
                      const SizedBox(height: 28),
                      FilledButton(
                        style: brandButton,
                        onPressed: _saving ? null : _submit,
                        child: _saving
                            ? const SizedBox(
                                height: 22,
                                width: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: Colors.white,
                                ),
                              )
                            : Text(context.tr('Enregistrer')),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}
