import 'package:flutter/material.dart';

import '../theme/pulse_theme.dart';

class PulseLogo extends StatelessWidget {
  const PulseLogo({super.key, this.size = 56});

  final double size;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: size,
          height: size,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.emergencyRed,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Center(
              child: _PulseMark(),
            ),
          ),
        ),
        const SizedBox(width: 14),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'PulseOne',
              style: textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: 0.2,
              ),
            ),
            Text(
              'Emergency Care, One Tap Away',
              style: textTheme.bodySmall?.copyWith(
                color: AppColors.textMuted,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _PulseMark extends StatelessWidget {
  const _PulseMark();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _PulsePainter(),
      size: const Size(28, 28),
    );
  }
}

class _PulsePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final w = size.width;
    final h = size.height;
    final mid = h * 0.55;

    final path = Path()
      ..moveTo(0.05 * w, mid)
      ..lineTo(0.25 * w, mid)
      ..lineTo(0.33 * w, mid - 0.18 * h)
      ..lineTo(0.42 * w, mid + 0.26 * h)
      ..lineTo(0.52 * w, mid - 0.34 * h)
      ..lineTo(0.63 * w, mid)
      ..lineTo(0.95 * w, mid);

    canvas.drawPath(path, p);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

