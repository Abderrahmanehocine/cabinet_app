import 'package:flutter/material.dart';

import '../state.dart';
import '../ui.dart';

class _ItemControllers {
  final name = TextEditingController();
  final dosage = TextEditingController();
  final frequency = TextEditingController();
  final duration = TextEditingController();
  final quantity = TextEditingController();

  void dispose() {
    for (final c in [name, dosage, frequency, duration, quantity]) {
      c.dispose();
    }
  }

  Map<String, dynamic> toJson() => {
        'medication_name': name.text.trim(),
        'dosage': dosage.text.trim().isEmpty ? null : dosage.text.trim(),
        'frequency': frequency.text.trim().isEmpty ? null : frequency.text.trim(),
        'duration': duration.text.trim().isEmpty ? null : duration.text.trim(),
        'quantity': quantity.text.trim().isEmpty ? null : quantity.text.trim(),
      };
}

class PrescriptionFormScreen extends StatefulWidget {
  const PrescriptionFormScreen({super.key, required this.consultationId});
  final int consultationId;

  @override
  State<PrescriptionFormScreen> createState() => _PrescriptionFormScreenState();
}

class _PrescriptionFormScreenState extends State<PrescriptionFormScreen> {
  final _form = GlobalKey<FormState>();
  final _instructions = TextEditingController();
  final List<_ItemControllers> _items = [_ItemControllers()];
  bool _busy = false;

  @override
  void dispose() {
    _instructions.dispose();
    for (final i in _items) {
      i.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    final ok = await guard(context, () => api.post('/prescriptions', body: {
          'consultation_id': widget.consultationId,
          if (_instructions.text.trim().isNotEmpty) 'instructions': _instructions.text.trim(),
          'items': [for (final i in _items) i.toJson()],
        }));
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop(true);
    } else {
      setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nouvelle prescription')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Form(
              key: _form,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                textField(_instructions, 'Instructions générales (facultatif)', maxLines: 3),
                for (var n = 0; n < _items.length; n++)
                  Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(children: [
                        Row(children: [
                          Expanded(child: Text('Médicament ${n + 1}', style: Theme.of(context).textTheme.titleSmall)),
                          if (_items.length > 1)
                            IconButton(
                              tooltip: 'Retirer',
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () => setState(() => _items.removeAt(n).dispose()),
                            ),
                        ]),
                        textField(_items[n].name, 'Nom du médicament', validator: requiredRule),
                        textField(_items[n].dosage, 'Dosage (ex. 1 g)'),
                        textField(_items[n].frequency, 'Fréquence (ex. 3 fois par jour)'),
                        textField(_items[n].duration, 'Durée (ex. 5 jours)'),
                        textField(_items[n].quantity, 'Quantité'),
                      ]),
                    ),
                  ),
                OutlinedButton.icon(
                  onPressed: () => setState(() => _items.add(_ItemControllers())),
                  icon: const Icon(Icons.add),
                  label: const Text('Ajouter un médicament'),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(onPressed: _busy ? null : _submit, child: const Text('Enregistrer la prescription')),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
