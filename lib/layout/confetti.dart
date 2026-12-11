import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

const _defaultColors = [
  Color(0xFFFFC107),
  Color(0xFFFF5252),
  Color(0xFF40C4FF),
  Color(0xFF69F0AE),
  Color(0xFFE040FB),
  Color(0xFFFF9100),
];

/// Fires a short burst of confetti over the screen, without blocking taps.
///
/// With [origin] (global coordinates, e.g. the center of a tapped button) the
/// pieces pop out from that point. Without it, they rain from the top.
/// Does nothing if the user has asked the system to reduce motion.
void showConfetti(
  BuildContext context, {
  Offset? origin,
  List<Color>? colors,
  int count = 36,
}) {
  if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) return;
  final overlay = Overlay.maybeOf(context, rootOverlay: true);
  if (overlay == null) return;
  final box = overlay.context.findRenderObject() as RenderBox?;
  final local = origin != null && box != null
      ? box.globalToLocal(origin)
      : null;

  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (_) => _ConfettiLayer(
      origin: local,
      colors: colors ?? _defaultColors,
      count: count,
      onDone: () => entry.remove(),
    ),
  );
  overlay.insert(entry);
}

class _Piece {
  _Piece(this.start, this.velocity, this.color, this.spin, this.size);
  final Offset start; // For showers, x is a fraction of the width.
  final Offset velocity; // px/s
  final Color color;
  final double spin; // rad/s
  final Size size;
}

class _ConfettiLayer extends StatefulWidget {
  const _ConfettiLayer({
    required this.origin,
    required this.colors,
    required this.count,
    required this.onDone,
  });

  final Offset? origin;
  final List<Color> colors;
  final int count;
  final VoidCallback onDone;

  @override
  State<_ConfettiLayer> createState() => _ConfettiLayerState();
}

class _ConfettiLayerState extends State<_ConfettiLayer>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: widget.origin == null ? 2600 : 1400),
  );
  late final List<_Piece> _pieces;

  @override
  void initState() {
    super.initState();
    final rnd = math.Random();
    _pieces = [
      for (var i = 0; i < widget.count; i++)
        if (widget.origin != null)
          // Burst: fan out mostly upward from the origin.
          _Piece(
            Offset.zero,
            Offset.fromDirection(
              -math.pi / 2 + (rnd.nextDouble() - 0.5) * math.pi * 1.4,
              250 + rnd.nextDouble() * 450,
            ),
            widget.colors[i % widget.colors.length],
            (rnd.nextDouble() - 0.5) * 16,
            Size(5 + rnd.nextDouble() * 4, 8 + rnd.nextDouble() * 6),
          )
        else
          // Shower: start above the screen at random positions.
          _Piece(
            Offset(rnd.nextDouble(), -20 - rnd.nextDouble() * 200),
            Offset((rnd.nextDouble() - 0.5) * 160, 80 + rnd.nextDouble() * 220),
            widget.colors[i % widget.colors.length],
            (rnd.nextDouble() - 0.5) * 12,
            Size(6 + rnd.nextDouble() * 4, 10 + rnd.nextDouble() * 6),
          ),
    ];
    _controller.forward().whenComplete(widget.onDone);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: IgnorePointer(
        child: CustomPaint(
          painter: _ConfettiPainter(
            animation: _controller,
            pieces: _pieces,
            origin: widget.origin,
            seconds: _controller.duration!.inMilliseconds / 1000,
          ),
        ),
      ),
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter({
    required this.animation,
    required this.pieces,
    required this.origin,
    required this.seconds,
  }) : super(repaint: animation);

  final Animation<double> animation;
  final List<_Piece> pieces;
  final Offset? origin;
  final double seconds;

  static const _gravity = 900.0;

  @override
  void paint(Canvas canvas, Size size) {
    final progress = animation.value;
    final t = progress * seconds;
    final fade = progress < 0.7 ? 1.0 : 1 - (progress - 0.7) / 0.3;
    final paint = Paint();
    for (final p in pieces) {
      final start = origin ?? Offset(p.start.dx * size.width, p.start.dy);
      final g = origin == null ? _gravity * 0.25 : _gravity;
      final pos = start + p.velocity * t + Offset(0, 0.5 * g * t * t);
      paint.color = p.color.withValues(alpha: p.color.a * fade);
      canvas
        ..save()
        ..translate(pos.dx, pos.dy)
        ..rotate(p.spin * t)
        ..drawRect(
          Rect.fromCenter(
            center: Offset.zero,
            width: p.size.width,
            height: p.size.height,
          ),
          paint,
        )
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => false;
}
