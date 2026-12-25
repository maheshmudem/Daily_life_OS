import 'package:flutter/foundation.dart';

/// Platform capability matrix matching Section 3C of the master plan.
enum CaptureCapability { ocr, speechToText, voiceMemo, biometricUnlock }

enum CapabilityAvailability { supported, limited, manualFallback }

@immutable
class CapabilityStatus {
  final CaptureCapability capability;
  final CapabilityAvailability availability;
  final String userMessage;

  const CapabilityStatus({
    required this.capability,
    required this.availability,
    required this.userMessage,
  });

  bool get canAttemptHardware =>
      availability != CapabilityAvailability.manualFallback;
}

/// Evaluates whether camera OCR, live speech-to-text, audio recording, or
/// biometrics are supported on the active OS without throwing on Web/Desktop.
class PlatformCapabilityGuard {
  const PlatformCapabilityGuard();

  CapabilityStatus check(
    CaptureCapability capability, {
    bool? isWebOverride,
    TargetPlatform? platformOverride,
  }) {
    final isWeb = isWebOverride ?? kIsWeb;
    final platform = platformOverride ?? defaultTargetPlatform;

    final isMobile =
        !isWeb &&
        (platform == TargetPlatform.android || platform == TargetPlatform.iOS);
    final isDesktop =
        !isWeb &&
        (platform == TargetPlatform.windows ||
            platform == TargetPlatform.macOS ||
            platform == TargetPlatform.linux);

    switch (capability) {
      case CaptureCapability.ocr:
        if (isMobile) {
          return const CapabilityStatus(
            capability: CaptureCapability.ocr,
            availability: CapabilityAvailability.supported,
            userMessage: 'Point your camera at a receipt or pick a photo.',
          );
        }
        return const CapabilityStatus(
          capability: CaptureCapability.ocr,
          availability: CapabilityAvailability.manualFallback,
          userMessage:
              'Automatic text scanning is available on Android and iOS. Attach an image and type or paste the details here.',
        );

      case CaptureCapability.speechToText:
        if (isMobile) {
          return const CapabilityStatus(
            capability: CaptureCapability.speechToText,
            availability: CapabilityAvailability.supported,
            userMessage:
                'Tap the mic and speak clearly. Offline accuracy varies by device language.',
          );
        }
        if (isWeb) {
          return const CapabilityStatus(
            capability: CaptureCapability.speechToText,
            availability: CapabilityAvailability.limited,
            userMessage:
                'Uses your browser speech tool when available. You can type anytime if dictation stops.',
          );
        }
        return const CapabilityStatus(
          capability: CaptureCapability.speechToText,
          availability: CapabilityAvailability.manualFallback,
          userMessage:
              'Live dictation is limited on desktop. Type your note directly or attach a voice memo.',
        );

      case CaptureCapability.voiceMemo:
        if (isMobile || isWeb) {
          return const CapabilityStatus(
            capability: CaptureCapability.voiceMemo,
            availability: CapabilityAvailability.supported,
            userMessage: 'Record a voice memo saved privately on this device.',
          );
        }
        if (platform == TargetPlatform.windows ||
            platform == TargetPlatform.macOS) {
          return const CapabilityStatus(
            capability: CaptureCapability.voiceMemo,
            availability: CapabilityAvailability.supported,
            userMessage: 'Record a voice memo using your computer microphone.',
          );
        }
        return const CapabilityStatus(
          capability: CaptureCapability.voiceMemo,
          availability: CapabilityAvailability.manualFallback,
          userMessage:
              'Voice recording is unavailable here. Type your note instead.',
        );

      case CaptureCapability.biometricUnlock:
        if (isMobile) {
          return const CapabilityStatus(
            capability: CaptureCapability.biometricUnlock,
            availability: CapabilityAvailability.supported,
            userMessage: 'Use fingerprint or Face ID alongside your PIN.',
          );
        }
        if (isDesktop &&
            (platform == TargetPlatform.windows ||
                platform == TargetPlatform.macOS)) {
          return const CapabilityStatus(
            capability: CaptureCapability.biometricUnlock,
            availability: CapabilityAvailability.limited,
            userMessage:
                'Uses Windows Hello or Touch ID when enabled; PIN always works as backup.',
          );
        }
        return const CapabilityStatus(
          capability: CaptureCapability.biometricUnlock,
          availability: CapabilityAvailability.manualFallback,
          userMessage:
              'Biometric unlock is unavailable on this browser. Use your PIN or pattern.',
        );
    }
  }

