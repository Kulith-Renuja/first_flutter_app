import 'package:flutter/material.dart';
import '../services/tts_service.dart';
import 'start_node_selection_screen.dart';

/// Floor selection screen
class FloorListScreen extends StatefulWidget {
  final String building;

  const FloorListScreen({Key? key, required this.building}) : super(key: key);

  @override
  State<FloorListScreen> createState() => _FloorListScreenState();
}

class _FloorListScreenState extends State<FloorListScreen> {
  final TtsService _tts = TtsService();
  final List<String> _floors = ['Ground Floor'];

  @override
  void initState() {
    super.initState();
    _announceScreen();
  }

  Future<void> _announceScreen() async {
    await Future.delayed(const Duration(milliseconds: 500));
    await _tts.speak('Select a floor. ${_floors.join('. ')}');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.blueAccent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, size: 36, color: Colors.white),
          onPressed: () {
            _tts.speak('Going back');
            Navigator.pop(context);
          },
        ),
        title: Text(
          widget.building,
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: ListView.builder(
          itemCount: _floors.length,
          itemBuilder: (context, index) {
            final floor = _floors[index];
            return GestureDetector(
              onTap: () async {
                await _tts.speak('$floor selected');
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const StartNodeSelectionScreen(),
                  ),
                );
              },
              child: Container(
                height: MediaQuery.of(context).size.height * 0.4,
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: Colors.green,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.green.withOpacity(0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.layers, size: 80, color: Colors.white),
                      const SizedBox(height: 20),
                      Text(
                        floor.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 38,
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
