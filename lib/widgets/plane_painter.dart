import 'package:flutter/material.dart';

enum PlaneStyle { commercial, concorde, fighter, propeller, shuttle }

/// Draws a plane using Canvas — no emoji, no assets needed.
class PlanePainter extends CustomPainter {
  final PlaneStyle style;
  final Color color;
  final Color glowColor;

  PlanePainter({
    required this.style,
    this.color = Colors.white,
    this.glowColor = const Color(0xFF00D4FF),
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    canvas.translate(cx, cy);

    switch (style) {
      case PlaneStyle.commercial: _drawCommercial(canvas, size); break;
      case PlaneStyle.concorde:   _drawConcorde(canvas, size);   break;
      case PlaneStyle.fighter:    _drawFighter(canvas, size);    break;
      case PlaneStyle.propeller:  _drawPropeller(canvas, size);  break;
      case PlaneStyle.shuttle:    _drawShuttle(canvas, size);    break;
    }
  }

  Paint get _bodyPaint => Paint()
    ..color = color
    ..style = PaintingStyle.fill;

  Paint get _glowPaint => Paint()
    ..color = glowColor.withOpacity(0.3)
    ..style = PaintingStyle.fill
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);

  Paint get _outlinePaint => Paint()
    ..color = glowColor.withOpacity(0.6)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 0.5;

  // ── COMMERCIAL BOEING ─────────────────────────────────────────────────────
  void _drawCommercial(Canvas canvas, Size size) {
    final s = size.width / 40;

    // Glow
    canvas.drawOval(Rect.fromCenter(center: Offset(0, 0), width: s*20, height: s*8), _glowPaint);

    // Fuselage
    final fuse = Path()
      ..moveTo(0, -s * 14)         // nose
      ..cubicTo(s*2, -s*10, s*2, s*6, s*1.5, s*10)  // right side
      ..lineTo(-s*1.5, s*10)       // tail base
      ..cubicTo(-s*2, s*6, -s*2, -s*10, 0, -s*14);
    canvas.drawPath(fuse, _glowPaint);
    canvas.drawPath(fuse, _bodyPaint);
    canvas.drawPath(fuse, _outlinePaint);

    // Left main wing
    final lwing = Path()
      ..moveTo(-s*1.5, -s*2)
      ..lineTo(-s*12, s*5)
      ..lineTo(-s*10, s*7)
      ..lineTo(-s*1.5, s*3);
    canvas.drawPath(lwing, _glowPaint);
    canvas.drawPath(lwing, _bodyPaint);
    canvas.drawPath(lwing, _outlinePaint);

    // Right main wing
    final rwing = Path()
      ..moveTo(s*1.5, -s*2)
      ..lineTo(s*12, s*5)
      ..lineTo(s*10, s*7)
      ..lineTo(s*1.5, s*3);
    canvas.drawPath(rwing, _glowPaint);
    canvas.drawPath(rwing, _bodyPaint);
    canvas.drawPath(rwing, _outlinePaint);

    // Tail fin
    final tail = Path()
      ..moveTo(0, s*6)
      ..lineTo(-s*4, s*10)
      ..lineTo(s*4, s*10);
    canvas.drawPath(tail, _glowPaint);
    canvas.drawPath(tail, _bodyPaint);

    // Horizontal stabilizers
    final lStab = Path()
      ..moveTo(-s*1.5, s*8)
      ..lineTo(-s*6, s*10)
      ..lineTo(-s*5, s*11)
      ..lineTo(-s*1.5, s*10);
    canvas.drawPath(lStab, _bodyPaint);

    final rStab = Path()
      ..moveTo(s*1.5, s*8)
      ..lineTo(s*6, s*10)
      ..lineTo(s*5, s*11)
      ..lineTo(s*1.5, s*10);
    canvas.drawPath(rStab, _bodyPaint);

    // Windows strip
    final windowPaint = Paint()..color = glowColor.withOpacity(0.5)..strokeWidth = s * 0.4..style = PaintingStyle.stroke;
    canvas.drawLine(Offset(-s*0.8, -s*8), Offset(-s*0.8, s*2), windowPaint);
    canvas.drawLine(Offset(s*0.8, -s*8), Offset(s*0.8, s*2), windowPaint);

    // Engine pods under wings
    _drawEngine(canvas, -s*7, s*4, s, false);
    _drawEngine(canvas, s*7, s*4, s, true);
  }

