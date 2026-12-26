import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

/// Recognized voice command types.
enum VoiceAction {
  callSOS,
  checkHealth,
  addReminder,
  openChat,
  readReminders,
  checkBP,
  unknown,
}

class VoiceCommandResult {
  final VoiceAction action;
  final String rawText;
  final Map<String, String> params;

  VoiceCommandResult({
    required this.action,
    required this.rawText,
    this.params = const {},
  });
}

class VoiceCommandService {
  final _speech = stt.SpeechToText();
  bool _initialized = false;
  bool _isListening = false;

  bool get isListening => _isListening;
  bool get isAvailable => _initialized;

  final _resultController = StreamController<VoiceCommandResult>.broadcast();
  Stream<VoiceCommandResult> get onCommand => _resultController.stream;

  final _textController = StreamController<String>.broadcast();
  Stream<String> get onPartialText => _textController.stream;

  Future<bool> init() async {
    if (kIsWeb) return false; // Web doesn't support speech well
    try {
      _initialized = await _speech.initialize(
        onError: (error) {
          debugPrint('Speech error: ${error.errorMsg}');
          _isListening = false;
        },
        onStatus: (status) {
          if (status == 'done' || status == 'notListening') {
            _isListening = false;
          }
        },
      );
      return _initialized;
    } catch (e) {
      debugPrint('Speech init failed: $e');
      return false;
    }
  }

  Future<void> startListening() async {
    if (!_initialized || _isListening) return;
    _isListening = true;
    await _speech.listen(
      onResult: (result) {
        _textController.add(result.recognizedWords);
        if (result.finalResult) {
          final cmd = _parseCommand(result.recognizedWords);
          _resultController.add(cmd);
          _isListening = false;
        }
      },
      listenFor: const Duration(seconds: 10),
      pauseFor: const Duration(seconds: 3),
      listenMode: stt.ListenMode.confirmation,
    );
  }

  void stopListening() {
    if (_isListening) {
      _speech.stop();
      _isListening = false;
    }
  }

  VoiceCommandResult _parseCommand(String text) {
    final lower = text.toLowerCase().trim();

    // SOS / Emergency
    if (_matches(lower, ['help', 'emergency', 'sos', 'call for help', 'i need help', 'fallen'])) {
      return VoiceCommandResult(action: VoiceAction.callSOS, rawText: text);
    }

    // Health check
    if (_matches(lower, ['check health', 'health status', 'how am i', 'my health', 'vitals'])) {
      return VoiceCommandResult(action: VoiceAction.checkHealth, rawText: text);
    }

    // Blood pressure
    if (_matches(lower, ['blood pressure', 'bp', 'check bp', 'measure blood pressure'])) {
      return VoiceCommandResult(action: VoiceAction.checkBP, rawText: text);
    }

    // Reminders
    if (_matches(lower, ['remind me', 'add reminder', 'set reminder', 'new reminder'])) {
      // Extract what comes after the trigger
      final afterTrigger = lower
          .replaceFirst(RegExp(r'(remind me to |add reminder |set reminder |new reminder )'), '')
          .trim();
      return VoiceCommandResult(
        action: VoiceAction.addReminder,
        rawText: text,
        params: {'detail': afterTrigger},
      );
    }

    if (_matches(lower, ['my reminders', 'what reminders', 'read reminders', 'today reminders'])) {
      return VoiceCommandResult(action: VoiceAction.readReminders, rawText: text);
    }

    // Chat
    if (_matches(lower, ['talk to', 'chat', 'ask doctor', 'ai chat', 'open chat'])) {
      return VoiceCommandResult(action: VoiceAction.openChat, rawText: text);
    }

    return VoiceCommandResult(action: VoiceAction.unknown, rawText: text);
  }

  bool _matches(String input, List<String> keywords) {
    return keywords.any((k) => input.contains(k));
  }

  void dispose() {
    _speech.stop();
    _resultController.close();
    _textController.close();
  }
}
