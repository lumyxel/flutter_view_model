class GraphNode {
  final String id;
  final String label;
  final String type; // 'vm' or 'vef'
  final bool isActive;
  double x;
  double y;

  GraphNode({
    required this.id,
    required this.label,
    required this.type,
    required this.isActive,
    this.x = 0,
    this.y = 0,
  });
}

class GraphEdge {
  final String from;
  final String to;
  final String type; // 'watch' or 'read'

  GraphEdge({
    required this.from,
    required this.to,
    required this.type,
  });
}

class GraphData {
  final List<GraphNode> nodes;
  final List<GraphEdge> edges;

  GraphData({required this.nodes, required this.edges});
}
