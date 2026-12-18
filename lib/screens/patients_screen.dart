import 'package:flutter/material.dart';

import '../brand.dart';
import '../l10n.dart';
import '../state.dart';
import '../ui.dart';
import 'patient_detail_screen.dart';
import 'patient_form_screen.dart';

class PatientsScreen extends StatefulWidget {
  const PatientsScreen({super.key});
  @override
  State<PatientsScreen> createState() => _PatientsScreenState();
}

class _PatientsScreenState extends State<PatientsScreen> {
  final _search = TextEditingController();
  String _q = '';
  int _version = 0;
  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _reload() => setState(() => _version++);
  Widget _card(Map<String, dynamic> p) {
    final u = Map<String, dynamic>.from(p['user'] as Map);
    final active = u['is_active'] != false;
    final name = '${u['full_name']}';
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
          onTap: () async {
            final changed = await Navigator.of(context).push<bool>(
              MaterialPageRoute(
                builder: (_) => PatientDetailScreen(patientId: p['id'] as int),
              ),
            );
            if (changed == true) _reload();
          },
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: active
                        ? kMint.withValues(alpha: 0.35)
                        : Colors.grey.shade200,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    initialsOf(name),
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 17,
                      color: active ? brandText : Colors.grey.shade600,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: active ? brandText : Colors.grey.shade600,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${u['email']}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      if (!active)
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade200,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              context.tr('Désactivé'),
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: Colors.grey.shade700,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: Colors.grey.shade400),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    OutlineInputBorder border(Color c, [double w = 1]) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: c, width: w),
    );
    return Scaffold(
      backgroundColor: brandPaper,
      floatingActionButtonLocation: const FabAboveNavBar(),
      floatingActionButton: auth.isAdmin
          ? FloatingActionButton.extended(
              backgroundColor: kTeal,
              foregroundColor: Colors.white,
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              onPressed: () async {
                final done = await Navigator.of(context).push<bool>(
                  MaterialPageRoute(builder: (_) => const PatientFormScreen()),
                );
                if (done == true) _reload();
              },
              icon: const Icon(Icons.person_add_alt_1_rounded),
              label: Text(
                context.tr('Patient'),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            )
          : null,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
            child: TextField(
              controller: _search,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search_rounded, color: kTeal),
                hintText: context.tr('Rechercher (nom, e-mail, téléphone)'),
                hintStyle: TextStyle(color: Colors.grey.shade500, fontSize: 14),
                filled: true,
                fillColor: brandSurface,
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
                border: border(brandLine),
                enabledBorder: border(brandLine),
                focusedBorder: border(kTeal, 1.8),
              ),
              onSubmitted: (v) => setState(() {
                _q = v.trim();
                _version++;
              }),
            ),
          ),
          Expanded(
            child: ReloadableList(
              key: ValueKey('$_q-$_version'),
              loader: () =>
                  api.getList('/patients', query: {if (_q.isNotEmpty) 'q': _q}),
              emptyText: context.tr('Aucun patient.'),
              divided: false,
              padding: const EdgeInsets.only(top: 4, bottom: 130),
              itemBuilder: (context, p) => _card(p),
            ),
          ),
        ],
      ),
    );
  }
}
