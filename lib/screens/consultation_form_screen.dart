import 'package:flutter/material.dart';

import '../state.dart';
import '../ui.dart';
import 'consultation_detail_screen.dart';

/// Enregistrement d'une consultation à partir d'un rendez-vous confirmé.
class ConsultationFormScreen extends StatefulWidget {
  const ConsultationFormScreen({super.key, required this.appointment});
  final Map<String, dynamic> appointment;

  @override
  State<ConsultationFormScreen> createState() => _ConsultationFormScreenState();
}

class _ConsultationFormScreenState extends State<ConsultationFormScreen> {
  final _form = GlobalKey<FormState>();
  final _diagnosis = TextEditingController();
  final _notes = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _diagnosis.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    dynamic created;
    final ok = await guard(context, () async {
      created = await api.post('/consultations', body: {
        'appointment_id': widget.appointment['id'],
        'diagnosis': _diagnosis.text.trim(),
        if (_notes.text.trim().isNotEmpty) 'notes': _notes.text.trim(),
      });
    });
    if (!mounted) return;
    if (!ok) {
      setState(() => _busy = false);
      return;
    }
    // Ouvre directement la consultation pour pouvoir ajouter une prescription.
    final id = (created as Map)['id'] as int;
    final nav = Navigator.of(context);
    nav.pushReplacement<bool, bool>(
        MaterialPageRoute(builder: (_) => ConsultationDetailScreen(consultationId: id)), result: true);
  }

  @override
  Widget build(BuildContext context) {
    final patient = widget.appointment['patient']?['user']?['full_name'];
    return Scaffold(
      appBar: AppBar(title: const Text('Nouvelle consultation')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Form(
              key: _form,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Patient : $patient', style: Theme.of(context).textTheme.titleMedium),
                Text('Rendez-vous du ${fmtDate(widget.appointment['appointment_date'] as String?)} à ${hhmm(widget.appointment['start_time'] as String?)}'),
                const SizedBox(height: 16),
                textField(_notes, 'Symptômes et observations', maxLines: 5),
                textField(_diagnosis, 'Diagnostic', validator: requiredRule, maxLines: 3),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(onPressed: _busy ? null : _submit, child: const Text('Enregistrer la consultation')),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
