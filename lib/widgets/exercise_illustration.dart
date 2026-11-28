import 'package:flutter/material.dart';

class ExerciseIllustration extends StatelessWidget {
  final String techniqueId;
  final double height;
  const ExerciseIllustration({super.key, required this.techniqueId, this.height = 180});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFF15151C),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white10),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: CustomPaint(
          painter: _IllustrationPainter(techniqueId),
          child: const Center(),
        ),
      ),
    );
  }
}

class _IllustrationPainter extends CustomPainter {
  final String id;
  _IllustrationPainter(this.id);

  @override
  void paint(Canvas canvas, Size size) {
    final paintBody = Paint()
      ..color = const Color(0xFFE53935)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final paintHead = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final paintAccent = Paint()
      ..color = const Color(0xFFFFB300)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;

    final center = Offset(size.width / 2, size.height / 2);

    // Grid / ring floor background
    final floorPaint = Paint()
      ..color = Colors.white10
      ..strokeWidth = 1;
    canvas.drawLine(Offset(20, size.height - 25), Offset(size.width - 20, size.height - 25), floorPaint);

    switch (id) {
      case 'stance':
        // Fighter Stance
        canvas.drawCircle(center + const Offset(-10, -35), 11, paintHead);
        // Torso & legs
        canvas.drawLine(center + const Offset(-10, -24), center + const Offset(10, 15), paintBody);
        canvas.drawLine(center + const Offset(10, 15), center + const Offset(30, 50), paintBody);
        canvas.drawLine(center + const Offset(10, 15), center + const Offset(-20, 50), paintBody);
        // Hands up guard
        canvas.drawLine(center + const Offset(-10, -20), center + const Offset(-25, -20), paintBody);
        canvas.drawLine(center + const Offset(10, -20), center + const Offset(-5, -30), paintBody);
        // Action line
        canvas.drawLine(center + const Offset(35, 10), center + const Offset(50, 10), paintAccent);
        break;

      case 'jab':
        // Jab punch
        canvas.drawCircle(center + const Offset(-20, -35), 11, paintHead);
        canvas.drawLine(center + const Offset(-20, -24), center + const Offset(0, 15), paintBody);
        canvas.drawLine(center + const Offset(0, 15), center + const Offset(20, 50), paintBody);
        canvas.drawLine(center + const Offset(0, 15), center + const Offset(-25, 50), paintBody);
        // Punching straight out
        canvas.drawLine(center + const Offset(-15, -20), center + const Offset(45, -20), paintBody);
        canvas.drawCircle(center + const Offset(48, -20), 5, paintHead);
        // Impact trails
        canvas.drawLine(center + const Offset(55, -25), center + const Offset(65, -15), paintAccent);
        canvas.drawLine(center + const Offset(55, -15), center + const Offset(65, -25), paintAccent);
        break;

      case 'cross':
        // Cross punch
        canvas.drawCircle(center + const Offset(10, -35), 11, paintHead);
        canvas.drawLine(center + const Offset(10, -24), center + const Offset(-10, 15), paintBody);
        canvas.drawLine(center + const Offset(-10, 15), center + const Offset(-30, 50), paintBody);
        canvas.drawLine(center + const Offset(-10, 15), center + const Offset(20, 50), paintBody);
        // Powerful straight cross
        canvas.drawLine(center + const Offset(0, -20), center + const Offset(-55, -20), paintBody);
        canvas.drawCircle(center + const Offset(-58, -20), 5, paintHead);
        canvas.drawLine(center + const Offset(-65, -25), center + const Offset(-75, -15), paintAccent);
        break;

      case 'roundhouse':
        // Roundhouse kick
        canvas.drawCircle(center + const Offset(-30, -35), 11, paintHead);
        canvas.drawLine(center + const Offset(-30, -24), center + const Offset(-15, 15), paintBody);
        // Standing leg
        canvas.drawLine(center + const Offset(-15, 15), center + const Offset(-5, 50), paintBody);
        // Kicking leg high arc
        canvas.drawLine(center + const Offset(-15, 15), center + const Offset(25, -10), paintBody);
        canvas.drawLine(center + const Offset(25, -10), center + const Offset(60, -5), paintBody);
        canvas.drawCircle(center + const Offset(63, -5), 6, paintHead);
        // Arc trajectory
        canvas.drawArc(
          Rect.fromCenter(center: center + const Offset(15, 10), width: 70, height: 60),
          -0.8, 1.8, false, paintAccent,
        );
        break;

      case 'sprawl':
        // Sprawl defense
        canvas.drawCircle(center + const Offset(0, -10), 10, paintHead);
        // Body flat on hips
        canvas.drawLine(center + const Offset(-10, -2), center + const Offset(30, -2), paintBody);
        // Legs stretched way back
        canvas.drawLine(center + const Offset(30, -2), center + const Offset(60, 20), paintBody);
        canvas.drawLine(center + const Offset(-10, -2), center + const Offset(-35, 30), paintBody);
        // Downward pressure lines
        canvas.drawLine(center + const Offset(10, 15), center + const Offset(10, 35), paintAccent);
        canvas.drawLine(center + const Offset(20, 15), center + const Offset(20, 35), paintAccent);
        break;

      case 'double_leg':
        // Takedown
        canvas.drawCircle(center + const Offset(-20, -25), 10, paintHead);
        canvas.drawLine(center + const Offset(-20, -15), center + const Offset(10, 10), paintBody);
        canvas.drawLine(center + const Offset(10, 10), center + const Offset(40, 30), paintBody);
        // Arms grabbing legs
        canvas.drawLine(center + const Offset(0, 0), center + const Offset(25, 20), paintBody);
        canvas.drawLine(center + const Offset(25, 20), center + const Offset(45, 40), paintAccent);
        break;

      case 'guard':
        // Closed guard (ground)
        canvas.drawCircle(center + const Offset(-20, -15), 10, paintHead);
        canvas.drawLine(center + const Offset(-20, -5), center + const Offset(0, 25), paintBody);
        // Legs wrapped around opponent
        canvas.drawArc(Rect.fromCenter(center: center + const Offset(15, 25), width: 50, height: 35), 0, 3.14, false, paintBody);
        canvas.drawLine(center + const Offset(0, 25), center + const Offset(25, 10), paintAccent);
        break;

      case 'rnc':
        // Rear naked choke
        canvas.drawCircle(center + const Offset(-10, -30), 10, paintHead);
        canvas.drawLine(center + const Offset(-10, -20), center + const Offset(10, 10), paintBody);
        // Arm around neck
        canvas.drawCircle(center + const Offset(12, -28), 9, paintHead); // opponent head
        canvas.drawLine(center + const Offset(0, -22), center + const Offset(18, -25), paintBody);
        canvas.drawLine(center + const Offset(18, -25), center + const Offset(5, -35), paintAccent);
        break;

      default:
        // Default MMA Fighter silhouette
        canvas.drawCircle(center + const Offset(0, -35), 11, paintHead);
        canvas.drawLine(center + const Offset(0, -24), center + const Offset(0, 15), paintBody);
        canvas.drawLine(center + const Offset(0, 15), center + const Offset(20, 50), paintBody);
        canvas.drawLine(center + const Offset(0, 15), center + const Offset(-20, 50), paintBody);
        canvas.drawLine(center + const Offset(0, -18), center + const Offset(-25, -5), paintBody);
        canvas.drawLine(center + const Offset(0, -18), center + const Offset(25, -5), paintBody);
        // Boxing gloves indicator
        canvas.drawCircle(const Offset(-28, -5), 6, paintAccent);
        canvas.drawCircle(const Offset(28, -5), 6, paintAccent);
        break;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

