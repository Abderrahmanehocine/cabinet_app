import 'package:flutter/material.dart';

import '../state.dart';
import '../ui.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late Future<dynamic> _future = api.get('/dashboard');

  static const _labels = {
    'patients': ('Patients', Icons.people),
    'doctors': ('Médecins', Icons.medical_services),
    'appointments': ('Rendez-vous', Icons.event),
    'pending_appointments': ('En attente', Icons.hourglass_empty),
    'confirmed_appointments': ('Confirmés', Icons.check_circle_outline),
    'today_appointments': ('Aujourd\'hui', Icons.today),
    'upcoming_appointments': ('À venir', Icons.upcoming),
    'consultations_done': ('Consultations', Icons.assignment_turned_in),
    'prescriptions': ('Prescriptions', Icons.medication),
  };

  Future<void> _reload() async {
    setState(() => _future = api.get('/dashboard'));
    try {
      await _future;
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<dynamic>(
      future: _future,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snap.hasError) {
          return Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(errText(snap.error!)),
              const SizedBox(height: 12),
              FilledButton(onPressed: _reload, child: const Text('Réessayer')),
            ]),
          );
        }
        final data = Map<String, dynamic>.from(snap.data as Map);
        final entries = data.entries.where((e) => e.key != 'role' && _labels.containsKey(e.key)).toList();
        return RefreshIndicator(
          onRefresh: _reload,
          child: ListView(padding: const EdgeInsets.all(16), children: [
            Text('Bonjour, ${auth.name}', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            Wrap(spacing: 12, runSpacing: 12, children: [
              for (final e in entries)
                SizedBox(
                  width: 160,
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Icon(_labels[e.key]!.$2, color: Theme.of(context).colorScheme.primary),
                        const SizedBox(height: 8),
                        Text('${e.value}', style: Theme.of(context).textTheme.headlineMedium),
                        Text(_labels[e.key]!.$1),
                      ]),
                    ),
                  ),
                ),
            ]),
          ]),
        );
      },
    );
  }
}
