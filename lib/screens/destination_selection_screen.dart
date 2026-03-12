import 'package:flutter/material.dart';
import '../services/tts_service.dart';
import '../services/graph_map.dart';
import '../models/node.dart';
import 'navigation_screen.dart';

/// Destination selection screen ("Where am I going?")
class DestinationSelectionScreen extends StatefulWidget {
  final Node startNode;
  final List<Node> allNodes;

  const DestinationSelectionScreen({
    Key? key,
    required this.startNode,
    required this.allNodes,
  }) : super(key: key);

  @override
  State<DestinationSelectionScreen> createState() =>
      _DestinationSelectionScreenState();
}

class _DestinationSelectionScreenState
    extends State<DestinationSelectionScreen> {
  final TtsService _tts = TtsService();
  final GraphMap _graphMap = GraphMap();
  late List<Node> _destinationNodes;

  @override
  void initState() {
    super.initState();
    // Exclude start node from destinations
    _destinationNodes = widget.allNodes
        .where((node) => node.id != widget.startNode.id)
        .toList();
    _announceScreen();
  }

  Future<void> _announceScreen() async {
    await Future.delayed(const Duration(milliseconds: 500));
    final nodeNames = _destinationNodes.map((n) => n.name).join('. ');
    await _tts.speak('Where do you want to go? $nodeNames');
  }

  Future<void> _onDestinationSelected(Node destination) async {
    // Calculate path using A*
    final path = _graphMap.findPath(widget.startNode.id, destination.id);

    if (path.isEmpty) {
      await _tts.speak('No route found to ${destination.name}');
      return;
    }

    // Calculate total steps
    final totalSteps = _graphMap.getTotalSteps(path);

    await _tts.speak(
      'Route calculated from ${widget.startNode.name} to ${destination.name}. Total distance: $totalSteps steps.',
    );

    // Navigate to navigation screen
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => NavigationScreen(
          startNode: widget.startNode,
          destinationNode: destination,
          path: path,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.purple,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, size: 36, color: Colors.white),
          onPressed: () {
            _tts.speak('Going back');
            Navigator.pop(context);
          },
        ),
        title: const Text(
          'Where To Go?',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: ListView.builder(
          itemCount: _destinationNodes.length,
          itemBuilder: (context, index) {
            final node = _destinationNodes[index];
            return GestureDetector(
              onTap: () => _onDestinationSelected(node),
              child: Container(
                height: MediaQuery.of(context).size.height * 0.3,
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: Colors.purple,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.purple.withOpacity(0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.flag, size: 60, color: Colors.white),
                      const SizedBox(height: 15),
                      Text(
                        node.name.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
