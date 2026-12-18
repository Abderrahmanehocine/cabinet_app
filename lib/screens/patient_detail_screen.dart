import 'package:flutter/material.dart';

import '../brand.dart';
import '../l10n.dart';
import '../state.dart';
import '../ui.dart';
import 'patient_form_screen.dart';

class PatientDetailScreen extends StatefulWidget {
  const PatientDetailScreen({super.key, required this.patientId});
  final int patientId;

  @override
  State<PatientDetailScreen> createState() => _PatientDetailScreenState();
}

class _PatientDetailScreenState extends State<PatientDetailScreen> {
  late Future<Map<String, dynamic>> _future = _load();
  bool _changed = false;

  Future<Map<String, dynamic>> _load() async {
    final patient = Map<String, dynamic>.from(
      await api.get('/patients/${widget.patientId}') as Map,
    );
    List<dynamic> history = [];
    if (auth.isDoctor) {
      history = await api.getList(
        '/consultations',
        query: {'patient_id': '${widget.patientId}'},
      );
    }
    return {'patient': patient, 'history': history};
  }

  Future<void> _deactivate() async {
    final sure = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(context.tr('Désactiver ce compte ?')),
        content: Text(
          context.tr('Le patient ne pourra plus se connecter. Ses données médicales sont conservées.'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(context.tr('Annuler')),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red.shade600),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(context.tr('Désactiver')),
          ),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    final ok = await guard(
      context,
      () => api.delete('/patients/${widget.patientId}'),
    );
    if (ok && mounted) Navigator.of(context).pop(true);
  }

  Widget _info(IconData icon, String label, Object? v) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    child: Row(
      children: [
        Icon(icon, size: 20, color: kTeal),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
              ),
              const SizedBox(height: 2),
              Text(
                (v == null || '$v'.isEmpty) ? '—' : '$v',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: kInk,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    return PopScope<bool>(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) Navigator.of(context).pop(_changed);
      },
      child: Scaffold(
        backgroundColor: kPaper,
        appBar: AppBar(
          backgroundColor: kPaper,
          surfaceTintColor: Colors.transparent,
          scrolledUnderElevation: 0,
          foregroundColor: kInk,
          title: Text(
            context.tr('Fiche patient'),
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
        ),
        body: FutureBuilder<Map<String, dynamic>>(
          future: _future,
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snap.hasError) return Center(child: Text(errText(snap.error!)));
            final p = Map<String, dynamic>.from(snap.data!['patient'] as Map);
            final u = Map<String, dynamic>.from(p['user'] as Map);
            final history = snap.data!['history'] as List<dynamic>;
            final g = p['gender'];
            final gender = g == 'M'
                ? context.tr('Masculin')
                : (g == 'F' ? context.tr('Féminin') : g);
            final rows = [
              _info(Icons.phone_outlined, context.tr('Téléphone'), u['phone']),
              _info(
                Icons.cake_outlined,
                context.tr('Date de naissance'),
                fmtDate(p['date_of_birth'] as String?),
              ),
              _info(Icons.wc_rounded, context.tr('Sexe'), gender),
              _info(Icons.home_outlined, context.tr('Adresse'), p['address']),
              _info(
                Icons.bloodtype_outlined,
                context.tr('Groupe sanguin'),
                p['blood_group'],
              ),
            ];
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                  children: [
                    // ---- Identity ----
                    Container(
                      padding: const EdgeInsets.fromLTRB(20, 26, 20, 22),
                      decoration: BoxDecoration(
                        color: kInk,
                        borderRadius: BorderRadius.circular(28),
                      ),
                      child: Column(
                        children: [
                          Container(
                            width: 72,
                            height: 72,
                            alignment: Alignment.center,
                            decoration: const BoxDecoration(
                              color: kMint,
                              shape: BoxShape.circle,
                            ),
                            child: Text(
                              initialsOf('${u['full_name']}'),
                              style: const TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.w800,
                                color: kInk,
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            '${u['full_name']}',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${u['email']}',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.white.withValues(alpha: 0.75),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // ---- Details ----
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: kLine),
                      ),
                      child: Column(
                        children: [
                          for (var i = 0; i < rows.length; i++) ...[
                            if (i > 0)
                              const Divider(
                                height: 1,
                                color: kLine,
                                indent: 50,
                              ),
                            rows[i],
                          ],
                        ],
                      ),
                    ),

                    // ---- Admin actions ----
                    if (auth.isAdmin) ...[
                      const SizedBox(height: 20),
                      FilledButton.icon(
                        style: brandButton,
                        icon: const Icon(Icons.edit_rounded, size: 20),
                        label: Text(context.tr('Modifier')),
                        onPressed: () async {
                          final done = await Navigator.of(context).push<bool>(
                            MaterialPageRoute(
                              builder: (_) => PatientFormScreen(patient: p),
                            ),
                          );
                          if (done == true) {
                            _changed = true;
                            setState(() => _future = _load());
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(54),
                          foregroundColor: Colors.red.shade600,
                          backgroundColor: Colors.white,
                          side: BorderSide(color: Colors.red.shade200),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          textStyle: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        icon: const Icon(Icons.block_rounded, size: 20),
                        label: Text(context.tr('Désactiver')),
                        onPressed: _deactivate,
                      ),
                    ],

                    // ---- Doctor: history ----
                    if (auth.isDoctor) ...[
                      brandSection(context.tr('Historique des consultations')),
                      if (history.isEmpty)
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: kLine),
                          ),
                          child: Text(
                            context.tr('Aucune consultation.'),
                            style: TextStyle(color: Colors.grey.shade600),
                          ),
                        ),
                      for (final c in history)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: kLine),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: kMint.withValues(alpha: 0.35),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: const Icon(
                                    Icons.assignment_rounded,
                                    color: kInk,
                                    size: 22,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${c['diagnosis']}',
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                          color: kInk,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        fmtDate(
                                          c['consultation_date'] as String?,
                                        ),
                                        style: TextStyle(
                                          fontSize: 13,
                                          color: Colors.grey.shade600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
