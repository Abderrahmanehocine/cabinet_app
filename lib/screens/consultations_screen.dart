import 'package:flutter/material.dart';

import '../state.dart';
import '../ui.dart';
import 'consultation_detail_screen.dart';

/// Médecin : ses consultations. Patient : son historique médical.
class ConsultationsScreen extends StatelessWidget {
  const ConsultationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ReloadableList(
      loader: () => api.getList('/consultations'),
      emptyText: auth.isPatient ? 'Aucune consultation dans votre historique.' : 'Aucune consultation enregistrée.',
      itemBuilder: (context, c) {
        final appt = Map<String, dynamic>.from(c['appointment'] as Map);
        final person = Map<String, dynamic>.from((auth.isPatient ? appt['doctor'] : appt['patient']) as Map);
        final who = (person['user'] as Map)['full_name'];
        final count = (c['prescriptions'] as List?)?.length ?? 0;
        return ListTile(
          leading: const Icon(Icons.assignment),
          title: Text('$who'),
          subtitle: Text('${fmtDate(c['consultation_date'] as String?)} · ${c['diagnosis']}'),
          trailing: count > 0 ? Chip(label: Text('$count prescr.')) : const Icon(Icons.chevron_right),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => ConsultationDetailScreen(consultationId: c['id'] as int)),
          ),
        );
      },
    );
  }
}
