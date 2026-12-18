import 'package:flutter/material.dart';

import '../brand.dart';

class DashboardHero extends StatefulWidget {
  const DashboardHero({
    super.key,
    required this.dateText,
    required this.greeting,
    required this.todayCount,
    required this.todayLabel,
  });

  final String dateText; // ex: "vendredi 18 décembre" (déjà traduit)
  final String greeting; // ex: "Salut, mahdi" (déjà traduit, sans emoji)
  final int todayCount;
  final String todayLabel; // ex: "Aujourd'hui"

  @override
  State<DashboardHero> createState() => _DashboardHeroState();
}

class _DashboardHeroState extends State<DashboardHero>
    with SingleTickerProviderStateMixin {
  static const _beats = 3;
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3600),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  // Lub-dub: two quick bumps right after each R peak.
  double _pulse(double t) {
    final phase = ((t * _beats) - 0.48) % 1.0;
    double bump(double c, double w) {
      final d = (phase - c).abs();
      return d > w ? 0 : (1 - d / w);
    }

    return bump(0.02, 0.10) + 0.55 * bump(0.20, 0.10);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [kInk, kTeal],
        ),
        boxShadow: [
          BoxShadow(
            color: kInk.withValues(alpha: 0.22),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // ECG trace along the bottom
          Positioned(
            left: 0,
            right: 0,
            bottom: 14,
            height: 56,
            child: RepaintBoundary(
              child: AnimatedBuilder(
                animation: _c,
                builder: (_, _) =>
                    CustomPaint(painter: _EcgPainter(_c.value, _beats)),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 20, 22, 70),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.18),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.calendar_today_rounded,
                              size: 14,
                              color: kMint,
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                widget.dateText,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    AnimatedBuilder(
                      animation: _c,
                      builder: (_, child) => Transform.scale(
                        scale: 1 + 0.16 * _pulse(_c.value),
                        child: child,
                      ),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.12),
                        ),
                        child: const Icon(
                          Icons.favorite_rounded,
                          size: 20,
                          color: kMint,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Text(
                  widget.greeting,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${widget.todayCount}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 52,
                        fontWeight: FontWeight.w800,
                        height: 1,
                        letterSpacing: -1.5,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Flexible(
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Text(
                          widget.todayLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.85),
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EcgPainter extends CustomPainter {
  _EcgPainter(this.t, this.beats);
  final double t;
  final int beats;

  Path _path(Size s) {
    final p = Path();
    final bw = s.width / beats;
    final mid = s.height * 0.55;
    final h = s.height;
    p.moveTo(0, mid);
    for (var i = 0; i < beats; i++) {
      final x = i * bw;
      p
        ..lineTo(x + bw * 0.30, mid)
        ..lineTo(x + bw * 0.36, mid - h * 0.10) // P
        ..lineTo(x + bw * 0.41, mid)
        ..lineTo(x + bw * 0.44, mid + h * 0.12) // Q
        ..lineTo(x + bw * 0.48, mid - h * 0.52) // R
        ..lineTo(x + bw * 0.53, mid + h * 0.22) // S
        ..lineTo(x + bw * 0.58, mid)
        ..lineTo(x + bw * 0.70, mid)
        ..lineTo(x + bw * 0.76, mid - h * 0.14) // T
        ..lineTo(x + bw * 0.83, mid)
        ..lineTo(x + bw, mid);
    }
    return p;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final path = _path(size);
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeJoin = StrokeJoin.round
      ..color = Colors.white.withValues(alpha: 0.14);
    canvas.drawPath(path, base);

    final head = size.width * t;
    final tail = size.width * 0.38;
    final rect = Rect.fromLTRB(head - tail, 0, head, size.height);
    final glow = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..shader = LinearGradient(colors: [kMint.withValues(alpha: 0), kMint])
          .createShader(rect);
    canvas.save();
    canvas.clipRect(rect);
    canvas.drawPath(path, glow);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_EcgPainter old) => old.t != t;
}
