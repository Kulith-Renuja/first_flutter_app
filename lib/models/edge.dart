/// Represents a directed edge (path) between two nodes in the navigation graph
class Edge {
  /// The ID of the target node this edge leads to
  final String targetNodeId;

  /// Distance in steps (from pedometer) to reach the target node
  final int steps;

  /// Compass bearing in degrees (0-360, where 0 is North)
  final double direction;

  /// Voice instruction for this path segment
  /// Example: "Turn right and walk down the corridor"
  final String instruction;

  Edge({
    required this.targetNodeId,
    required this.steps,
    required this.direction,
    required this.instruction,
  });

  @override
  String toString() {
    return 'Edge(to: $targetNodeId, steps: $steps, direction: $direction°)';
  }
}
