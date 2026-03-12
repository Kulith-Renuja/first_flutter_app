import 'package:flutter/material.dart';
import 'dart:async';
import '../services/tts_service.dart';
import '../services/navigation_service.dart';
import '../models/node.dart';
import '../models/edge.dart';

/// Main navigation screen with sensor integration
class NavigationScreen extends StatefulWidget {
  final Node startNode;
  final Node destinationNode;
  final List<Edge> path;

  const NavigationScreen({
    Key? key,
    required this.startNode,
    required this.destinationNode,
    required this.path,
  }) : super(key: key);

  @override
  State<NavigationScreen> createState() => _NavigationScreenState();
}

class _NavigationScreenState extends State<NavigationScreen> {
  final TtsService _tts = TtsService();
  final NavigationService _navService = NavigationService();
  Timer? _updateTimer;

  @override
  void initState() {
    super.initState();
    _startNavigation();
  }

  Future<void> _startNavigation() async {
    await Future.delayed(const Duration(milliseconds: 500));
    await _navService.startNavigation(widget.path);

    // Update UI periodically
    _updateTimer = Timer.periodic(const Duration(milliseconds: 500), (timer) {
      if (mounted) {
        setState(() {});
      }

      // Check if navigation is complete
      if (_navService.state == NavigationState.arrived) {
        timer.cancel();
      }
    });
  }

  Future<void> _endNavigation() async {
    await _tts.speak('Navigation ended');
    await _navService.stopNavigation();
    _updateTimer?.cancel();
    Navigator.popUntil(context, (route) => route.isFirst);
  }

  @override
  void dispose() {
    _updateTimer?.cancel();
    _navService.stopNavigation();
    super.dispose();
  }

  String _getDirectionIndicator() {
    final current = _navService.currentHeading;
    final target = _navService.targetDirection;
    final diff = (target - current).abs();

    if (diff <= 30) {
      return '✓ CORRECT DIRECTION';
    } else {
      final turnDirection = (target - current) > 0 ? 'RIGHT' : 'LEFT';
      return '⚠ TURN $turnDirection';
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentEdge = _navService.currentEdge;
    final stepsRemaining = _navService.stepsRemaining;
    final heading = _navService.currentHeading.toStringAsFixed(0);
    final target = _navService.targetDirection.toStringAsFixed(0);
    final state = _navService.state;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.deepPurple,
        automaticallyImplyLeading: false,
        title: const Text(
          'Navigating',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
      body: Column(
        children: [
          // Navigation status
          Expanded(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(30),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Destination
                  const Icon(
                    Icons.navigation,
                    size: 80,
                    color: Colors.deepPurple,
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'TO: ${widget.destinationNode.name.toUpperCase()}',
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 40),

                  // Current instruction
                  if (currentEdge != null) ...[
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.deepPurple.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(color: Colors.deepPurple, width: 3),
                      ),
                      child: Text(
                        currentEdge.instruction.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Colors.deepPurple,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(height: 30),

                    // Steps remaining
                    Text(
                      'STEPS REMAINING',
                      style: TextStyle(
                        fontSize: 24,
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '$stepsRemaining',
                      style: const TextStyle(
                        fontSize: 80,
                        fontWeight: FontWeight.bold,
                        color: Colors.deepPurple,
                      ),
                    ),
                    const SizedBox(height: 30),

                    // Direction indicator
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 15,
                      ),
                      decoration: BoxDecoration(
                        color: _getDirectionIndicator().contains('CORRECT')
                            ? Colors.green
                            : Colors.orange,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        _getDirectionIndicator(),
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Compass info
                    Text(
                      'Heading: $heading° | Target: $target°',
                      style: TextStyle(fontSize: 20, color: Colors.grey[700]),
                    ),
                  ],

                  if (state == NavigationState.arrived) ...[
                    const Icon(
                      Icons.check_circle,
                      size: 120,
                      color: Colors.green,
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'ARRIVED!',
                      style: TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),

          // End navigation button
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: GestureDetector(
              onTap: _endNavigation,
              child: Container(
                height: MediaQuery.of(context).size.height * 0.15,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.red,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.red.withOpacity(0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: const Center(
                  child: Text(
                    'END NAVIGATION',
                    style: TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
