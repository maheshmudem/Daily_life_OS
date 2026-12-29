import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';

import 'hardware_capture_service.dart';

/// Offline on-device camera/gallery Receipt & Document OCR powered by
/// Google ML Kit Text Recognition on Android/iOS with clean manual fallback
/// on Web and Desktop.
class OnDeviceOcrService {
  final PlatformCapabilityGuard guard;
  final ReceiptTextParser receiptParser;
  final ImagePicker _picker;

  OnDeviceOcrService({
    this.guard = const PlatformCapabilityGuard(),
    this.receiptParser = const ReceiptTextParser(),
    ImagePicker? picker,
  }) : _picker = picker ?? ImagePicker();

  CapabilityStatus checkAvailability() => guard.check(CaptureCapability.ocr);

  /// Captures or picks a receipt photo and extracts structured vendor, total,
  /// and date completely offline on-device.
  Future<OcrScanResult?> scanReceipt({bool fromCamera = true}) async {
    final status = checkAvailability();
    if (!status.canAttemptHardware) {
      return const OcrScanResult(rawText: '', usedFallback: true);
    }

    try {
      final picked = await _picker.pickImage(
        source: fromCamera ? ImageSource.camera : ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1600,
      );
      if (picked == null) return null;

      final inputImage = InputImage.fromFilePath(picked.path);
      final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
      try {
        final recognized = await recognizer.processImage(inputImage);
        final rawText = recognized.text.trim();
        if (rawText.isEmpty) {
          return const OcrScanResult(rawText: '', usedFallback: true);
        }
        return receiptParser.parse(rawText);
      } finally {
        await recognizer.close();
      }
    } catch (_) {
      return const OcrScanResult(rawText: '', usedFallback: true);
    }
  }
}
