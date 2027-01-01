import 'package:flutter/material.dart';

void main() {
  runApp(const SalmanAI());
}

class SalmanAI extends StatelessWidget {
  const SalmanAI({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Salman AI',
      theme: ThemeData(
        colorSchemeSeed: Colors.blue,
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF07152B),
      appBar: AppBar(
        title: const Text('Salman AI'),
        backgroundColor: const Color(0xFF102A50),
        foregroundColor: Colors.white,
      ),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.mic,
              size: 90,
              color: Colors.lightBlueAccent,
            ),
            SizedBox(height: 20),
            Text(
              'Hello! I am Salman AI',
              style: TextStyle(
                color: Colors.white,
                fontSize: 23,
              ),
            ),
            SizedBox(height: 10),
            Text(
              'Your Personal AI Assistant',
              style: TextStyle(color: Colors.white70),
            ),
          ],
        ),
      ),
    );
  }
}
