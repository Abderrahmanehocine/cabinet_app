import 'package:flutter/material.dart';

import 'api/api_client.dart';
import 'l10n.dart';

void snack(BuildContext context, String message, {bool error = false}) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message),
      backgroundColor: error ? Theme.of(context).colorScheme.error : null,
    ),
  );
}

String errText(Object e) => e is ApiException
    ? trGlobal(e.message)
    : trGlobal('Une erreur inattendue est survenue.');

/// Exécute une action API ; affiche l'erreur dans un SnackBar et renvoie false en cas d'échec.
Future<bool> guard(BuildContext context, Future<void> Function() action) async {
  try {
    await action();
    return true;
  } catch (e) {
    if (context.mounted) snack(context, errText(e), error: true);
    return false;
  }
}

String two(int n) => n.toString().padLeft(2, '0');
String ymd(DateTime d) => '${d.year}-${two(d.month)}-${two(d.day)}';
String fmtTod(TimeOfDay t) => '${two(t.hour)}:${two(t.minute)}';
String hhmm(String? t) => (t == null || t.length < 5) ? '' : t.substring(0, 5);

String fmtDate(String? d) {
  if (d == null || d.length < 10) return '';
  final p = d.substring(0, 10).split('-');
  return '${p[2]}/${p[1]}/${p[0]}';
}

Future<DateTime?> pickDate(
  BuildContext context, {
  DateTime? initial,
  DateTime? first,
  DateTime? last,
}) {
  final now = DateTime.now();
  return showDatePicker(
    context: context,
    initialDate: initial ?? now,
    firstDate: first ?? DateTime(now.year, now.month, now.day),
    lastDate: last ?? now.add(const Duration(days: 365)),
  );
}

const statusLabels = {
  'pending': 'En attente',
  'confirmed': 'Confirmé',
  'cancelled': 'Annulé',
  'completed': 'Terminé',
};

class StatusChip extends StatelessWidget {
  const StatusChip(this.status, {super.key});
  final String status;

  Color get _color => switch (status) {
    'pending' => Colors.orange,
    'confirmed' => Colors.green,
    'cancelled' => Colors.grey,
    'completed' => Colors.blue,
    _ => Colors.grey,
  };

  // UI change: small colored dot + label inside a pill.
  @override
  Widget build(BuildContext context) {
    final text = _color.shade700Safe;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: _color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: _color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            context.tr(statusLabels[status] ?? status),
            style: TextStyle(
              color: text,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

extension on Color {
  Color get shade700Safe =>
      HSLColor.fromColor(this).withLightness(0.32).toColor();
}

Widget textField(
  TextEditingController controller,
  String label, {
  String? Function(String?)? validator,
  bool obscure = false,
  TextInputType? keyboard,
  int maxLines = 1,
}) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextFormField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboard,
      maxLines: obscure ? 1 : maxLines,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
    ),
  );
}

String? requiredRule(String? v) =>
    (v == null || v.trim().isEmpty) ? trGlobal('Champ obligatoire') : null;
String? emailRule(String? v) =>
    (v == null || !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v.trim()))
    ? trGlobal('Adresse e-mail invalide')
    : null;
String? passwordRule(String? v) =>
    (v == null || v.length < 8) ? trGlobal('Au moins 8 caractères') : null;

/// Liste chargée depuis l'API avec tirer-pour-actualiser, état vide et erreur.
/// Pour recharger depuis le parent, changer la `key` du widget.
///
/// `divided: false` supprime les traits entre les éléments (utile pour des cartes),
/// `padding` règle l'espace autour de la liste. Les valeurs par défaut gardent
/// l'ancien comportement : les autres écrans ne changent pas.
class ReloadableList extends StatefulWidget {
  const ReloadableList({
    super.key,
    required this.loader,
    required this.itemBuilder,
    this.emptyText = 'Aucun élément.',
    this.divided = true,
    this.padding = const EdgeInsets.only(bottom: 130),
  });

  final Future<List<dynamic>> Function() loader;
  final Widget Function(BuildContext context, Map<String, dynamic> item)
  itemBuilder;
  final String emptyText;
  final bool divided;
  final EdgeInsets padding;

  @override
  State<ReloadableList> createState() => _ReloadableListState();
}

class _ReloadableListState extends State<ReloadableList> {
  late Future<List<dynamic>> _future = widget.loader();

  Future<void> _reload() async {
    setState(() => _future = widget.loader());
    try {
      await _future;
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<dynamic>>(
      future: _future,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snap.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(errText(snap.error!), textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: _reload,
                    child: Text(context.tr('Réessayer')),
                  ),
                ],
              ),
            ),
          );
        }
        final items = snap.data ?? [];
        return RefreshIndicator(
          onRefresh: _reload,
          child: items.isEmpty
              ? ListView(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(48),
                      child: Column(
                        children: [
                          Icon(
                            Icons.inbox_outlined,
                            size: 44,
                            color: Colors.grey.shade400,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            context.tr(widget.emptyText),
                            style: TextStyle(color: Colors.grey.shade600),
                          ),
                        ],
                      ),
                    ),
                  ],
                )
              : ListView.separated(
                  padding: widget.padding,
                  itemCount: items.length,
                  separatorBuilder: (_, _) => widget.divided
                      ? const Divider(height: 1)
                      : const SizedBox.shrink(),
                  itemBuilder: (c, i) => widget.itemBuilder(
                    c,
                    Map<String, dynamic>.from(items[i] as Map),
                  ),
                ),
        );
      },
    );
  }
}
