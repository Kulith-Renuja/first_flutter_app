import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "new app",
      home: Scaffold(
        backgroundColor: Colors.yellow,
        appBar: AppBar(
          title: const Text("first app"),
          backgroundColor: Colors.blue,
        ),
        body: Center(
          child: Container(
            height: 100,
            width: 100,
            child: Center(child: Text("Hello")),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(1000),
              color: Colors.black,
            ),
          ),
        ),
      ),
    );
  }
}
