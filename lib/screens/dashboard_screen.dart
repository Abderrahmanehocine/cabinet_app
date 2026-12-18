import 'package:flutter/material.dart';

import '../brand.dart';
import '../l10n.dart';
import '../state.dart';
import '../ui.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late Future<dynamic> _future = api.get('/dashboard');

  // clé API -> (libellé, icône, couleur d'accent)
  static const _labels = <String, (String, IconData, Color)>{
    'patients': ('Patients', Icons.people_alt_rounded, Color(0xFF0F766E)),
    'doctors': ('Médecins', Icons.medical_services_rounded, Color(0xFF2563EB)),
    'appointments': ('Rendez-vous', Icons.event_rounded, Color(0xFF7C3AED)),
    'pending_appointments': (
      'En attente',
      Icons.hourglass_top_rounded,
      Color(0xFFF59E0B)
    ),
    'confirmed_appointments': (
      'Confirmés',
      Icons.check_circle_rounded,
      Color(0xFF16A34A)
    ),
    'today_appointments': (
      'Aujourd\'hui',
      Icons.today_rounded,
      Color(0xFF0F766E)
    ),
    'upcoming_appointments': (
      'À venir',
      Icons.upcoming_rounded,
      Color(0xFFEC4899)
    ),
    'consultations_done': (
      'Consultations',
      Icons.assignment_turned_in_rounded,
      Color(0xFF0891B2)
    ),
    'prescriptions': (
      'Prescriptions',
      Icons.medication_rounded,
      Color(0xFFEA580C)
    ),
  };

  static const _days = [
    'lundi', 'mardi', 'mercredi', 'jeudi', 'vendredi', 'samedi', 'dimanche'
  ];
  static const _months = [
    'janvier', 'février', 'mars', 'avril', 'mai', 'juin', 'juillet',
    'août', 'septembre', 'octobre', 'novembre', 'décembre'
  ];

  String _today(BuildContext context) {
    final d = DateTime.now();
    return '${context.tr(_days[d.weekday - 1])} ${d.day} ${context.tr(_months[d.month - 1])}';
  }

  Future<void> _reload() async {
    setState(() => _future = api.get('/dashboard'));
    try {
      await _future;
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: kPaper,
      child: FutureBuilder<dynamic>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(
              child: CircularProgressIndicator(color: kTeal),
            );
          }
          if (snap.hasError) return _error(context, snap.error!);

          final data = Map<String, dynamic>.from(snap.data as Map);
          final entries = data.entries
              .where((e) => e.key != 'role' && _labels.containsKey(e.key))
              .toList();

          // La carte héro met en avant les RDV du jour (sinon le 1er chiffre).
          MapEntry<String, dynamic>? hero;
          for (final e in entries) {
            if (e.key == 'today_appointments') hero = e;
          }
          hero ??= entries.isEmpty ? null : entries.first;
          final rest = entries.where((e) => e.key != hero?.key).toList();

          return RefreshIndicator(
            color: kTeal,
            onRefresh: _reload,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
              children: [
                _Reveal(index: 0, child: _hero(context, hero)),
                const SizedBox(height: 24),
                Padding(
                  padding: const EdgeInsets.only(left: 4, bottom: 12),
                  child: Text(
                    context.tr('Aperçu du cabinet'),
                    style: const TextStyle(
                      color: kInk,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                LayoutBuilder(builder: (context, c) {
                  const gap = 12.0;
                  final cols = c.maxWidth >= 900
                      ? 4
                      : c.maxWidth >= 600
                          ? 3
                          : 2;
                  final w = (c.maxWidth - gap * (cols - 1)) / cols;
                  return Wrap(
                    spacing: gap,
                    runSpacing: gap,
                    children: [
                      for (var i = 0; i < rest.length; i++)
                        _Reveal(
                          index: i + 1,
                          child: SizedBox(
                            width: w,
                            child: _StatTile(
                              label: context.tr(_labels[rest[i].key]!.$1),
                              icon: _labels[rest[i].key]!.$2,
                              color: _labels[rest[i].key]!.$3,
                              value: '${rest[i].value}',
                            ),
                          ),
                        ),
                    ],
                  );
                }),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _hero(BuildContext context, MapEntry<String, dynamic>? hero) {
    final label = hero == null ? '' : context.tr(_labels[hero.key]!.$1);
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [kInk, kTeal],
        ),
        boxShadow: [
          BoxShadow(
            color: kInk.withValues(alpha: 0.25),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Stack(
        children: [
          // décor : cercles translucides
          Positioned(
            right: -30,
            top: -30,
            child: _bubble(110, 0.10),
          ),
          Positioned(
            right: 40,
            bottom: -50,
            child: _bubble(90, 0.07),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.calendar_month_rounded,
                        size: 15, color: kMint),
                    const SizedBox(width: 6),
                    Text(
                      _today(context),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Text(
                context.tr('Salut, {name} 👋', {'name': auth.name}),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  height: 1.15,
                ),
              ),
              if (hero != null) ...[
                const SizedBox(height: 20),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${hero.value}',
                      style: const TextStyle(
                        color: kMint,
                        fontSize: 52,
                        fontWeight: FontWeight.w900,
                        height: 1,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Text(
                        label,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.85),
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _bubble(double size, double alpha) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withValues(alpha: alpha),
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
                color: Colors.red.shade50,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.cloud_off_rounded,
                  size: 34, color: Colors.red.shade400),
            ),
            const SizedBox(height: 16),
            Text(
              errText(error),
              textAlign: TextAlign.center,
              style: const TextStyle(color: kInk, fontWeight: FontWeight.w600),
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

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.icon,
    required this.color,
    required this.value,
  });

  final String label;
  final IconData icon;
  final Color color;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: kLine),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, size: 22, color: color),
          ),
          const SizedBox(height: 16),
          Text(
            value,
            style: const TextStyle(
              color: kInk,
              fontSize: 30,
              fontWeight: FontWeight.w800,
              height: 1,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: kInk.withValues(alpha: 0.6),
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

/// Petite animation d'entrée (fondu + glissement) échelonnée par index.
class _Reveal extends StatelessWidget {
  const _Reveal({required this.index, required this.child});

  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 350 + index * 70),
      curve: Curves.easeOutCubic,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, 18 * (1 - t)),
          child: child,
        ),
      ),
      child: child,
    );
  }
}