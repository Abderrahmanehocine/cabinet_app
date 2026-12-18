import 'package:flutter/material.dart';

import '../brand.dart';
import '../l10n.dart';
import '../state.dart';
import '../ui.dart';
import 'consultation_detail_screen.dart';

/// Médecin : ses consultations. Patient : son historique médical.
class ConsultationsScreen extends StatelessWidget {
  const ConsultationsScreen({super.key});

  Widget _card(BuildContext context, Map<String, dynamic> c) {
    final appt = Map<String, dynamic>.from(c['appointment'] as Map);
    final person = Map<String, dynamic>.from((auth.isPatient ? appt['doctor'] : appt['patient']) as Map);
    final who = (person['user'] as Map)['full_name'];
    final count = (c['prescriptions'] as List?)?.length ?? 0;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Material(
        color: Colors.white,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: const BorderSide(color: kLine)),
        child: InkWell(
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => ConsultationDetailScreen(consultationId: c['id'] as int)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(color: kMint.withValues(alpha: 0.35), borderRadius: BorderRadius.circular(16)),
                child: const Icon(Icons.assignment_rounded, color: kInk, size: 26),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('$who',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: kInk)),
                  const SizedBox(height: 3),
                  Text('${c['diagnosis']}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 14, color: Colors.grey.shade700)),
                  const SizedBox(height: 6),
                  Row(children: [
                    Icon(Icons.calendar_today_rounded, size: 13, color: Colors.grey.shade600),
                    const SizedBox(width: 5),
                    Text(fmtDate(c['consultation_date'] as String?),
                        style: TextStyle(fontSize: 12.5, color: Colors.grey.shade600, fontWeight: FontWeight.w500)),
                  ]),
                ]),
              ),
              const SizedBox(width: 8),
              if (count > 0)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(color: kTeal.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(20)),
                  child: Text(context.tr('{count} prescr.', {'count': '$count'}),
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: kTeal)),
                )
              else
                Icon(Icons.chevron_right_rounded, color: Colors.grey.shade400),
            ]),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ReloadableList(
      loader: () => api.getList('/consultations'),
      emptyText: auth.isPatient
          ? context.tr('Aucune consultation dans votre historique.')
          : context.tr('Aucune consultation enregistrée.'),
      divided: false,
      padding: const EdgeInsets.only(top: 8, bottom: 130),
      itemBuilder: _card,
    );
  }
}