import 'package:flutter/material.dart';

import '../brand.dart';
import '../l10n.dart';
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

  String _initials(String name) {
    final parts = name
        .replaceAll(RegExp(r'^(dr\.?|docteur)\s+', caseSensitive: false), '')
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  Future<void> _openForm([Map<String, dynamic>? doctor]) async {
    final done = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => DoctorFormScreen(doctor: doctor)),
    );
    if (done == true) _reload();
  }

  Future<void> _onTap(Map<String, dynamic> d) async {
    if (auth.isPatient) {
      final created = await Navigator.of(context).push<bool>(
        MaterialPageRoute(
          builder: (_) => AppointmentFormScreen(doctorId: d['id'] as int),
        ),
      );
      if (created == true && mounted) {
        snack(context, context.tr('Retrouvez-le dans « Rendez-vous ».'));
      }
    } else if (auth.isAdmin) {
      await _openForm(d);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: brandPaper,
      floatingActionButton: auth.isAdmin
          ? FloatingActionButton.extended(
              onPressed: () => _openForm(),
              backgroundColor: kTeal,
              foregroundColor: Colors.white,
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              icon: const Icon(Icons.add_rounded),
              label: Text(
                context.tr('Médecin'),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            )
          : null,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.tr('Nos médecins'),
                        style: TextStyle(
                          color: brandText,
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        auth.isPatient
                            ? context.tr(
                                'Choisissez un médecin pour prendre rendez-vous.',
                              )
                            : context.tr('L\'équipe médicale du cabinet.'),
                        style: TextStyle(
                          color: brandText.withValues(alpha: 0.6),
                          fontSize: 13.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ReloadableList(
              key: ValueKey(_version),
              loader: () => api.getList('/doctors'),
              emptyText: context.tr('Aucun médecin.'),
              divided: false,
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
              itemBuilder: (context, d) => _DoctorCard(
                doctor: d,
                initials: _initials('${(d['user'] as Map)['full_name']}'),
                onTap: () => _onTap(d),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DoctorCard extends StatelessWidget {
  const _DoctorCard({
    required this.doctor,
    required this.initials,
    required this.onTap,
  });

  final Map<String, dynamic> doctor;
  final String initials;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final u = Map<String, dynamic>.from(doctor['user'] as Map);
    final hours = (doctor['working_hours'] ?? '').toString();
    final specialty = '${doctor['specialty']}';

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: brandSurface,
        borderRadius: BorderRadius.circular(22),
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: (auth.isPatient || auth.isAdmin) ? onTap : null,
          child: Ink(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: brandLine),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 56,
                  height: 56,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [kInk, kTeal],
                    ),
                  ),
                  child: Text(
                    initials,
                    style: const TextStyle(
                      color: kMint,
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${u['full_name']}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: brandText,
                          fontSize: 16.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: kMint.withValues(alpha: 0.35),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          specialty,
                          style: TextStyle(
                            color: brandText,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      if (hours.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.schedule_rounded,
                              size: 16,
                              color: brandText.withValues(alpha: 0.5),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                hours,
                                style: TextStyle(
                                  color: brandText.withValues(alpha: 0.65),
                                  fontSize: 13,
                                  height: 1.3,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                if (auth.isPatient)
                  _action(Icons.event_available_rounded, kTeal, Colors.white)
                else if (auth.isAdmin)
                  _action(Icons.edit_rounded, brandPaper, kTeal),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _action(IconData icon, Color bg, Color fg) => Container(
    width: 42,
    height: 42,
    decoration: BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(14),
      border: bg == brandPaper ? Border.all(color: brandLine) : null,
    ),
    child: Icon(icon, size: 21, color: fg),
  );
}
