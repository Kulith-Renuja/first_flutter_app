import 'package:flutter/material.dart';
import '../services/tts_service.dart';
import 'floor_list_screen.dart';

/// Building selection screen
class BuildingListScreen extends StatefulWidget {
  const BuildingListScreen({Key? key}) : super(key: key);

  @override
  State<BuildingListScreen> createState() => _BuildingListScreenState();
}

class _BuildingListScreenState extends State<BuildingListScreen> {
  final TtsService _tts = TtsService();
  final List<String> _buildings = ['Science Building'];

  @override
  void initState() {
    super.initState();
    _announceScreen();
  }

  Future<void> _announceScreen() async {
    await Future.delayed(const Duration(milliseconds: 500));
    await _tts.speak('Select a building. ${_buildings.join('. ')}');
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
        title: const Text(
          'Select Building',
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
          itemCount: _buildings.length,
          itemBuilder: (context, index) {
            final building = _buildings[index];
            return GestureDetector(
              onTap: () async {
                await _tts.speak('$building selected');
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => FloorListScreen(building: building),
                  ),
                );
              },
              child: Container(
                height: MediaQuery.of(context).size.height * 0.4,
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: Colors.blueAccent,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.blue.withOpacity(0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.domain, size: 80, color: Colors.white),
                      const SizedBox(height: 20),
                      Text(
                        building.toUpperCase(),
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
