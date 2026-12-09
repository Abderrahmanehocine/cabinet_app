import 'package:flutter/material.dart';

import '../state.dart';
import 'appointments_screen.dart';
import 'consultations_screen.dart';
import 'dashboard_screen.dart';
import 'doctors_screen.dart';
import 'patients_screen.dart';
import 'profile_screen.dart';

class _Tab {
  const _Tab(this.label, this.icon, this.page);
  final String label;
  final IconData icon;
  final Widget page;
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  List<_Tab> _tabs() {
    const home = _Tab('Accueil', Icons.dashboard_outlined, DashboardScreen());
    const appts = _Tab('Rendez-vous', Icons.event_outlined, AppointmentsScreen());
    const profile = _Tab('Profil', Icons.person_outline, ProfileScreen());
    if (auth.isAdmin) {
      return const [
        home,
        appts,
        _Tab('Patients', Icons.people_outline, PatientsScreen()),
        _Tab('Médecins', Icons.medical_services_outlined, DoctorsScreen()),
        profile,
      ];
    }
    if (auth.isDoctor) {
      return const [
        home,
        appts,
        _Tab('Patients', Icons.people_outline, PatientsScreen()),
        _Tab('Dossiers', Icons.folder_outlined, ConsultationsScreen()),
        profile,
      ];
    }
    return const [
      home,
      appts,
      _Tab('Médecins', Icons.medical_services_outlined, DoctorsScreen()),
      _Tab('Historique', Icons.history, ConsultationsScreen()),
      profile,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final tabs = _tabs();
    final i = _index.clamp(0, tabs.length - 1);
    return Scaffold(
      appBar: AppBar(title: Text(tabs[i].label)),
      body: tabs[i].page,
      bottomNavigationBar: NavigationBar(
        selectedIndex: i,
        onDestinationSelected: (v) => setState(() => _index = v),
        destinations: [for (final t in tabs) NavigationDestination(icon: Icon(t.icon), label: t.label)],
      ),
    );
  }
}
