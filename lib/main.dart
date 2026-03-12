import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'screens/home_screen.dart';
import 'services/tts_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize TTS service early
  final tts = TtsService();
  await tts.initialize();

  // Lock to portrait orientation for consistency
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  runApp(const IndoorNavigatorApp());
}

class IndoorNavigatorApp extends StatelessWidget {
  const IndoorNavigatorApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Indoor Navigator',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        // High contrast theme for accessibility
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: Colors.white,

        // Large, bold text for accessibility
        textTheme: const TextTheme(
          displayLarge: TextStyle(
            fontSize: 48,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
          displayMedium: TextStyle(
            fontSize: 36,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
          bodyLarge: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
          bodyMedium: TextStyle(fontSize: 20, color: Colors.black87),
        ),

        // Accessible button theme
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            textStyle: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 30),
          ),
        ),

        // High contrast colors
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.light,
        ).copyWith(primary: Colors.blueAccent, secondary: Colors.orangeAccent),
      ),
      home: const HomeScreen(),
    );
  }
}
