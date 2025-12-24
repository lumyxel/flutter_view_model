import 'dart:math';
import 'graph_model.dart';

class GraphLayout {
  static void applyForceDirected(GraphData data, double width, double height) {
    if (data.nodes.isEmpty) return;

    final random = Random();
    final center = Point(width / 2, height / 2);

    // Initial random placement if not set
    for (var node in data.nodes) {
      if (node.x == 0 && node.y == 0) {
        node.x = random.nextDouble() * width;
        node.y = random.nextDouble() * height;
      }
    }

    // Simple simulation (usually you'd run this in a loop or animation)
    // For now, we'll do a simple placement to avoid overlap and keep connected nodes close.
    // Since we don't have a complex physics engine, we can use a simpler approach:
    // VMs in the center/right, Vefs on the left/surrounding.

    // Better: Level-based layout?
    // Or just simple random with spacing.

    // Let's do a simple "Circle" layout for Vefs around VMs if there are few VMs.

    // Fallback: Just ensure they are within bounds.
    // A real force-directed layout requires iterative simulation.
    // We will just leave them where they are if they have positions,
    // or randomize them initially.
    // The user can drag them.

    // Let's implement a very basic one-pass relaxation.
    const k = 100.0; // optimal distance

    for (var i = 0; i < 50; i++) {
       // Repulsion
       for (var n1 in data.nodes) {
         var dx = 0.0;
         var dy = 0.0;
         for (var n2 in data.nodes) {
           if (n1 == n2) continue;
           final deltaX = n1.x - n2.x;
           final deltaY = n1.y - n2.y;
           final dist = sqrt(deltaX * deltaX + deltaY * deltaY);
           if (dist < 0.1) continue;
           final force = k * k / dist;
           dx += (deltaX / dist) * force;
           dy += (deltaY / dist) * force;
         }
         n1.x += dx * 0.01;
         n1.y += dy * 0.01;
       }

       // Attraction
       for (var edge in data.edges) {
          final n1 = data.nodes.firstWhere((n) => n.id == edge.from, orElse: () => GraphNode(id: '', label: '', type: '', isActive: false));
          final n2 = data.nodes.firstWhere((n) => n.id == edge.to, orElse: () => GraphNode(id: '', label: '', type: '', isActive: false));
          if (n1.id.isEmpty || n2.id.isEmpty) continue;

          final deltaX = n1.x - n2.x;
          final deltaY = n1.y - n2.y;
          final dist = sqrt(deltaX * deltaX + deltaY * deltaY);
          final force = dist * dist / k;

          final dx = (deltaX / dist) * force;
          final dy = (deltaY / dist) * force;

          n1.x -= dx * 0.01;
          n1.y -= dy * 0.01;

          n2.x += dx * 0.01;
          n2.y += dy * 0.01;
       }
    }
  }
}
