import 'edge.dart';

/// Represents a physical location (waypoint) in the navigation graph
class Node {
  /// Unique identifier for this node
  final String id;

  /// Human-readable name for TTS announcements
  /// Example: "Entrance", "Room 101", "Reception Desk"
  final String name;

  /// List of outgoing edges to adjacent nodes
  final List<Edge> edges;

  Node({required this.id, required this.name, required this.edges});

  /// Find an edge leading to a specific target node
  Edge? getEdgeTo(String targetNodeId) {
    try {
      return edges.firstWhere((edge) => edge.targetNodeId == targetNodeId);
    } catch (e) {
      return null;
    }
  }

  @override
  String toString() {
    return 'Node(id: $id, name: $name, edges: ${edges.length})';
  }
}
