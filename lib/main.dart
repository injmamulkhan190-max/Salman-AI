import 'package:flutter/material.dart';
import 'services/voice_service.dart';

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
      theme: ThemeData.dark(),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final VoiceService voice = VoiceService();

  String message = 'Namaste! Main Salman AI hoon.';
  bool ready = false;
  bool listening = false;

  @override
  void initState() {
    super.initState();
    setupVoice();
  }

  Future<void> setupVoice() async {
    await voice.initialize();
    if (!mounted) return;
    setState(() {
      ready = voice.isReady;
    });
  }

  Future<void> startListening() async {
    if (!ready) {
      await setupVoice();
    }

    if (!ready) {
      setState(() {
        message = 'Microphone permission check karo.';
      });
      return;
    }

    setState(() {
      listening = true;
      message = 'Main sun raha hoon...';
    });

    await voice.listen((text) {
      if (!mounted) return;
      setState(() {
        message = text;
      });
    });
  }

  Future<void> stopListening() async {
    await voice.stopListening();
    if (!mounted) return;
    setState(() {
      listening = false;
    });
  }

  @override
  void dispose() {
    voice.stopListening();
    voice.stopSpeaking();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF07152B),
      appBar: AppBar(
        title: const Text('Salman AI'),
        backgroundColor: const Color(0xFF102A50),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.smart_toy,
                size: 100,
                color: Colors.lightBlueAccent,
              ),
              const SizedBox(height: 25),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 20),
              ),
              const SizedBox(height: 30),
              ElevatedButton.icon(
                onPressed: listening
                    ? stopListening
                    : startListening,
                icon: Icon(
                  listening ? Icons.stop : Icons.mic,
                ),
                label: Text(
                  listening ? 'Stop Listening' : 'Speak to Salman',
                ),
              ),
              const SizedBox(height: 15),
              Text(
                ready ? 'Voice system ready' : 'Preparing voice system...',
                style: const TextStyle(color: Colors.lightBlueAccent),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
