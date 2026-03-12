import 'package:flutter/material.dart';
import '../services/tts_service.dart';
import '../services/graph_map.dart';
import '../models/node.dart';
import 'destination_selection_screen.dart';

/// Start node selection screen ("Where am I?")
class StartNodeSelectionScreen extends StatefulWidget {
  const StartNodeSelectionScreen({Key? key}) : super(key: key);

  @override
  State<StartNodeSelectionScreen> createState() =>
      _StartNodeSelectionScreenState();
}

class _StartNodeSelectionScreenState extends State<StartNodeSelectionScreen> {
  final TtsService _tts = TtsService();
  final GraphMap _graphMap = GraphMap();
  late List<Node> _nodes;

  @override
  void initState() {
    super.initState();
    _nodes = _graphMap.getAllNodes();
    _announceScreen();
  }

  Future<void> _announceScreen() async {
    await Future.delayed(const Duration(milliseconds: 500));
    final nodeNames = _nodes.map((n) => n.name).join('. ');
    await _tts.speak('Where are you? $nodeNames');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.orange,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, size: 36, color: Colors.white),
          onPressed: () {
            _tts.speak('Going back');
            Navigator.pop(context);
          },
        ),
        title: const Text(
          'Where Are You?',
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
          itemCount: _nodes.length,
          itemBuilder: (context, index) {
            final node = _nodes[index];
            return GestureDetector(
              onTap: () async {
                await _tts.speak('${node.name} selected as start location');
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => DestinationSelectionScreen(
                      startNode: node,
                      allNodes: _nodes,
                    ),
                  ),
                );
              },
              child: Container(
                height: MediaQuery.of(context).size.height * 0.3,
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: Colors.orange,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.orange.withOpacity(0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.location_on,
                        size: 60,
                        color: Colors.white,
                      ),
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
