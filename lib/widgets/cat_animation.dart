// lib/widgets/cat_animation.dart
// MODIFIED

import 'package:flutter/material.dart';
import 'dart:math' as math;

class CatAnimation extends StatefulWidget {
  final double size;
  final double delay;
  final VoidCallback? onTap; // NEW: Add an optional callback for taps

  const CatAnimation({
    Key? key,
    this.size = 40,
    this.delay = 0,
    this.onTap, // NEW: Add to constructor
  }) : super(key: key);

  @override
  State<CatAnimation> createState() => _CatAnimationState();
}

class _CatAnimationState extends State<CatAnimation> with TickerProviderStateMixin {
  late AnimationController _bounceController;
  late AnimationController _rotateController;
  late Animation<double> _bounceAnimation;
  late Animation<double> _rotateAnimation;

  @override
  void initState() {
    super.initState();
    _bounceController = AnimationController(duration: const Duration(milliseconds: 2000), vsync: this);
    _rotateController = AnimationController(duration: const Duration(milliseconds: 3000), vsync: this);
    _bounceAnimation = Tween<double>(begin: 0, end: -10).animate(CurvedAnimation(parent: _bounceController, curve: Curves.elasticInOut));
    _rotateAnimation = Tween<double>(begin: -0.1, end: 0.1).animate(CurvedAnimation(parent: _rotateController, curve: Curves.easeInOut));
    Future.delayed(Duration(milliseconds: (widget.delay * 1000).round()), () {
      if (mounted) {
        _bounceController.repeat(reverse: true);
        _rotateController.repeat(reverse: true);
      }
    });
  }

  @override
  void dispose() {
    _bounceController.dispose();
    _rotateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // NEW: Wrap the entire animation with a GestureDetector
    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: Listenable.merge([_bounceAnimation, _rotateAnimation]),
        builder: (context, child) {
          return Transform.translate(
            offset: Offset(0, _bounceAnimation.value),
            child: Transform.rotate(
              angle: _rotateAnimation.value,
              child: _buildCat(),
            ),
          );
        },
      ),
    );
  }

  Widget _buildCat() {
    return SizedBox( // Changed from Container to SizedBox
      width: widget.size,
      height: widget.size,
      child: CustomPaint(
        painter: CatPainter(),
      ),
    );
  }
}

class CatPainter extends CustomPainter {
  // ... No changes to the CatPainter class ...
  @override
  void paint(Canvas canvas, Size size) {
    final Paint bodyPaint = Paint()..color = Colors.orange..style = PaintingStyle.fill;
    final Paint facePaint = Paint()..color = Colors.orange.shade300..style = PaintingStyle.fill;
    final Paint strokePaint = Paint()..color = Colors.black..style = PaintingStyle.stroke..strokeWidth = 1.5;
    final Paint eyePaint = Paint()..color = Colors.black..style = PaintingStyle.fill;
    final Paint nosePaint = Paint()..color = Colors.pink..style = PaintingStyle.fill;
    final Rect bodyRect = Rect.fromCenter(center: Offset(size.width * 0.5, size.height * 0.6), width: size.width * 0.8, height: size.height * 0.5);
    canvas.drawOval(bodyRect, bodyPaint);
    canvas.drawOval(bodyRect, strokePaint);
    final Offset headCenter = Offset(size.width * 0.5, size.height * 0.35);
    final double headRadius = size.width * 0.3;
    canvas.drawCircle(headCenter, headRadius, facePaint);
    canvas.drawCircle(headCenter, headRadius, strokePaint);
    final Path leftEar = Path();
    leftEar.moveTo(size.width * 0.3, size.height * 0.2);
    leftEar.lineTo(size.width * 0.4, size.height * 0.05);
    leftEar.lineTo(size.width * 0.5, size.height * 0.2);
    leftEar.close();
    canvas.drawPath(leftEar, bodyPaint);
    canvas.drawPath(leftEar, strokePaint);
    final Path rightEar = Path();
    rightEar.moveTo(size.width * 0.5, size.height * 0.2);
    rightEar.lineTo(size.width * 0.6, size.height * 0.05);
    rightEar.lineTo(size.width * 0.7, size.height * 0.2);
    rightEar.close();
    canvas.drawPath(rightEar, bodyPaint);
    canvas.drawPath(rightEar, strokePaint);
    canvas.drawCircle(Offset(size.width * 0.4, size.height * 0.32), size.width * 0.05, eyePaint);
    canvas.drawCircle(Offset(size.width * 0.6, size.height * 0.32), size.width * 0.05, eyePaint);
    final Path nose = Path();
    nose.moveTo(size.width * 0.5, size.height * 0.38);
    nose.lineTo(size.width * 0.48, size.height * 0.42);
    nose.lineTo(size.width * 0.52, size.height * 0.42);
    nose.close();
    canvas.drawPath(nose, nosePaint);
    final Path mouth = Path();
    mouth.moveTo(size.width * 0.5, size.height * 0.42);
    mouth.quadraticBezierTo(size.width * 0.45, size.height * 0.45, size.width * 0.4, size.height * 0.42);
    mouth.moveTo(size.width * 0.5, size.height * 0.42);
    mouth.quadraticBezierTo(size.width * 0.55, size.height * 0.45, size.width * 0.6, size.height * 0.42);
    canvas.drawPath(mouth, strokePaint);
    final Path tail = Path();
    tail.moveTo(size.width * 0.8, size.height * 0.7);
    tail.quadraticBezierTo(size.width * 0.95, size.height * 0.3, size.width * 0.85, size.height * 0.1);
    canvas.drawPath(tail, Paint()..color = Colors.orange..style = PaintingStyle.stroke..strokeWidth = size.width * 0.1..strokeCap = StrokeCap.round);
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}