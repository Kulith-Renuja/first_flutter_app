import 'package:flutter_tts/flutter_tts.dart';
import 'dart:collection';

/// Text-to-speech service with queue management to prevent interruptions
class TtsService {
  static final TtsService _instance = TtsService._internal();
  factory TtsService() => _instance;
  TtsService._internal();

  final FlutterTts _flutterTts = FlutterTts();
  final Queue<String> _messageQueue = Queue<String>();
  bool _isSpeaking = false;
  bool _isInitialized = false;

  /// Initialize TTS with configuration
  Future<void> initialize() async {
    if (_isInitialized) return;

    await _flutterTts.setLanguage("en-US");
    await _flutterTts.setSpeechRate(0.5); // Slower for accessibility
    await _flutterTts.setVolume(1.0);
    await _flutterTts.setPitch(1.0);

    // Set up completion handler
    _flutterTts.setCompletionHandler(() {
      _isSpeaking = false;
      _processQueue();
    });

    _isInitialized = true;
  }

  /// Speak a message with optional priority
  /// Priority messages interrupt current speech
  Future<void> speak(String text, {bool priority = false}) async {
    if (!_isInitialized) {
      await initialize();
    }

    if (priority) {
      // Stop current speech and clear queue
      await stop();
      _messageQueue.clear();
      await _flutterTts.speak(text);
      _isSpeaking = true;
    } else {
      // Add to queue
      _messageQueue.add(text);
      if (!_isSpeaking) {
        _processQueue();
      }
    }
  }

  /// Process the message queue
  Future<void> _processQueue() async {
    if (_messageQueue.isEmpty || _isSpeaking) return;

    final message = _messageQueue.removeFirst();
    _isSpeaking = true;
    await _flutterTts.speak(message);
  }

  /// Stop current speech
  Future<void> stop() async {
    await _flutterTts.stop();
    _isSpeaking = false;
  }

  /// Clear the queue and stop speaking
  Future<void> clearAndStop() async {
    _messageQueue.clear();
    await stop();
  }

  /// Dispose resources
  void dispose() {
    _flutterTts.stop();
  }
}