  void _drawEngine(Canvas canvas, double x, double y, double s, bool flip) {
    final eng = Paint()..color = color.withOpacity(0.8)..style = PaintingStyle.fill;
    canvas.drawOval(Rect.fromCenter(center: Offset(x, y), width: s*2, height: s*4), eng);
  }

  // ── CONCORDE ─────────────────────────────────────────────────────────────
  void _drawConcorde(Canvas canvas, Size size) {
    final s = size.width / 40;

    canvas.drawOval(Rect.fromCenter(center: Offset(0, 0), width: s*8, height: s*30), _glowPaint);

    // Long slender fuselage
    final fuse = Path()
      ..moveTo(0, -s * 18)          // very pointy nose
      ..cubicTo(s*1, -s*14, s*1.5, s*8, s*1, s*14)
      ..lineTo(-s*1, s*14)
      ..cubicTo(-s*1.5, s*8, -s*1, -s*14, 0, -s*18);
    canvas.drawPath(fuse, _glowPaint);
    canvas.drawPath(fuse, _bodyPaint);
    canvas.drawPath(fuse, _outlinePaint);

    // Delta wings (huge, sweep back)
    final lwing = Path()
      ..moveTo(-s*1.5, -s*4)
      ..lineTo(-s*14, s*12)
      ..lineTo(-s*8, s*14)
      ..lineTo(-s*1.5, s*6);
    canvas.drawPath(lwing, _glowPaint);
    canvas.drawPath(lwing, _bodyPaint);
    canvas.drawPath(lwing, _outlinePaint);

    final rwing = Path()
      ..moveTo(s*1.5, -s*4)
      ..lineTo(s*14, s*12)
      ..lineTo(s*8, s*14)
      ..lineTo(s*1.5, s*6);
    canvas.drawPath(rwing, _glowPaint);
    canvas.drawPath(rwing, _bodyPaint);
    canvas.drawPath(rwing, _outlinePaint);

    // Tail fin
    final tail = Path()
      ..moveTo(0, s*10)
      ..lineTo(-s*2.5, s*14)
      ..lineTo(s*2.5, s*14);
    canvas.drawPath(tail, _bodyPaint);

    // Droop nose stripe
    final nosePaint = Paint()..color = glowColor..strokeWidth = s*0.3..style = PaintingStyle.stroke;
    canvas.drawLine(Offset(0, -s*18), Offset(0, -s*10), nosePaint);
  }

  // ── FIGHTER JET ──────────────────────────────────────────────────────────
  void _drawFighter(Canvas canvas, Size size) {
    final s = size.width / 40;

    canvas.drawOval(Rect.fromCenter(center: Offset(0, 0), width: s*10, height: s*24), _glowPaint);

    // Fuselage - angular
    final fuse = Path()
      ..moveTo(0, -s*16)
      ..lineTo(s*1.5, -s*10)
      ..lineTo(s*2, s*4)
      ..lineTo(s*1, s*14)
      ..lineTo(-s*1, s*14)
      ..lineTo(-s*2, s*4)
      ..lineTo(-s*1.5, -s*10)
      ..close();
    canvas.drawPath(fuse, _glowPaint);
    canvas.drawPath(fuse, _bodyPaint);
    canvas.drawPath(fuse, _outlinePaint);

    // Swept delta wings (mid-body)
    final lwing = Path()
      ..moveTo(-s*2, -s*4)
      ..lineTo(-s*13, s*8)
      ..lineTo(-s*10, s*10)
      ..lineTo(-s*2, s*2);
    canvas.drawPath(lwing, _glowPaint);
    canvas.drawPath(lwing, _bodyPaint);
    canvas.drawPath(lwing, _outlinePaint);

    final rwing = Path()
      ..moveTo(s*2, -s*4)
      ..lineTo(s*13, s*8)
      ..lineTo(s*10, s*10)
      ..lineTo(s*2, s*2);
    canvas.drawPath(rwing, _glowPaint);
    canvas.drawPath(rwing, _bodyPaint);
    canvas.drawPath(rwing, _outlinePaint);

    // Canards (front small fins)
    final lcan = Path()
      ..moveTo(-s*2, -s*8)
      ..lineTo(-s*6, -s*4)
      ..lineTo(-s*5, -s*3)
      ..lineTo(-s*2, -s*6);
    canvas.drawPath(lcan, _bodyPaint);

    final rcan = Path()
      ..moveTo(s*2, -s*8)
      ..lineTo(s*6, -s*4)
      ..lineTo(s*5, -s*3)
      ..lineTo(s*2, -s*6);
    canvas.drawPath(rcan, _bodyPaint);

    // Twin tail fins
    final ltail = Path()
      ..moveTo(-s*1.5, s*8)
      ..lineTo(-s*4, s*14)
      ..lineTo(-s*1.5, s*14);
    canvas.drawPath(ltail, _bodyPaint);
    canvas.drawPath(ltail, _outlinePaint);

    final rtail = Path()
      ..moveTo(s*1.5, s*8)
      ..lineTo(s*4, s*14)
      ..lineTo(s*1.5, s*14);
    canvas.drawPath(rtail, _bodyPaint);
    canvas.drawPath(rtail, _outlinePaint);

    // Cockpit canopy
    final cockpit = Paint()..color = glowColor.withOpacity(0.5)..style = PaintingStyle.fill;
    canvas.drawOval(Rect.fromCenter(center: Offset(0, -s*10), width: s*2, height: s*4), cockpit);

    // Afterburner glow at tail
    final burnPaint = Paint()
      ..color = const Color(0xFFFF6600).withOpacity(0.7)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    canvas.drawOval(Rect.fromCenter(center: Offset(0, s*15), width: s*2, height: s*3), burnPaint);
  }

