import 'package:flutter/material.dart';
import '../services/tts_service.dart';
import 'building_list_screen.dart';

/// Home screen with large accessible buttons
class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TtsService _tts = TtsService();

  @override
  void initState() {
    super.initState();
    _announceScreen();
  }

  Future<void> _announceScreen() async {
    await Future.delayed(const Duration(milliseconds: 500));
    await _tts.speak(
      'Welcome to Indoor Navigator. Tap Select Building to start.',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.blueAccent,
        elevation: 0,
        title: const Text(
          'Indoor Navigator',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        actions: [
          // Placeholder: Add Map button
          IconButton(
            icon: const Icon(Icons.add_location, size: 36, color: Colors.white),
            onPressed: () async {
              await _tts.speak('Add Map. This feature is coming soon.');
            },
          ),
          const SizedBox(width: 10),
          // Placeholder: Account button
          IconButton(
            icon: const Icon(
              Icons.account_circle,
              size: 36,
              color: Colors.white,
            ),
            onPressed: () async {
              await _tts.speak('Account. This feature is coming soon.');
            },
          ),
          const SizedBox(width: 10),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Large "Select Building" button
              Expanded(
                child: GestureDetector(
                  onTap: () async {
                    await _tts.speak('Select Building');
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const BuildingListScreen(),
                      ),
                    );
                  },
                  child: Container(
                    width: double.infinity,
                    margin: const EdgeInsets.symmetric(vertical: 20),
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
                    child: const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.apartment, size: 80, color: Colors.white),
                          SizedBox(height: 20),
                          Text(
                            'SELECT BUILDING',
                            style: TextStyle(
                              fontSize: 42,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
