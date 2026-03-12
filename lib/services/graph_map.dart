import '../models/node.dart';
import '../models/edge.dart';

/// Graph-based map service with hardcoded map data and A* pathfinding
class GraphMap {
  final Map<String, Node> _nodes = {};

  GraphMap() {
    _initializeHardcodedMap();
  }

  /// Initialize the hardcoded map: Science Building, Ground Floor
  void _initializeHardcodedMap() {
    // Create nodes
    final entrance = Node(id: 'entrance', name: 'Entrance', edges: []);

    final reception = Node(id: 'reception', name: 'Reception', edges: []);

    final corridor = Node(id: 'corridor', name: 'Corridor', edges: []);

    final room101 = Node(id: 'room101', name: 'Room 101', edges: []);

    // Add edges: Entrance → Reception
    entrance.edges.add(
      Edge(
        targetNodeId: 'reception',
        steps: 20,
        direction: 90,
        instruction: 'Walk straight ahead for 20 steps to the reception desk',
      ),
    );

    // Add edges: Reception → Corridor (bidirectional)
    reception.edges.add(
      Edge(
        targetNodeId: 'corridor',
        steps: 15,
        direction: 0,
        instruction:
            'Turn left at the desk and walk 15 steps down the corridor',
      ),
    );
    reception.edges.add(
      Edge(
        targetNodeId: 'entrance',
        steps: 20,
        direction: 270,
        instruction: 'Turn around and walk 20 steps back to the entrance',
      ),
    );

    // Add edges: Corridor → Room 101 (bidirectional)
    corridor.edges.add(
      Edge(
        targetNodeId: 'room101',
        steps: 30,
        direction: 270,
        instruction: 'Turn right and walk 30 steps to Room 101',
      ),
    );
    corridor.edges.add(
      Edge(
        targetNodeId: 'reception',
        steps: 15,
        direction: 180,
        instruction: 'Turn around and walk 15 steps back to reception',
      ),
    );

    // Add edges: Room 101 → Corridor
    room101.edges.add(
      Edge(
        targetNodeId: 'corridor',
        steps: 30,
        direction: 90,
        instruction: 'Exit the room and walk 30 steps back to the corridor',
      ),
    );

    // Store nodes in map
    _nodes['entrance'] = entrance;
    _nodes['reception'] = reception;
    _nodes['corridor'] = corridor;
    _nodes['room101'] = room101;
  }

  /// Get all nodes (for UI selection)
  List<Node> getAllNodes() {
    return _nodes.values.toList();
  }

  /// Get a specific node by ID
  Node? getNode(String id) {
    return _nodes[id];
  }

  /// Find shortest path using A* algorithm
  /// Returns list of edges from start to end, or empty list if no path exists
  List<Edge> findPath(String startId, String endId) {
    if (startId == endId) return [];
    if (!_nodes.containsKey(startId) || !_nodes.containsKey(endId)) return [];

    // A* data structures
    final openSet = <String>{startId};
    final cameFrom = <String, String>{};
    final gScore = <String, int>{startId: 0};
    final fScore = <String, int>{startId: _heuristic(startId, endId)};

    while (openSet.isNotEmpty) {
      // Find node in openSet with lowest fScore
      String current = openSet.first;
      int lowestF = fScore[current] ?? double.maxFinite.toInt();

      for (final nodeId in openSet) {
        final score = fScore[nodeId] ?? double.maxFinite.toInt();
        if (score < lowestF) {
          current = nodeId;
          lowestF = score;
        }
      }

      // Check if we reached the goal
      if (current == endId) {
        return _reconstructPath(cameFrom, current);
      }

      openSet.remove(current);
      final currentNode = _nodes[current];
      if (currentNode == null) continue;

      // Check all neighbors
      for (final edge in currentNode.edges) {
        final neighbor = edge.targetNodeId;
        final tentativeGScore = (gScore[current] ?? 0) + edge.steps;

        if (!gScore.containsKey(neighbor) ||
            tentativeGScore < gScore[neighbor]!) {
          // This path is better
          cameFrom[neighbor] = current;
          gScore[neighbor] = tentativeGScore;
          fScore[neighbor] = tentativeGScore + _heuristic(neighbor, endId);

          if (!openSet.contains(neighbor)) {
            openSet.add(neighbor);
          }
        }
      }
    }

    // No path found
    return [];
  }

  /// Heuristic function for A* (estimate of remaining distance)
  /// Uses simple step count estimation
  int _heuristic(String fromId, String toId) {
    // For simplicity, return 0 (turns A* into Dijkstra's algorithm)
    // In a real implementation, you could use Euclidean distance if you had coordinates
    return 0;
  }

  /// Reconstruct the path from A* cameFrom map
  List<Edge> _reconstructPath(Map<String, String> cameFrom, String current) {
    final path = <Edge>[];

    while (cameFrom.containsKey(current)) {
      final previous = cameFrom[current]!;
      final node = _nodes[previous];

      if (node != null) {
        final edge = node.getEdgeTo(current);
        if (edge != null) {
          path.insert(0, edge); // Insert at beginning to maintain order
        }
      }

      current = previous;
    }

    return path;
  }

  /// Calculate total steps in a path
  int getTotalSteps(List<Edge> path) {
    return path.fold(0, (sum, edge) => sum + edge.steps);
  }
}