  // ── PROPELLER PLANE ───────────────────────────────────────────────────────
  void _drawPropeller(Canvas canvas, Size size) {
    final s = size.width / 40;

    canvas.drawOval(Rect.fromCenter(center: Offset(0, 0), width: s*18, height: s*22), _glowPaint);

    // Fuselage - rounder
    final fuse = Path()
      ..moveTo(0, -s*12)
      ..cubicTo(s*2.5, -s*8, s*2.5, s*6, s*2, s*10)
      ..lineTo(-s*2, s*10)
      ..cubicTo(-s*2.5, s*6, -s*2.5, -s*8, 0, -s*12);
    canvas.drawPath(fuse, _glowPaint);
    canvas.drawPath(fuse, _bodyPaint);
    canvas.drawPath(fuse, _outlinePaint);

    // Wide elliptical wings
    final lwing = Path()
      ..moveTo(-s*2, -s*2)
      ..lineTo(-s*13, s*2)
      ..lineTo(-s*12, s*5)
      ..lineTo(-s*2, s*4);
    canvas.drawPath(lwing, _glowPaint);
    canvas.drawPath(lwing, _bodyPaint);
    canvas.drawPath(lwing, _outlinePaint);

    final rwing = Path()
      ..moveTo(s*2, -s*2)
      ..lineTo(s*13, s*2)
      ..lineTo(s*12, s*5)
      ..lineTo(s*2, s*4);
    canvas.drawPath(rwing, _glowPaint);
    canvas.drawPath(rwing, _bodyPaint);
    canvas.drawPath(rwing, _outlinePaint);

    // Tail
    final tail = Path()
      ..moveTo(0, s*7)
      ..lineTo(-s*3, s*10)
      ..lineTo(s*3, s*10);
    canvas.drawPath(tail, _bodyPaint);

    final lStab = Path()
      ..moveTo(-s*2, s*9)
      ..lineTo(-s*6, s*11)
      ..lineTo(-s*5, s*12)
      ..lineTo(-s*2, s*11);
    canvas.drawPath(lStab, _bodyPaint);

    final rStab = Path()
      ..moveTo(s*2, s*9)
      ..lineTo(s*6, s*11)
      ..lineTo(s*5, s*12)
      ..lineTo(s*2, s*11);
    canvas.drawPath(rStab, _bodyPaint);

    // Propeller (rotated)
    final propPaint = Paint()..color = glowColor.withOpacity(0.8)..strokeWidth = s*0.8..style = PaintingStyle.stroke..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(-s*6, -s*13), Offset(s*6, -s*13), propPaint);
    canvas.drawLine(Offset(0, -s*11), Offset(0, -s*15), propPaint);

