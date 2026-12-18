import 'package:flutter/material.dart';

import '../brand.dart';
import '../l10n.dart';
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

  // Logic unchanged.
  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    dynamic created;
    final ok = await guard(context, () async {
      created = await api.post(
        '/consultations',
        body: {
          'appointment_id': widget.appointment['id'],
          'diagnosis': _diagnosis.text.trim(),
          if (_notes.text.trim().isNotEmpty) 'notes': _notes.text.trim(),
        },
      );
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
      MaterialPageRoute(
        builder: (_) => ConsultationDetailScreen(consultationId: id),
      ),
      result: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final patient = widget.appointment['patient']?['user']?['full_name'];
    return Scaffold(
      backgroundColor: brandPaper,
      appBar: AppBar(
        backgroundColor: brandPaper,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        foregroundColor: brandText,
        title: Text(
          context.tr('Nouvelle consultation'),
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Form(
              key: _form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: kInk,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.tr('PATIENT'),
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: kMint,
                            letterSpacing: 1.2,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '$patient',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            const Icon(
                              Icons.schedule_rounded,
                              size: 16,
                              color: kMint,
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                context.tr('Rendez-vous du {date} à {time}', {
                                  'date': fmtDate(
                                    widget.appointment['appointment_date']
                                        as String?,
                                  ),
                                  'time': hhmm(
                                    widget.appointment['start_time'] as String?,
                                  ),
                                }),
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.white.withValues(alpha: 0.8),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  brandSection(context.tr('Observations')),
                  brandField(
                    _notes,
                    context.tr('Symptômes et observations'),
                    maxLines: 5,
                  ),
                  brandSection(context.tr('Diagnostic')),
                  brandField(
                    _diagnosis,
                    context.tr('Diagnostic'),
                    validator: requiredRule,
                    maxLines: 3,
                  ),
                  const SizedBox(height: 10),
                  FilledButton(
                    style: brandButton,
                    onPressed: _busy ? null : _submit,
                    child: _busy
                        ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          )
                        : Text(context.tr('Enregistrer la consultation')),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
