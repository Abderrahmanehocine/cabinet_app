import 'package:flutter/material.dart';

import '../brand.dart';
import '../l10n.dart';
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

  BoxDecoration get _cardDeco => BoxDecoration(
        color: brandSurface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: brandLine),
      );

  Widget _block(IconData icon, String title, String body) => Container(
        width: double.infinity,
        margin: const EdgeInsets.only(top: 14),
        padding: const EdgeInsets.all(18),
        decoration: _cardDeco,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(icon, size: 20, color: kTeal),
            const SizedBox(width: 10),
            Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: brandText)),
          ]),
          const SizedBox(height: 10),
          Text(body, style: TextStyle(fontSize: 15, height: 1.45, color: Colors.grey.shade800)),
        ]),
      );

  Widget _prescription(BuildContext context, Map<String, dynamic> r) {
    final items = (r['items'] as List? ?? []);
    final instructions = (r['instructions'] ?? '').toString();
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(18),
      decoration: _cardDeco,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(color: kMint.withValues(alpha: 0.35), borderRadius: BorderRadius.circular(12)),
            child: Icon(Icons.medication_rounded, size: 21, color: brandText),
          ),
          const SizedBox(width: 12),
          Text(context.tr('Du {date}', {'date': fmtDate(r['prescription_date'] as String?)}),
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: brandText)),
        ]),
        if (instructions.isNotEmpty) ...[
          const SizedBox(height: 12),
          Text(instructions, style: TextStyle(fontSize: 14, height: 1.4, color: Colors.grey.shade700)),
        ],
        const SizedBox(height: 12),
        Divider(height: 1, color: brandLine),
        for (final raw in items)
          Builder(builder: (context) {
            final it = Map<String, dynamic>.from(raw as Map);
            final details = [
              if ((it['dosage'] ?? '').toString().isNotEmpty) '${it['dosage']}',
              if ((it['frequency'] ?? '').toString().isNotEmpty) '${it['frequency']}',
              if ((it['duration'] ?? '').toString().isNotEmpty)
                context.tr('pendant {duration}', {'duration': '${it['duration']}'}),
            ];
            return Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Padding(
                  padding: const EdgeInsets.only(top: 6, right: 12),
                  child: Container(width: 8, height: 8, decoration: const BoxDecoration(color: kTeal, shape: BoxShape.circle)),
                ),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('${it['medication_name']}',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: brandText)),
                    if (details.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(details.join(' · '), style: TextStyle(fontSize: 13.5, color: Colors.grey.shade600)),
                      ),
                  ]),
                ),
              ]),
            );
          }),
      ]),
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
        title: Text(context.tr('Consultation'),
            style: const TextStyle(fontWeight: FontWeight.w800)),
      ),
      floatingActionButton: auth.isDoctor
          ? FloatingActionButton.extended(
              backgroundColor: kTeal,
              foregroundColor: Colors.white,
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              onPressed: () async {
                final done = await Navigator.of(context).push<bool>(MaterialPageRoute(
                    builder: (_) => PrescriptionFormScreen(consultationId: widget.consultationId)));
                if (done == true) _reload();
              },
              icon: const Icon(Icons.medication_rounded),
              label: Text(context.tr('Prescription'),
                  style: const TextStyle(fontWeight: FontWeight.w600)),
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
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 110), children: [
                // ---- Header ----
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(color: kInk, borderRadius: BorderRadius.circular(28)),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(context.tr('PATIENT'),
                        style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: kMint,
                            letterSpacing: 1.2)),
                    const SizedBox(height: 6),
                    Text('${appt['patient']?['user']?['full_name']}',
                        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: Colors.white, height: 1.15)),
                    const SizedBox(height: 6),
                    Text(context.tr('Médecin : {name}',
                            {'name': '${appt['doctor']?['user']?['full_name']}'}),
                        style: TextStyle(fontSize: 14.5, color: Colors.white.withValues(alpha: 0.75))),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        const Icon(Icons.calendar_today_rounded, size: 14, color: kMint),
                        const SizedBox(width: 8),
                        Text(fmtDate(c['consultation_date'] as String?),
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13)),
                      ]),
                    ),
                  ]),
                ),

                _block(Icons.fact_check_outlined, context.tr('Diagnostic'), '${c['diagnosis']}'),
                if ((c['notes'] ?? '').toString().isNotEmpty)
                  _block(Icons.notes_rounded, context.tr('Symptômes et observations'), '${c['notes']}'),

                // ---- Prescriptions ----
                Padding(
                  padding: const EdgeInsets.only(top: 26, left: 4),
                  child: Text(context.tr('PRESCRIPTIONS'),
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: kTeal, letterSpacing: 1)),
                ),
                if (prescriptions.isEmpty)
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(top: 10),
                    padding: const EdgeInsets.all(18),
                    decoration: _cardDeco,
                    child: Text(context.tr('Aucune prescription.'),
                        style: TextStyle(color: Colors.grey.shade600)),
                  ),
                for (final raw in prescriptions)
                  _prescription(context, Map<String, dynamic>.from(raw as Map)),
              ]),
            ),
          );
        },
      ),
    );
  }
}


