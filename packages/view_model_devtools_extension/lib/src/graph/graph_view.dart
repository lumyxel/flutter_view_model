import 'dart:async';
import 'package:flutter/material.dart';
import 'package:devtools_app_shared/service.dart';
import 'package:devtools_app_shared/utils.dart';
import '../../services/view_model_service.dart';
import 'graph_model.dart';
import 'graph_painter.dart';
import 'graph_layout.dart';

class GraphView extends StatefulWidget {
  const GraphView({super.key});

  @override
  State<GraphView> createState() => _GraphViewState();
}

class _GraphViewState extends State<GraphView> {
  GraphData _graphData = GraphData(nodes: [], edges: []);
  final TransformationController _transformationController =
      TransformationController();
  Timer? _refreshTimer;
  bool _isLoading = false;
  String? _error;

  final Map<String, Offset> _nodePositions = {};

  @override
  void initState() {
    super.initState();
    _loadGraphData();
    _startAutoRefresh();
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    _transformationController.dispose();
    super.dispose();
  }

  void _startAutoRefresh() {
    _refreshTimer = Timer.periodic(const Duration(seconds: 2), (timer) {
      _loadGraphData();
    });
  }

  Future<void> _loadGraphData() async {
    // Avoid multiple concurrent loads
    if (_isLoading) return;

    // Only set loading indicator on first load
    if (_graphData.nodes.isEmpty) {
       setState(() => _isLoading = true);
    }

    try {
      final service = ViewModelService();
      final result = await service.getDependencyGraph();

      // Convert result to GraphData
      final nodes = result.nodes.map((n) {
        // Persist position if exists
        final existingPos = _nodePositions[n.id];
        return GraphNode(
          id: n.id,
          label: n.label,
          type: n.type == 'VEF' ? 'vef' : 'vm', // 'VEF' comes from service logic we added
          isActive: n.isActive,
          x: existingPos?.dx ?? 0, // 0 triggers initial layout
          y: existingPos?.dy ?? 0,
        );
      }).toList();

      final edges = result.edges.map((e) => GraphEdge(
        from: e.from,
        to: e.to,
        type: e.type,
      )).toList();

      final newData = GraphData(nodes: nodes, edges: edges);

      // Apply layout if new nodes or positions needed
      if (_nodePositions.isEmpty || nodes.any((n) => n.x == 0 && n.y == 0)) {
         // Use a layout algorithm, but preserve existing positions if possible
         // For now, we apply layout to everything.
         // Real app would be smarter.

         // Only apply random layout to NEW nodes?
         // ForceDirected layout usually runs continuously.
         // We will just run it once for new data.
         GraphLayout.applyForceDirected(newData, 800, 600); // arbitrary size
      }

      // Update cache
      for (var node in newData.nodes) {
        _nodePositions[node.id] = Offset(node.x, node.y);
      }

      if (mounted) {
        setState(() {
          _graphData = newData;
          _isLoading = false;
          _error = null;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          // Don't clear graph on error, just show error
          _error = e.toString();
        });
      }
    }
  }

  void _onNodeDrag(String id, Offset newPosition) {
    setState(() {
      final node = _graphData.nodes.firstWhere((n) => n.id == id);
      node.x = newPosition.dx;
      node.y = newPosition.dy;
      _nodePositions[id] = newPosition;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading && _graphData.nodes.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null && _graphData.nodes.isEmpty) {
      return Center(child: Text('Error: $_error'));
    }

    return Scaffold(
      body: Stack(
        children: [
          // Infinite Canvas
          InteractiveViewer(
            transformationController: _transformationController,
            boundaryMargin: const EdgeInsets.all(double.infinity),
            minScale: 0.1,
            maxScale: 5.0,
            constrained: false, // Infinite
            child: SizedBox(
              width: 2000,
              height: 2000,
              child: Stack(
                children: [
                   // Painter for lines (bottom layer)
                   Positioned.fill(
                     child: CustomPaint(
                       painter: GraphPainter(
                         data: _graphData,
                         offset: Offset.zero,
                         scale: 1.0,
                       ),
                     ),
                   ),
                   // Nodes (top layer)
                   ..._graphData.nodes.map((node) => _buildNodeWidget(node)),
                ],
              ),
            ),
          ),

          // HUD
          if (_error != null)
             Positioned(
               top: 10, left: 10,
               child: Container(
                 padding: const EdgeInsets.all(8),
                 color: Colors.red.withAlpha(200),
                 child: Text(_error!, style: const TextStyle(color: Colors.white)),
               ),
             ),

          Positioned(
            bottom: 20, right: 20,
            child: FloatingActionButton(
              onPressed: _loadGraphData,
              child: const Icon(Icons.refresh),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNodeWidget(GraphNode node) {
    final isVM = node.type == 'vm';
    // VM width 160, Vef width 80
    final width = isVM ? 160.0 : 80.0;
    // VM height variable (approx 50-60), Vef height 60
    final height = isVM ? 60.0 : 60.0;

    return Positioned(
      left: node.x - width / 2,
      top: node.y - height / 2,
      child: GestureDetector(
        onPanUpdate: (details) {
          _onNodeDrag(node.id, Offset(node.x + details.delta.dx, node.y + details.delta.dy));
        },
        child: isVM ? _buildVMNode(node, width) : _buildVefNode(node, width, height),
      ),
    );
  }

  Widget _buildVMNode(GraphNode node, double width) {
    return Container(
      width: width,
      constraints: const BoxConstraints(minHeight: 60),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: node.isActive ? Colors.blue.shade100 : Colors.grey.shade300,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.blue.shade800, width: 2),
        boxShadow: const [BoxShadow(blurRadius: 4, color: Colors.black26)],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(node.label,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildVefNode(GraphNode node, double width, double height) {
    return Container(
      width: width,
      height: height,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.green.shade100,
        shape: BoxShape.rectangle, // Or circle
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.green.shade800, width: 2),
        boxShadow: const [BoxShadow(blurRadius: 4, color: Colors.black26)],
      ),
      child: Center(
        child: Text(node.label,
           style: const TextStyle(fontSize: 10),
           textAlign: TextAlign.center,
           maxLines: 2,
           overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
}
