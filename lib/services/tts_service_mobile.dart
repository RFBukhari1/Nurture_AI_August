import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// Mobile / Native Implementation of TtsService (Android & iOS)
/// Uses native Android TextToSpeech and iOS AVSpeechSynthesizer via flutter_tts.
class TtsService {
  static final TtsService _instance = TtsService._internal();
  factory TtsService() => _instance;
  TtsService._internal();

  FlutterTts? _flutterTts;
  bool _isInitialized = false;
  String? _currentlySpeakingText;

  Future<void> _initTts() async {
    if (_isInitialized) return;
    try {
      _flutterTts = FlutterTts();
      await _flutterTts!.setVolume(1.0);
      await _flutterTts!.setSpeechRate(0.5);
      await _flutterTts!.setPitch(1.0);

      _flutterTts!.setCompletionHandler(() {
        _currentlySpeakingText = null;
      });
      _flutterTts!.setErrorHandler((msg) {
        debugPrint("TTS Error: $msg");
        _currentlySpeakingText = null;
      });

      _isInitialized = true;
    } catch (e) {
      debugPrint("TTS init failed: $e");
    }
  }

  Future<void> speak(String text, {bool isUrdu = false}) async {
    try {
      await _initTts();
      if (_flutterTts == null) return;

      if (_currentlySpeakingText == text) {
        await stop();
        return;
      }

      await _flutterTts!.stop();
      _currentlySpeakingText = text;

      final lang = isUrdu ? "ur-PK" : "en-US";
      await _flutterTts!.setLanguage(lang);
      await _flutterTts!.speak(text);
    } catch (e) {
      debugPrint("TTS speak failed: $e");
      _currentlySpeakingText = null;
    }
  }

  Future<void> stop() async {
    try {
      if (_flutterTts != null) {
        await _flutterTts!.stop();
      }
    } catch (e) {
      debugPrint("TTS stop failed: $e");
    }
    _currentlySpeakingText = null;
  }

  bool isSpeaking(String text) => _currentlySpeakingText == text;

  void startListening({bool isUrdu = true}) {}
  void stopListening() {}
  String getSpeechTranscript() => '';
  String getSpeechStatus() => 'idle';
}
