import 'package:flutter/material.dart';

import '../brand.dart';
import '../l10n.dart';
import '../state.dart';
import '../ui.dart';
import 'dashboard_hero.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late Future<dynamic> _future = api.get('/dashboard');

  // clé API -> (libellé, icône, couleur d'accent)
  static const _labels = <String, (String, IconData, Color)>{
    'patients': ('Patients', Icons.groups_rounded, Color(0xFF0F766E)),
    'doctors': ('Médecins', Icons.medical_services_rounded, Color(0xFF2563EB)),
    'appointments': ('Rendez-vous', Icons.calendar_month_rounded, Color(0xFF7C3AED)),
    'pending_appointments': ('En attente', Icons.hourglass_top_rounded, Color(0xFFF59E0B)),
    'confirmed_appointments': ('Confirmés', Icons.verified_rounded, Color(0xFF16A34A)),
    'today_appointments': ('Aujourd\'hui', Icons.today_rounded, Color(0xFF0F766E)),
    'upcoming_appointments': ('À venir', Icons.event_available_rounded, Color(0xFFEC4899)),
    'consultations_done': ('Consultations', Icons.assignment_turned_in_rounded, Color(0xFF0891B2)),
    'prescriptions': ('Prescriptions', Icons.medication_rounded, Color(0xFFEA580C)),
  };

  static const _days = ['lundi', 'mardi', 'mercredi', 'jeudi', 'vendredi', 'samedi', 'dimanche'];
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
      color: brandPaper,
      child: FutureBuilder<dynamic>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator(color: kTeal));
          }
          if (snap.hasError) return _error(context, snap.error!);

          final data = Map<String, dynamic>.from(snap.data as Map);
          final entries = data.entries.where((e) => e.key != 'role' && _labels.containsKey(e.key)).toList();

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
              // HomeShell ajoute déjà la hauteur de la barre de navigation
              // à viewPadding.bottom : la dernière carte reste visible.
              padding: EdgeInsets.fromLTRB(16, 16, 16, MediaQuery.of(context).viewPadding.bottom + 32),
              children: [
                if (hero != null)
                  _Reveal(
                    index: 0,
                    child: DashboardHero(
                      dateText: _today(context),
                      greeting: context.tr('Salut, {name} 👋', {'name': auth.name}).replaceAll('👋', '').trim(),
                      todayCount: int.tryParse('${hero.value}') ?? 0,
                      todayLabel: context.tr(_labels[hero.key]!.$1),
                    ),
                  ),
                const SizedBox(height: 28),
                _SectionTitle(context.tr('Aperçu du cabinet')),
                const SizedBox(height: 14),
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
              decoration: BoxDecoration(color: Colors.red.shade50, shape: BoxShape.circle),
              child: Icon(Icons.cloud_off_rounded, size: 34, color: Colors.red.shade400),
            ),
            const SizedBox(height: 16),
            Text(
              errText(error),
              textAlign: TextAlign.center,
              style: TextStyle(color: brandText, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              style: brandButton.copyWith(minimumSize: const WidgetStatePropertyAll(Size(180, 50))),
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

/// Section title with a small accent bar.
class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Row(children: [
        Container(
          width: 4,
          height: 20,
          decoration: BoxDecoration(
            color: kTeal,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          text,
          style: TextStyle(color: brandText, fontSize: 18, fontWeight: FontWeight.w800, letterSpacing: -0.3),
        ),
      ]),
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
    final deep = Color.lerp(color, kInk, 0.35)!;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: brandSurface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: brandLine),
        boxShadow: [
          BoxShadow(color: kInk.withValues(alpha: 0.05), blurRadius: 16, offset: const Offset(0, 6)),
        ],
      ),
      child: Stack(children: [
        // soft tinted corner
        Positioned(
          right: -22,
          top: -22,
          child: Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(shape: BoxShape.circle, color: color.withValues(alpha: 0.07)),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [color, deep],
                  ),
                  boxShadow: [
                    BoxShadow(color: color.withValues(alpha: 0.32), blurRadius: 10, offset: const Offset(0, 4)),
                  ],
                ),
                child: Icon(icon, size: 22, color: Colors.white),
              ),
              const SizedBox(height: 18),
              _CountUp(value),
              const SizedBox(height: 6),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: brandText.withValues(alpha: 0.6),
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ]),
    );
  }
}

/// Number that counts up from 0 when the tile appears.
class _CountUp extends StatelessWidget {
  const _CountUp(this.value);
  final String value;

  static final _style = TextStyle(
    color: brandText,
    fontSize: 32,
    fontWeight: FontWeight.w800,
    height: 1,
    letterSpacing: -1,
  );

  @override
  Widget build(BuildContext context) {
    final n = int.tryParse(value);
    if (n == null) return Text(value, style: _style);
    return TweenAnimationBuilder<int>(
      tween: IntTween(begin: 0, end: n),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeOutCubic,
      builder: (_, v, _) => Text('$v', style: _style),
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
        child: Transform.translate(offset: Offset(0, 18 * (1 - t)), child: child),
      ),
      child: child,
    );
  }
}


