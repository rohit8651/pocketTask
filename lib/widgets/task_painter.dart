import 'package:flutter/material.dart';

class TaskPainter extends CustomPainter {
  final bool done;
  TaskPainter({required this.done});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = done ? Colors.green : Colors.grey;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.shortestSide / 2) - 2;
    canvas.drawCircle(center, radius, paint);

    if (done) {
      final check = Paint()
        ..style = PaintingStyle.stroke
        ..color = Colors.green.shade700
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round;

      final p1 = Offset(center.dx - radius / 2, center.dy);
      final p2 = Offset(center.dx - radius / 8, center.dy + radius / 3);
      final p3 = Offset(center.dx + radius / 2, center.dy - radius / 3);
      final path = Path()..moveTo(p1.dx, p1.dy);
      path.lineTo(p2.dx, p2.dy);
      path.lineTo(p3.dx, p3.dy);
      canvas.drawPath(path, check);
    }
  }

  @override
  bool shouldRepaint(covariant TaskPainter oldDelegate) {
    return oldDelegate.done != done;
  }
}