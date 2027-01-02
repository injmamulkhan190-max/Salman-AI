import 'dart:convert';
import 'dart:io';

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

  final String apiUrl =
      'https://script.google.com/macros/s/AKfycbwk-gS1mWxiOKhG-zun_cUC0uJ_uCeInDOtzhaUH2K_Di-6ClhzLq8qc-Qym99HXD2qYg/exec';

  String message = 'Namaste! Main Salman AI hoon.';
  bool ready = false;
  bool listening = false;
  bool thinking = false;

  final List<Map<String, String>> history = [];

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

    if (!voice.isReady) {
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
      if (!mounted || text.trim().isEmpty) return;

      setState(() {
        listening = false;
        message = 'Aapne kaha: $text';
      });

      askGemini(text);
    });
  }

  Future<void> askGemini(String userMessage) async {
    if (thinking) return;

    setState(() {
      thinking = true;
      message = 'Salman AI soch raha hai...';
    });

    try {
      final uri = Uri.parse(apiUrl).replace(
        queryParameters: {
          'callback': 'salmanTest',
          'action': 'chat',
          'message': userMessage,
          'history': jsonEncode(history),
        },
      );

      final client = HttpClient();
      final request = await client.getUrl(uri);
      final response = await request.close();
      final body = await response.transform(utf8.decoder).join();
      client.close();

      final start = body.indexOf('(');
      final end = body.lastIndexOf(')');

      if (start == -1 || end <= start) {
        throw Exception('Server ka jawab samajh nahi aaya.');
      }

      final data = jsonDecode(body.substring(start + 1, end));

      if (data['error'] != null) {
        throw Exception(data['error']);
      }

      final reply = data['reply']?.toString() ?? '';

      if (reply.isEmpty) {
        throw Exception('Gemini se jawab nahi mila.');
      }

      history.add({'role': 'user', 'text': userMessage});
      history.add({'role': 'assistant', 'text': reply});

      if (!mounted) return;

      setState(() {
        message = reply;
        thinking = false;
      });

      await voice.speak(reply);
    } catch (e) {
      if (!mounted) return;

      setState(() {
        message = 'Maaf karo, connection mein dikkat hai: $e';
        thinking = false;
      });
    }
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
                onPressed: thinking
                    ? null
                    : listening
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
                thinking
                    ? 'Gemini se jawab aa raha hai...'
                    : ready
                        ? 'Voice system ready'
                        : 'Preparing voice system...',
                style: const TextStyle(
                  color: Colors.lightBlueAccent,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
