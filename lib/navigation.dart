import 'package:collection/collection.dart';

class NavigationService {
  final Map<String, Map<String, int>> _map = {
    'Entrance': {'Hallway': 10},
    'Hallway': {'Entrance': 10, 'Room 101': 5, 'Room 102': 5},
    'Room 101': {'Hallway': 5},
    'Room 102': {'Hallway': 5},
  };

  List<String> findShortestPath(String start, String end) {
    final distances = <String, int>{};
    final previous = <String, String?>{};
    final queue = HeapPriorityQueue<String>(
      (a, b) => (distances[a] ?? double.infinity)
          .compareTo(distances[b] ?? double.infinity),
    );

    for (var vertex in _map.keys) {
      distances[vertex] = double.infinity.toInt();
      previous[vertex] = null;
    }

    distances[start] = 0;
    queue.add(start);

    while (queue.isNotEmpty) {
      final current = queue.removeFirst();

      if (current == end) {
        final path = <String>[];
        var at = end;
        while (at != null) {
          path.insert(0, at);
          at = previous[at]!;
        }
        return path;
      }

      _map[current]?.forEach((neighbor, cost) {
        final newDist = (distances[current] ?? double.infinity.toInt()) + cost;
        if (newDist < (distances[neighbor] ?? double.infinity.toInt())) {
          distances[neighbor] = newDist;
          previous[neighbor] = current;
          if (!queue.toList().contains(neighbor)) {
            queue.add(neighbor);
          }
        }
      });
    }

    return []; // No path found
  }
}
