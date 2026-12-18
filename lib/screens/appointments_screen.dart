import 'package:flutter/material.dart';

import '../brand.dart';
import '../l10n.dart';
import '../state.dart';
import '../ui.dart';
import 'appointment_form_screen.dart';
import 'consultation_form_screen.dart';

const _months = [
  'janv.',
  'févr.',
  'mars',
  'avr.',
  'mai',
  'juin',
  'juil.',
  'août',
  'sept.',
  'oct.',
  'nov.',
  'déc.',
];

class AppointmentsScreen extends StatefulWidget {
  const AppointmentsScreen({super.key});

  @override
  State<AppointmentsScreen> createState() => _AppointmentsScreenState();
}

class _AppointmentsScreenState extends State<AppointmentsScreen> {
  String _status = '';
  int _version = 0;

  void _reload() => setState(() => _version++);

  String _title(Map<String, dynamic> a) {
    final patient = (a['patient']?['user']?['full_name'] ?? '') as String;
    final doctor = (a['doctor']?['user']?['full_name'] ?? '') as String;
    if (auth.isPatient) return doctor;
    if (auth.isAdmin) return '$patient  →  $doctor';
    return patient;
  }

  // Logic unchanged; only the look of the sheet changed.
  Future<void> _actions(Map<String, dynamic> a) async {
    final status = a['status'] as String;
    final id = a['id'];
    final canConfirm = auth.isAdmin && status == 'pending';
    final canConsult = auth.isDoctor && status == 'confirmed';
    final canCancel =
        (auth.isAdmin || auth.isPatient) &&
        (status == 'pending' || status == 'confirmed');
    final choice = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: brandSurface,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: Text(
                  _title(a),
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 18,
                    color: brandText,
                  ),
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    '${fmtDate(a['appointment_date'])}  ${hhmm(a['start_time'])} - ${hhmm(a['end_time'])}'
                    '${(a['reason'] ?? '').toString().isEmpty ? '' : '\n${a['reason']}'}',
                  ),
                ),
              ),
              Divider(color: brandLine),
              if (!canConfirm && !canConsult && !canCancel)
                ListTile(title: Text(ctx.tr('Aucune action disponible.'))),
              if (canConfirm)
                _action(
                  ctx,
                  Icons.check_rounded,
                  ctx.tr('Confirmer'),
                  'confirm',
                ),
              if (canConsult)
                _action(
                  ctx,
                  Icons.assignment_add,
                  ctx.tr('Enregistrer la consultation'),
                  'consult',
                ),
              if (canCancel)
                _action(
                  ctx,
                  Icons.cancel_outlined,
                  ctx.tr('Annuler le rendez-vous'),
                  'cancel',
                  color: Colors.red.shade600,
                ),
            ],
          ),
        ),
      ),
    );
    if (choice == null || !mounted) return;

    if (choice == 'consult') {
      final done = await Navigator.of(context).push<bool>(
        MaterialPageRoute(
          builder: (_) => ConsultationFormScreen(appointment: a),
        ),
      );
      if (done == true) _reload();
      return;
    }
    if (choice == 'cancel') {
      final sure = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: Text(ctx.tr('Annuler ce rendez-vous ?')),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(ctx.tr('Non')),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Colors.red.shade600,
              ),
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(ctx.tr('Oui, annuler')),
            ),
          ],
        ),
      );
      if (sure != true || !mounted) return;
    }
    final ok = await guard(
      context,
      () => api.post('/appointments/$id/$choice'),
    );
    if (ok) _reload();
  }

  Widget _action(
    BuildContext ctx,
    IconData icon,
    String label,
    String value, {
    Color color = kTeal,
  }) {
    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 20, color: color),
      ),
      title: Text(
        label,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          color: color == kTeal ? brandText : color,
        ),
      ),
      onTap: () => Navigator.pop(ctx, value),
    );
  }

  Widget _dateBlock(BuildContext context, Map<String, dynamic> a) {
    final raw = (a['appointment_date'] ?? '').toString();
    var day = '';
    var month = '';
    if (raw.length >= 10) {
      day = raw.substring(8, 10);
      final m = int.tryParse(raw.substring(5, 7)) ?? 0;
      if (m >= 1 && m <= 12) month = context.tr(_months[m - 1]);
    }
    return Container(
      width: 58,
      height: 62,
      decoration: BoxDecoration(
        color: kMint.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            day,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: brandText,
              height: 1.1,
            ),
          ),
          Text(
            month.toUpperCase(),
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: kTeal,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _card(Map<String, dynamic> a) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Material(
        color: brandSurface,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: brandLine),
        ),
        child: InkWell(
          onTap: () => _actions(a),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                _dateBlock(context, a),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _title(a),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: brandText,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(
                            Icons.schedule_rounded,
                            size: 16,
                            color: Colors.grey.shade600,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${hhmm(a['start_time'])} - ${hhmm(a['end_time'])}',
                            style: TextStyle(
                              color: Colors.grey.shade700,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const Spacer(),
                          StatusChip(a['status'] as String),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filters = {
      '': context.tr('Tous'),
      'pending': context.tr('En attente'),
      'confirmed': context.tr('Confirmés'),
      'completed': context.tr('Terminés'),
      'cancelled': context.tr('Annulés'),
    };
    return Scaffold(
      backgroundColor: brandPaper,
      floatingActionButtonLocation: const FabAboveNavBar(),
      floatingActionButton: (auth.isAdmin || auth.isPatient)
          ? FloatingActionButton.extended(
              backgroundColor: kTeal,
              foregroundColor: Colors.white,
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              onPressed: () async {
                final created = await Navigator.of(context).push<bool>(
                  MaterialPageRoute(
                    builder: (_) => const AppointmentFormScreen(),
                  ),
                );
                if (created == true) _reload();
              },
              icon: const Icon(Icons.add_rounded),
              label: Text(
                context.tr('Rendez-vous'),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            )
          : null,
      body: Column(
        children: [
          SizedBox(
            height: 60,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              children: [
                for (final e in filters.entries)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(e.value),
                      selected: _status == e.key,
                      showCheckmark: false,
                      selectedColor: brandText,
                      backgroundColor: brandSurface,
                      shape: const StadiumBorder(),
                      side: BorderSide(
                        color: _status == e.key ? brandText : brandLine,
                      ),
                      labelStyle: TextStyle(
                        color: _status == e.key ? Colors.white : brandText,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                      onSelected: (_) => setState(() {
                        _status = e.key;
                        _version++;
                      }),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: ReloadableList(
              key: ValueKey('$_status-$_version'),
              loader: () => api.getList(
                '/appointments',
                query: {if (_status.isNotEmpty) 'status': _status},
              ),
              emptyText: context.tr('Aucun rendez-vous.'),
              divided: false,
              padding: const EdgeInsets.only(top: 4, bottom: 130),
              itemBuilder: (context, a) => _card(a),
            ),
          ),
        ],
      ),
    );
  }
}
