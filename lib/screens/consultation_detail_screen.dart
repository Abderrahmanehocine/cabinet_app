import 'package:flutter/material.dart';

import '../state.dart';
import '../ui.dart';
import 'prescription_form_screen.dart';

class ConsultationDetailScreen extends StatefulWidget {
  const ConsultationDetailScreen({super.key, required this.consultationId});
  final int consultationId;

  @override
  State<ConsultationDetailScreen> createState() => _ConsultationDetailScreenState();
}

class _ConsultationDetailScreenState extends State<ConsultationDetailScreen> {
  late Future<dynamic> _future = api.get('/consultations/${widget.consultationId}');

  void _reload() => setState(() => _future = api.get('/consultations/${widget.consultationId}'));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Consultation')),
      floatingActionButton: auth.isDoctor
          ? FloatingActionButton.extended(
              onPressed: () async {
                final done = await Navigator.of(context).push<bool>(MaterialPageRoute(
                    builder: (_) => PrescriptionFormScreen(consultationId: widget.consultationId)));
                if (done == true) _reload();
              },
              icon: const Icon(Icons.medication),
              label: const Text('Prescription'),
            )
          : null,
      body: FutureBuilder<dynamic>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) return const Center(child: CircularProgressIndicator());
          if (snap.hasError) return Center(child: Text(errText(snap.error!)));
          final c = Map<String, dynamic>.from(snap.data as Map);
          final appt = Map<String, dynamic>.from(c['appointment'] as Map);
          final prescriptions = (c['prescriptions'] as List?) ?? [];
          return ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 96), children: [
            Text('Patient : ${appt['patient']?['user']?['full_name']}'),
            Text('Médecin : ${appt['doctor']?['user']?['full_name']}'),
            Text('Date : ${fmtDate(c['consultation_date'] as String?)}'),
            const SizedBox(height: 16),
            Text('Diagnostic', style: Theme.of(context).textTheme.titleMedium),
            Text('${c['diagnosis']}'),
            if ((c['notes'] ?? '').toString().isNotEmpty) ...[
              const SizedBox(height: 16),
              Text('Symptômes et observations', style: Theme.of(context).textTheme.titleMedium),
              Text('${c['notes']}'),
            ],
            const SizedBox(height: 24),
            Text('Prescriptions', style: Theme.of(context).textTheme.titleMedium),
            if (prescriptions.isEmpty) const Padding(padding: EdgeInsets.only(top: 8), child: Text('Aucune prescription.')),
            for (final raw in prescriptions)
              Card(
                margin: const EdgeInsets.only(top: 8),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Du ${fmtDate((raw as Map)['prescription_date'] as String?)}',
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    if ((raw['instructions'] ?? '').toString().isNotEmpty) Text('${raw['instructions']}'),
                    const Divider(),
                    for (final it in (raw['items'] as List? ?? []))
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Text([
                          '• ${it['medication_name']}',
                          if ((it['dosage'] ?? '').toString().isNotEmpty) it['dosage'],
                          if ((it['frequency'] ?? '').toString().isNotEmpty) it['frequency'],
                          if ((it['duration'] ?? '').toString().isNotEmpty) 'pendant ${it['duration']}',
                        ].join(' · ')),
                      ),
                  ]),
                ),
              ),
          ]);
        },
      ),
    );
  }
}
