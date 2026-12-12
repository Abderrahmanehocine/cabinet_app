import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state.dart';
import '../ui.dart';
import 'register_screen.dart';

// Palette (local to this screen)
const _ink = Color(0xFF0A3F40); // deep teal, header
const _teal = Color(0xFF0F766E); // primary action
const _mint = Color(0xFF8FE3C8); // heartbeat line
const _paper = Color(0xFFF3F7F6); // sheet background
const _line = Color(0xFFD5E2DF); // borders

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  bool _hidePassword = true; // UI only

  // The heartbeat line draws itself once when the screen opens.
  late final AnimationController _beat = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.of(context).disableAnimations) {
      _beat.value = 1;
    } else {
      _beat.forward();
    }
  }

  @override
  void dispose() {
    _beat.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  // Logic unchanged.
  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    await guard(context, () => auth.login(_email.text.trim(), _password.text));
    if (mounted) setState(() => _busy = false);
  }

  InputDecoration _decoration(String label, IconData icon, {Widget? suffix}) {
    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: color, width: width),
        );
    return InputDecoration(
      labelText: label,
      floatingLabelStyle: const TextStyle(
        color: _teal,
        fontWeight: FontWeight.w600,
      ),
      prefixIcon: Icon(icon, size: 21, color: _teal),
      suffixIcon: suffix,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      border: border(_line),
      enabledBorder: border(_line),
      focusedBorder: border(_teal, 1.8),
      errorBorder: border(Colors.red.shade400),
      focusedErrorBorder: border(Colors.red.shade400, 1.8),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: _ink,
        body: LayoutBuilder(
          builder: (context, viewport) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: viewport.maxHeight),
              child: IntrinsicHeight(
                child: Column(
                  children: [
                    _header(theme),
                    Expanded(child: _sheet(theme)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _header(ThemeData theme) {
    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(28, 20, 28, 0),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: _mint,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.add_rounded, size: 28, color: _ink),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Cabinet Médical',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          // Heartbeat line, full width
          SizedBox(
            height: 130,
            width: double.infinity,
            child: AnimatedBuilder(
              animation: _beat,
              builder: (context, _) => CustomPaint(
                painter: _HeartbeatPainter(
                  Curves.easeInOutCubic.transform(_beat.value),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(28, 0, 28, 44),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Content de vous\nrevoir.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 34,
                    height: 1.1,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -1,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Connectez-vous à votre espace.',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: Colors.white.withValues(alpha: 0.75),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sheet(ThemeData theme) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: _paper,
        borderRadius: BorderRadius.vertical(top: Radius.circular(36)),
      ),
      child: SafeArea(
        top: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(28, 36, 28, 24),
              child: Form(
                key: _form,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: _email,
                      validator: emailRule,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.username],
                      decoration: _decoration(
                        'Adresse e-mail',
                        Icons.mail_outline_rounded,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _password,
                      validator: requiredRule,
                      obscureText: _hidePassword,
                      textInputAction: TextInputAction.done,
                      autofillHints: const [AutofillHints.password],
                      onFieldSubmitted: (_) {
                        if (!_busy) _submit();
                      },
                      decoration: _decoration(
                        'Mot de passe',
                        Icons.lock_outline_rounded,
                        suffix: IconButton(
                          tooltip: _hidePassword ? 'Afficher' : 'Masquer',
                          icon: Icon(
                            _hidePassword
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                            color: Colors.grey.shade600,
                          ),
                          onPressed: () =>
                              setState(() => _hidePassword = !_hidePassword),
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),
                    SizedBox(
                      height: 56,
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: _teal,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          textStyle: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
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
                            : const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text('Se connecter'),
                                  SizedBox(width: 8),
                                  Icon(Icons.arrow_forward_rounded, size: 20),
                                ],
                              ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        const Expanded(child: Divider(color: _line)),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Text(
                            'Nouveau patient ?',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ),
                        const Expanded(child: Divider(color: _line)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 54,
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: _ink,
                          backgroundColor: Colors.white,
                          side: const BorderSide(color: _line),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          textStyle: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const RegisterScreen(),
                          ),
                        ),
                        icon: const Icon(
                          Icons.person_add_alt_1_rounded,
                          size: 20,
                        ),
                        label: const Text('Créer un compte patient'),
                      ),
                    ),
                    if (kDebugMode) ...[
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: _line),
                        ),
                        child: Text(
                          'Démo : admin@cabinet.test, karim@cabinet.test, amine@cabinet.test\nMot de passe : password123',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// ECG-style line that draws itself from left to right.
class _HeartbeatPainter extends CustomPainter {
  _HeartbeatPainter(this.progress);
  final double progress;

  Path _path(Size s) {
    final u = s.width / 22;
    final y = s.height * 0.5;
    final a = s.height * 0.42;
    final p = Path()..moveTo(0, y);
    for (final x0 in [2.0, 8.5, 15.0]) {
      final x = x0 * u;
      p
        ..lineTo(x, y)
        ..quadraticBezierTo(x + 0.6 * u, y - 0.25 * a, x + 1.2 * u, y) // P
        ..lineTo(x + 1.8 * u, y)
        ..lineTo(x + 2.1 * u, y + 0.2 * a) // Q
        ..lineTo(x + 2.6 * u, y - a) // R
        ..lineTo(x + 3.1 * u, y + 0.5 * a) // S
        ..lineTo(x + 3.4 * u, y)
        ..lineTo(x + 4.0 * u, y)
        ..quadraticBezierTo(x + 4.9 * u, y - 0.4 * a, x + 5.8 * u, y); // T
    }
    p.lineTo(s.width, y);
    return p;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final full = _path(size);
    final metric = full.computeMetrics().first;
    final drawn = metric.extractPath(0, metric.length * progress);
    final rect = Offset.zero & size;

    // faint ghost of the whole line
    canvas.drawPath(
      full,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeJoin = StrokeJoin.round
        ..color = Colors.white.withValues(alpha: 0.08),
    );

    // soft glow + line, fading in from the left edge
    final shader = ui.Gradient.linear(
      rect.centerLeft,
      rect.centerRight,
      [_mint.withValues(alpha: 0.0), _mint, _mint],
      [0.0, 0.35, 1.0],
    );
    canvas.drawPath(
      drawn,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 9
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round
        ..shader = shader
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8)
        ..color = Colors.white.withValues(alpha: 0.35),
    );
    canvas.drawPath(
      drawn,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round
        ..shader = shader,
    );

    // leading dot while drawing
    if (progress > 0 && progress < 1) {
      final tangent = metric.getTangentForOffset(metric.length * progress);
      if (tangent != null) {
        canvas.drawCircle(
          tangent.position,
          9,
          Paint()..color = _mint.withValues(alpha: 0.3),
        );
        canvas.drawCircle(tangent.position, 4.5, Paint()..color = Colors.white);
      }
    }
  }

  @override
  bool shouldRepaint(_HeartbeatPainter old) => old.progress != progress;
}
