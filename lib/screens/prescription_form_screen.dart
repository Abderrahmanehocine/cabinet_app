import 'package:flutter/material.dart';

import '../brand.dart';
import '../l10n.dart';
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

  // Logic unchanged.
  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    final ok = await guard(
      context,
      () => api.post(
        '/prescriptions',
        body: {
          'consultation_id': widget.consultationId,
          if (_instructions.text.trim().isNotEmpty)
            'instructions': _instructions.text.trim(),
          'items': [for (final i in _items) i.toJson()],
        },
      ),
    );
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop(true);
    } else {
      setState(() => _busy = false);
    }
  }

  Widget _itemCard(BuildContext context, int n) {
    final it = _items[n];
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 4),
      decoration: BoxDecoration(
        color: brandSurface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: brandLine),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: kMint,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '${n + 1}',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: brandText,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  context.tr('Médicament'),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: brandText,
                  ),
                ),
              ),
              if (_items.length > 1)
                IconButton(
                  tooltip: context.tr('Retirer'),
                  icon: Icon(
                    Icons.delete_outline_rounded,
                    color: Colors.red.shade400,
                  ),
                  onPressed: () => setState(() => _items.removeAt(n).dispose()),
                ),
            ],
          ),
          const SizedBox(height: 12),
          brandField(
            it.name,
            context.tr('Nom du médicament'),
            icon: Icons.medication_outlined,
            validator: requiredRule,
          ),
          brandField(
            it.dosage,
            context.tr('Dosage (ex. 1 g)'),
            icon: Icons.vaccines_outlined,
          ),
          brandField(
            it.frequency,
            context.tr('Fréquence (ex. 3 fois par jour)'),
            icon: Icons.schedule_rounded,
          ),
          brandField(
            it.duration,
            context.tr('Durée (ex. 5 jours)'),
            icon: Icons.event_repeat_outlined,
          ),
          brandField(
            it.quantity,
            context.tr('Quantité'),
            icon: Icons.tag_rounded,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: brandPaper,
      appBar: AppBar(
        backgroundColor: brandPaper,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        foregroundColor: brandText,
        title: Text(
          context.tr('Nouvelle prescription'),
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Form(
              key: _form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  brandSection(context.tr('Instructions')),
                  brandField(
                    _instructions,
                    context.tr('Instructions générales (facultatif)'),
                    maxLines: 3,
                  ),
                  brandSection(context.tr('Médicaments')),
                  for (var n = 0; n < _items.length; n++) _itemCard(context, n),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                      foregroundColor: kTeal,
                      backgroundColor: brandSurface,
                      side: const BorderSide(color: kTeal, width: 1.2),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    onPressed: () =>
                        setState(() => _items.add(_ItemControllers())),
                    icon: const Icon(Icons.add_rounded),
                    label: Text(context.tr('Ajouter un médicament')),
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    style: brandButton,
                    onPressed: _busy ? null : _submit,
                    child: _busy
                        ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          )
                        : Text(context.tr('Enregistrer la prescription')),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
