import 'package:flutter_tts/flutter_tts.dart';

class TtsService {
  final FlutterTts _tts = FlutterTts();
  void Function(bool speaking)? onSpeaking;

  TtsService() {
    _tts.setStartHandler(() => onSpeaking?.call(true));
    _tts.setCompletionHandler(() => onSpeaking?.call(false));
    _tts.setCancelHandler(() => onSpeaking?.call(false));
    _tts.setErrorHandler((_) => onSpeaking?.call(false));
  }

  Future<void> speak(String text, {String language = 'ur-PK'}) async {
    await _tts.stop();
    await _tts.setLanguage(language);
    await _tts.setSpeechRate(0.45);
    await _tts.setVolume(1.0);
    await _tts.setPitch(1.0);
    await _tts.speak(text);
  }

  Future<void> stop() => _tts.stop();
}