    // Hub
    canvas.drawCircle(Offset(0, -s*13), s*1.2, _bodyPaint);
    canvas.drawCircle(Offset(0, -s*13), s*0.6, Paint()..color = glowColor..style = PaintingStyle.fill);
  }

  // ── SPACE SHUTTLE ────────────────────────────────────────────────────────
  void _drawShuttle(Canvas canvas, Size size) {
    final s = size.width / 40;

    canvas.drawOval(Rect.fromCenter(center: Offset(0, 0), width: s*16, height: s*30), _glowPaint);

    // Orbiter fuselage - blunt nose
    final fuse = Path()
      ..moveTo(0, -s*14)
      ..cubicTo(s*3, -s*10, s*3, s*4, s*2, s*12)
      ..lineTo(-s*2, s*12)
      ..cubicTo(-s*3, s*4, -s*3, -s*10, 0, -s*14);
    canvas.drawPath(fuse, _glowPaint);
    canvas.drawPath(fuse, _bodyPaint);
    canvas.drawPath(fuse, _outlinePaint);

    // Swept delta wings
    final lwing = Path()
      ..moveTo(-s*2, s*2)
      ..lineTo(-s*12, s*12)
      ..lineTo(-s*6, s*14)
      ..lineTo(-s*2, s*8);
    canvas.drawPath(lwing, _glowPaint);
    canvas.drawPath(lwing, _bodyPaint);
    canvas.drawPath(lwing, _outlinePaint);

    final rwing = Path()
      ..moveTo(s*2, s*2)
      ..lineTo(s*12, s*12)
      ..lineTo(s*6, s*14)
      ..lineTo(s*2, s*8);
    canvas.drawPath(rwing, _glowPaint);
    canvas.drawPath(rwing, _bodyPaint);
    canvas.drawPath(rwing, _outlinePaint);

    // Vertical tail
    final vtail = Path()
      ..moveTo(s*0.5, s*4)
      ..lineTo(s*3, s*12)
      ..lineTo(s*0.5, s*12);
    canvas.drawPath(vtail, _bodyPaint);
    canvas.drawPath(vtail, _outlinePaint);

    // Payload bay line
    final bayPaint = Paint()..color = glowColor.withOpacity(0.3)..strokeWidth = s*0.4..style = PaintingStyle.stroke;
    canvas.drawLine(Offset(-s*2, -s*8), Offset(-s*2, s*4), bayPaint);
    canvas.drawLine(Offset(s*2, -s*8), Offset(s*2, s*4), bayPaint);

    // Main engines glow
    final engGlow = Paint()
      ..color = const Color(0xFF0088FF).withOpacity(0.8)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);
    canvas.drawOval(Rect.fromCenter(center: Offset(-s*1.5, s*13), width: s*2, height: s*3), engGlow);
    canvas.drawOval(Rect.fromCenter(center: Offset(s*1.5, s*13), width: s*2, height: s*3), engGlow);
    canvas.drawOval(Rect.fromCenter(center: Offset(0, s*14), width: s*2, height: s*3), engGlow);

    // Cockpit windows
    final winPaint = Paint()..color = glowColor.withOpacity(0.4)..style = PaintingStyle.fill;
    canvas.drawOval(Rect.fromCenter(center: Offset(-s*0.7, -s*11), width: s*1.2, height: s*1.5), winPaint);
    canvas.drawOval(Rect.fromCenter(center: Offset(s*0.7, -s*11), width: s*1.2, height: s*1.5), winPaint);
  }

  @override
  bool shouldRepaint(PlanePainter old) =>
      old.style != style || old.color != color || old.glowColor != glowColor;
}

class PlaneWidget extends StatelessWidget {
  final PlaneStyle style;
  final double rotation;
  final double size;
  final Color color;
  final Color glowColor;

  const PlaneWidget({
    super.key,
    required this.style,
    required this.rotation,
    this.size = 40,
    this.color = Colors.white,
    this.glowColor = const Color(0xFF00D4FF),
  });

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: rotation,
      child: CustomPaint(
        size: Size(size, size),
        painter: PlanePainter(style: style, color: color, glowColor: glowColor),
      ),
    );
  }
}
