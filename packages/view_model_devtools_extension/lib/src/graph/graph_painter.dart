import 'dart:math';
import 'package:flutter/material.dart';
import 'graph_model.dart';

class GraphPainter extends CustomPainter {
  final GraphData data;
  final Offset offset;
  final double scale;

  GraphPainter({
    required this.data,
    required this.offset,
    required this.scale,
  });

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(offset.dx, offset.dy);
    canvas.scale(scale);

    final edgePaint = Paint()
      ..color = Colors.grey
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    final readEdgePaint = Paint()
      ..color = Colors.grey.withAlpha(128)
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    // Draw edges
    for (var edge in data.edges) {
      final from = _findNode(edge.from);
      final to = _findNode(edge.to);
      if (from != null && to != null) {
        final p1 = Offset(from.x, from.y);
        final p2 = Offset(to.x, to.y);

        if (edge.type == 'watch') {
          canvas.drawLine(p1, p2, edgePaint);
        } else {
          _drawDashedLine(canvas, p1, p2, readEdgePaint);
        }

        // Draw arrow
        _drawArrow(canvas, p1, p2, edge.type == 'watch' ? Colors.grey : Colors.grey.withAlpha(128));
      }
    }

    canvas.restore();
  }

  void _drawDashedLine(Canvas canvas, Offset p1, Offset p2, Paint paint) {
    var max = (p1 - p2).distance;
    var dashWidth = 5.0;
    var dashSpace = 5.0;
    var startY = 0.0;

    // Simple implementation
    final dx = p2.dx - p1.dx;
    final dy = p2.dy - p1.dy;
    final angle = atan2(dy, dx);

    canvas.save();
    canvas.translate(p1.dx, p1.dy);
    canvas.rotate(angle);

    while (startY < max) {
      canvas.drawLine(Offset(startY, 0), Offset(startY + dashWidth, 0), paint);
      startY += dashWidth + dashSpace;
    }
    canvas.restore();
  }

  void _drawArrow(Canvas canvas, Offset p1, Offset p2, Color color) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    const arrowSize = 10.0;
    final angle = atan2(p2.dy - p1.dy, p2.dx - p1.dx);

    // Target point (shifted slightly back so it doesn't overlap node center if node is drawn on top)
    // Assuming node radius ~30
    final endPoint = p2 - Offset(cos(angle) * 30, sin(angle) * 30);

    final path = Path();
    path.moveTo(endPoint.dx, endPoint.dy);
    path.lineTo(endPoint.dx - arrowSize * cos(angle - pi / 6), endPoint.dy - arrowSize * sin(angle - pi / 6));
    path.lineTo(endPoint.dx - arrowSize * cos(angle + pi / 6), endPoint.dy - arrowSize * sin(angle + pi / 6));
    path.close();

    canvas.drawPath(path, paint);
  }

  GraphNode? _findNode(String id) {
    try {
      return data.nodes.firstWhere((n) => n.id == id);
    } catch (e) {
      return null;
    }
  }

  @override
  bool shouldRepaint(covariant GraphPainter oldDelegate) {
    // Always repaint to handle drag updates where data structure reference stays same but internal values change
    return true;
  }
}
