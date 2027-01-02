import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart';

class VoiceService {
  final SpeechToText _speech = SpeechToText();
  final FlutterTts _tts = FlutterTts();

  bool isReady = false;

  Future<void> initialize() async {
    isReady = await _speech.initialize();

    await _tts.setLanguage('hi-IN');
    await _tts.setSpeechRate(0.45);
    await _tts.setPitch(1.15);
    await _tts.setVolume(1.0);
  }

  Future<void> listen(Function(String text) onResult) async {
    if (!isReady) {
      await initialize();
    }

    if (isReady) {
      await _speech.listen(
        localeId: 'hi_IN',
        onResult: (result) {
          if (result.finalResult) {
            onResult(result.recognizedWords);
          }
        },
      );
    }
  }

  Future<void> stopListening() async {
    await _speech.stop();
  }

  Future<void> speak(String text) async {
    await _tts.stop();
    await _tts.speak(text);
  }

  Future<void> stopSpeaking() async {
    await _tts.stop();
  }
}
