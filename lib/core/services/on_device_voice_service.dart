import 'package:flutter/foundation.dart';
import 'package:speech_to_text/speech_to_text.dart';

import 'hardware_capture_service.dart';

/// On-device streaming voice dictation wrapper feeding live transcripts
/// directly into Quick Capture & Multi-Intent Brain Dump.
class OnDeviceVoiceService {
  final PlatformCapabilityGuard guard;
  final SpeechToText _speech;
  bool _initialized = false;

  OnDeviceVoiceService({
    this.guard = const PlatformCapabilityGuard(),
    SpeechToText? speech,
  }) : _speech = speech ?? SpeechToText();

  bool get isListening => _speech.isListening;

  CapabilityStatus checkAvailability() =>
      guard.check(CaptureCapability.speechToText);

  Future<bool> startListening({
    required ValueChanged<String> onTranscript,
    VoidCallback? onStopped,
    ValueChanged<String>? onError,
  }) async {
    final cap = checkAvailability();
    if (!cap.canAttemptHardware) {
      onError?.call(cap.userMessage);
      return false;
    }
    try {
      if (!_initialized) {
        _initialized = await _speech.initialize(
          onStatus: (status) {
            if (status == 'done' || status == 'notListening') {
              onStopped?.call();
            }
          },
          onError: (err) {
            onError?.call(
              err.errorMsg.isEmpty
                  ? 'Microphone could not capture speech right now.'
                  : 'Voice capture paused. You can type or tap the mic again.',
            );
            onStopped?.call();
          },
        );
      }
      if (!_initialized) {
        onError?.call(
          guard.permissionDeniedMessage(CaptureCapability.speechToText),
        );
        return false;
      }

      await _speech.listen(
        onResult: (result) {
          final words = result.recognizedWords.trim();
          if (words.isNotEmpty) {
            onTranscript(words);
          }
        },
        listenOptions: SpeechListenOptions(
          partialResults: true,
          cancelOnError: true,
          listenMode: ListenMode.dictation,
        ),
      );
      return true;
    } catch (_) {
      onError?.call(
        'Voice input is unavailable on this device. You can type directly instead.',
      );
      return false;
    }
  }

  Future<void> stopListening() async {
    try {
      if (_speech.isListening) {
        await _speech.stop();
      }
    } catch (_) {}
  }
}
