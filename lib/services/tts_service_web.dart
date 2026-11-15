import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'package:flutter/foundation.dart';

/// Web implementation of TtsService
/// Interops directly with window.nurtureSpeak and window.nurtureStop.
class TtsService {
  static final TtsService _instance = TtsService._internal();
  factory TtsService() => _instance;
  TtsService._internal();

  String? _currentlySpeakingText;

  Future<void> speak(String text, {bool isUrdu = false}) async {
    try {
      if (_currentlySpeakingText == text) {
        await stop();
        return;
      }
      _currentlySpeakingText = text;

      if (globalContext.has('nurtureSpeak')) {
        globalContext.callMethod(
          'nurtureSpeak'.toJS,
          text.toJS,
          isUrdu.toJS,
        );
      } else {
        debugPrint('[TTS_WEB] window.nurtureSpeak not found in globalContext');
      }
    } catch (e) {
      debugPrint('[TTS_WEB_ERROR] $e');
      _currentlySpeakingText = null;
    }
  }

  Future<void> stop() async {
    try {
      if (globalContext.has('nurtureStop')) {
        globalContext.callMethod('nurtureStop'.toJS);
      }
    } catch (e) {
      debugPrint('[TTS_WEB_STOP_ERROR] $e');
    }
    _currentlySpeakingText = null;
  }

  bool isSpeaking(String text) => _currentlySpeakingText == text;
}