  /// Plain-language recovery message when the user denies mic or camera access.
  String permissionDeniedMessage(CaptureCapability capability) {
    return switch (capability) {
      CaptureCapability.ocr =>
        'Camera permission was declined. You can still type the receipt details or pick an image manually.',
      CaptureCapability.speechToText =>
        'Microphone permission was declined. You can type your note instead or enable the mic in Settings.',
      CaptureCapability.voiceMemo =>
        'Microphone permission was declined. Enable mic access in Settings to record voice memos.',
      CaptureCapability.biometricUnlock =>
        'Biometric unlock is turned off. Enter your PIN or pattern to continue.',
    };
  }
}

@immutable
class OcrScanResult {
  final String rawText;
  final double? detectedAmount;
  final String? detectedDateIso;
  final String? detectedVendor;
  final bool usedFallback;

  const OcrScanResult({
    required this.rawText,
    this.detectedAmount,
    this.detectedDateIso,
    this.detectedVendor,
    this.usedFallback = false,
  });
}

/// Pure-Dart receipt text parser turning raw OCR strings into prefill fields.
class ReceiptTextParser {
  const ReceiptTextParser();

  static final RegExp _totalLineRegex = RegExp(
    r'(?:total|grand\s*total|amount\s*paid|net\s*payable|balance\s*due)[^\d₹$€£]*[₹$€£]?\s*(\d{1,3}(?:,\d{3})*(?:\.\d{1,2})?|\d+(?:\.\d{1,2})?)',
    caseSensitive: false,
  );
  static final RegExp _anyAmountRegex = RegExp(
    r'[₹$€£]\s*(\d{1,3}(?:,\d{3})*(?:\.\d{1,2})?|\d+(?:\.\d{1,2})?)',
  );
  static final RegExp _isoDateRegex = RegExp(r'\b(\d{4}-\d{2}-\d{2})\b');
  static final RegExp _dmyDateRegex = RegExp(
    r'\b(\d{1,2})[/-](\d{1,2})[/-](\d{4})\b',
  );

  OcrScanResult parse(String rawText) {
    final trimmed = rawText.trim();
    if (trimmed.isEmpty) {
      return const OcrScanResult(rawText: '', usedFallback: true);
    }

    double? amount;
    final totalMatch = _totalLineRegex.firstMatch(trimmed);
    if (totalMatch != null) {
      amount = double.tryParse(totalMatch.group(1)!.replaceAll(',', ''));
    } else {
      double best = 0;
      for (final m in _anyAmountRegex.allMatches(trimmed)) {
        final v = double.tryParse(m.group(1)!.replaceAll(',', '')) ?? 0;
        if (v > best) best = v;
      }
      if (best > 0) amount = best;
    }

    String? dateIso;
    final isoMatch = _isoDateRegex.firstMatch(trimmed);
    if (isoMatch != null) {
      dateIso = isoMatch.group(1);
    } else {
      final dmyMatch = _dmyDateRegex.firstMatch(trimmed);
      if (dmyMatch != null) {
        final d = dmyMatch.group(1)!.padLeft(2, '0');
        final mo = dmyMatch.group(2)!.padLeft(2, '0');
        final y = dmyMatch.group(3)!;
        dateIso = '$y-$mo-$d';
      }
    }

    String? vendor;
    for (final line in trimmed.split(RegExp(r'\r?\n'))) {
      final candidate = line.trim();
      if (candidate.length >= 3 &&
          candidate.length <= 42 &&
          RegExp(r'[A-Za-z]').hasMatch(candidate)) {
        vendor = candidate;
        break;
      }
    }

    return OcrScanResult(
      rawText: trimmed,
      detectedAmount: amount,
      detectedDateIso: dateIso,
      detectedVendor: vendor,
    );
  }
}
