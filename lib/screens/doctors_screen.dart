import 'package:flutter/material.dart';

import '../brand.dart';
import '../l10n.dart';
import '../state.dart';
import '../transitions.dart';
import '../ui.dart';
import 'appointment_form_screen.dart';
import 'doctor_form_screen.dart';

class DoctorsScreen extends StatefulWidget {
  const DoctorsScreen({super.key});

  @override
  State<DoctorsScreen> createState() => _DoctorsScreenState();
}

class _DoctorsScreenState extends State<DoctorsScreen> {
  late Future<List<dynamic>> _future = api.getList('/doctors');
  final _search = TextEditingController();
  String _q = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _reload() async {
    setState(() => _future = api.getList('/doctors'));
    try {
      await _future;
    } catch (_) {}
  }

  String _initials(String name) {
    final clean = name
        .replaceAll(RegExp(r'^(dr\.?|docteur)\s+', caseSensitive: false), '')
        .trim();
    return clean.isEmpty ? '?' : initialsOf(clean);
  }

  bool _matches(Map<String, dynamic> d) {
    if (_q.isEmpty) return true;
    final name = '${(d['user'] as Map)['full_name']}'.toLowerCase();
    final specialty = '${d['specialty']}'.toLowerCase();
    return name.contains(_q) || specialty.contains(_q);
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
    final bottom =
        MediaQuery.of(context).viewPadding.bottom + (auth.isAdmin ? 104 : 24);
    return Scaffold(
      backgroundColor: brandPaper,
      floatingActionButton: auth.isAdmin
          ? Padding(
              // lifts the button above the glass nav bar (only on this screen)
              padding: const EdgeInsets.only(bottom: 20),
              child: FloatingActionButton.extended(
                onPressed: () => _openForm(),
                backgroundColor: kTeal,
                foregroundColor: Colors.white,
                elevation: 3,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
                icon: const Icon(Icons.add_rounded),
                label: Text(
                  context.tr('Médecin'),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            )
          : null,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
            child: TextField(
              controller: _search,
              textInputAction: TextInputAction.search,
              style: TextStyle(color: brandText, fontWeight: FontWeight.w500),
              onChanged: (v) => setState(() => _q = v.trim().toLowerCase()),
              decoration: brandInput(
                context.tr('Rechercher'),
                icon: Icons.search_rounded,
                suffix: _q.isEmpty
                    ? null
                    : IconButton(
                        icon: Icon(
                          Icons.close_rounded,
                          color: brandText.withValues(alpha: 0.55),
                        ),
                        onPressed: () {
                          _search.clear();
                          setState(() => _q = '');
                        },
                      ),
              ),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<dynamic>>(
              future: _future,
              builder: (context, snap) {
                if (snap.connectionState != ConnectionState.done) {
                  return const Center(
                    child: CircularProgressIndicator(color: kTeal),
                  );
                }
                if (snap.hasError) return _error(context, snap.error!);

                final all = (snap.data ?? [])
                    .map((e) => Map<String, dynamic>.from(e as Map))
                    .toList();
                final items = all.where(_matches).toList();

                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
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
                          ),
                          const SizedBox(width: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: kMint.withValues(alpha: 0.4),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              '${items.length}',
                              style: TextStyle(
                                color: brandText,
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: RefreshIndicator(
                        color: kTeal,
                        onRefresh: _reload,
                        child: items.isEmpty
                            ? ListView(
                                physics: const AlwaysScrollableScrollPhysics(),
                                children: [_empty(context)],
                              )
                            : ListView.builder(
                                physics: const AlwaysScrollableScrollPhysics(),
                                keyboardDismissBehavior:
                                    ScrollViewKeyboardDismissBehavior.onDrag,
                                padding: EdgeInsets.fromLTRB(16, 2, 16, bottom),
                                itemCount: items.length,
                                itemBuilder: (context, i) {
                                  final d = items[i];
                                  return FadeSlideIn(
                                    key: ValueKey(d['id']),
                                    index: i,
                                    child: _DoctorCard(
                                      doctor: d,
                                      initials: _initials(
                                        '${(d['user'] as Map)['full_name']}',
                                      ),
                                      onTap: () => _onTap(d),
                                    ),
                                  );
                                },
                              ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _empty(BuildContext context) => Padding(
        padding: const EdgeInsets.all(48),
        child: Column(
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: kMint.withValues(alpha: 0.3),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.health_and_safety_outlined,
                size: 34,
                color: kTeal,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              context.tr('Aucun médecin.'),
              style: TextStyle(
                color: brandText.withValues(alpha: 0.6),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );

  Widget _error(BuildContext context, Object error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.cloud_off_rounded,
                size: 34,
                color: Colors.red.shade400,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              errText(error),
              textAlign: TextAlign.center,
              style: TextStyle(color: brandText, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              style: brandButton.copyWith(
                minimumSize: const WidgetStatePropertyAll(Size(180, 50)),
              ),
              onPressed: _reload,
              icon: const Icon(Icons.refresh_rounded),
              label: Text(context.tr('Réessayer')),
            ),
          ],
        ),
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
    final tappable = auth.isPatient || auth.isAdmin;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Material(
          color: brandSurface,
          borderRadius: BorderRadius.circular(22),
          child: InkWell(
            borderRadius: BorderRadius.circular(22),
            onTap: tappable ? onTap : null,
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
                      boxShadow: [
                        BoxShadow(
                          color: kTeal.withValues(alpha: 0.28),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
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
                            letterSpacing: -0.2,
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
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.local_hospital_rounded,
                                size: 13,
                                color: kTeal,
                              ),
                              const SizedBox(width: 5),
                              Flexible(
                                child: Text(
                                  specialty,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: brandText,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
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