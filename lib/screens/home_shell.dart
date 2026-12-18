import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../brand.dart';
import '../l10n.dart';
import '../state.dart';
import 'appointments_screen.dart';
import 'consultations_screen.dart';
import 'dashboard_screen.dart';
import 'doctors_screen.dart';
import 'patients_screen.dart';
import 'profile_screen.dart';

class _Tab {
  const _Tab(this.label, this.icon, this.selectedIcon, this.page);
  final String label;
  final IconData icon; // outline, when inactive
  final IconData selectedIcon; // filled, when active
  final Widget page;
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  // Tabs and who sees what: unchanged. Only the icons are new.
  List<_Tab> _tabs() {
    const home = _Tab('Accueil', Icons.grid_view_outlined, Icons.grid_view_rounded, DashboardScreen());
    const appts =
        _Tab('Rendez-vous', Icons.calendar_month_outlined, Icons.calendar_month_rounded, AppointmentsScreen());
    const profile = _Tab('Profil', Icons.person_outline_rounded, Icons.person_rounded, ProfileScreen());
    if (auth.isAdmin) {
      return const [
        home,
        appts,
        _Tab('Patients', Icons.groups_outlined, Icons.groups_rounded, PatientsScreen()),
        _Tab('Médecins', Icons.health_and_safety_outlined, Icons.health_and_safety_rounded, DoctorsScreen()),
        profile,
      ];
    }
    if (auth.isDoctor) {
      return const [
        home,
        appts,
        _Tab('Patients', Icons.groups_outlined, Icons.groups_rounded, PatientsScreen()),
        _Tab('Dossiers', Icons.folder_copy_outlined, Icons.folder_copy_rounded, ConsultationsScreen()),
        profile,
      ];
    }
    return const [
      home,
      appts,
      _Tab('Médecins', Icons.health_and_safety_outlined, Icons.health_and_safety_rounded, DoctorsScreen()),
      _Tab('Historique', Icons.receipt_long_outlined, Icons.receipt_long_rounded, ConsultationsScreen()),
      profile,
    ];
  }

  // Tinted glass bar: translucent cold blue-green + blur of whatever scrolls behind it.
  static const _glassTint = Color(0xFF2FA4A9); // cold blue-green
  static const _glassOpacity = 0.26; // lower = more transparent // lower = more transparent
  static const _blur = 18.0; // higher = blurrier

  Widget _floatingBar(List<_Tab> tabs, int selected) {
    return SafeArea(
      top: false,
      child: Center(
        heightFactor: 1, // without this, Center fills the whole screen height
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Container(
            margin: const EdgeInsets.fromLTRB(16, 6, 16, 12),
            height: 70,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(35),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: _blur, sigmaY: _blur),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: _glassTint.withValues(alpha: _glassOpacity),
                    borderRadius: BorderRadius.circular(35),
                    border: Border.all(color: _glassTint.withValues(alpha: 0.5), width: 1.2),
                  ),
                  child: LayoutBuilder(builder: (context, c) {
                    final w = c.maxWidth;
                    final selW = w * 1.3 / (tabs.length + 0.3); // active tab a little wider
                    final otherW = (w - selW) / (tabs.length - 1);
                    return Row(children: [
                      for (var i = 0; i < tabs.length; i++)
                        _NavItem(
                          tab: tabs[i],
                          selected: i == selected,
                          width: i == selected ? selW : otherW,
                          onTap: () => setState(() => _index = i),
                        ),
                    ]);
                  }),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tabs = _tabs();
    final i = _index.clamp(0, tabs.length - 1);
    return Scaffold(
      extendBody: true, // page scrolls under the glass bar
      backgroundColor: brandPaper,
      appBar: AppBar(
        backgroundColor: brandPaper,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        foregroundColor: brandText,
        centerTitle: false,
        titleSpacing: 20,
        title: Text(
          context.tr(tabs[i].label),
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, letterSpacing: -0.5, color: brandText),
        ),
      ),
      // Tell every tab's Scaffold that the bottom ~76px are taken by the nav bar,
      // so ANY floating action button (even on screens I haven't touched) sits above it.
      body: Builder(builder: (ctx) {
        final mq = MediaQuery.of(ctx);
        return MediaQuery(
          data: mq.copyWith(viewPadding: mq.viewPadding.copyWith(bottom: mq.viewPadding.bottom + 76)),
          child: tabs[i].page,
        );
      }),
      bottomNavigationBar: _floatingBar(tabs, i),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({required this.tab, required this.selected, required this.width, required this.onTap});

  final _Tab tab;
  final bool selected;
  final double width;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: context.tr(tab.label),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
          width: width,
          height: double.infinity,
          decoration: BoxDecoration(
            color: selected ? kTeal.withValues(alpha: 0.30) : Colors.transparent,
            borderRadius: BorderRadius.circular(27),
            border: Border.all(color: selected ? kTeal.withValues(alpha: 0.55) : Colors.transparent),
          ),
          child: Center(
            child: Icon(
              selected ? tab.selectedIcon : tab.icon,
              size: 24,
              color: selected ? brandText : brandText.withValues(alpha: 0.7),
            ),
          ),
        ),
      ),
    );
  }
}


