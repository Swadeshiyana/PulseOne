import 'dart:ui';
import 'package:flutter/material.dart';

class LivePulseIcon extends StatefulWidget {
  final double size;
  const LivePulseIcon({super.key, this.size = 130});

  @override
  State<LivePulseIcon> createState() => _LivePulseIconState();
}

class _LivePulseIconState extends State<LivePulseIcon> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    // Controls the speed of the heartbeat
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1800),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // 1. The underlying logo
          Image.asset(
            'assets/images/pulse_logo.png',
            width: widget.size,
            fit: BoxFit.contain,
          ),

          // 2. The animated ECG Heartbeat Overlay
          AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return CustomPaint(
                size: Size(widget.size, widget.size),
                painter: EcgPainter(_controller.value),
              );
            },
          ),
        ],
      ),
    );
  }
}

// This custom painter draws the heartbeat path using dynamic scaling
class EcgPainter extends CustomPainter {
  final double progress;
  EcgPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;

    // 1. Proportional math so it scales perfectly to any size!
    Path ecgPath = Path();
    final double midY = h / 2 + (h * 0.08);

    ecgPath.moveTo(0, midY);
    ecgPath.lineTo(w * 0.35, midY);                 // Flat entry
    ecgPath.lineTo(w * 0.40, midY - (h * 0.08));    // Small bump up (P wave)
    ecgPath.lineTo(w * 0.45, midY + (h * 0.12));    // Small dip down (Q wave)
    ecgPath.lineTo(w * 0.50, midY - (h * 0.35));    // MASSIVE SPIKE UP (R wave)
    ecgPath.lineTo(w * 0.55, midY + (h * 0.25));    // MASSIVE DIP DOWN (S wave)
    ecgPath.lineTo(w * 0.60, midY);                 // Return to middle
    ecgPath.lineTo(w, midY);                        // Flat exit

    // 2. Measure the path so we can animate a segment moving along it
    final metrics = ecgPath.computeMetrics().toList();
    if (metrics.isEmpty) return;
    final metric = metrics.first;
    final totalLength = metric.length;

    // 3. Define how long the "light trail" is
    final tailLength = totalLength * 0.4;
    final headPosition = progress * (totalLength + tailLength);
    final tailPosition = headPosition - tailLength;

    // 4. Extract just the moving segment of the path
    Path extractPath = metric.extractPath(
      tailPosition < 0 ? 0 : tailPosition,
      headPosition > totalLength ? totalLength : headPosition,
    );

    // 5. Create the Red -> Blue gradient
    final Rect bounds = Rect.fromLTWH(0, 0, w, h);
    final Gradient gradient = const LinearGradient(
      colors: [Colors.red, Colors.purpleAccent, Colors.blue],
      stops: [0.0, 0.5, 1.0],
    );

    // 6. Scale the stroke width based on the widget size for the outer neon glow
    final Paint glowPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.04
      ..strokeCap = StrokeCap.round
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, w * 0.04)
      ..shader = gradient.createShader(bounds);

    // 7. Paint for the bright inner core of the light, also scaled
    final Paint corePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.02
      ..strokeCap = StrokeCap.round
      ..color = Colors.white
      ..shader = gradient.createShader(bounds);

    // Draw it to the screen!
    canvas.drawPath(extractPath, glowPaint);
    canvas.drawPath(extractPath, corePaint);
  }

  @override
  bool shouldRepaint(covariant EcgPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}