import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';
import 'package:multicred_agent/core/utils/image_upload_helper.dart';
import 'package:multicred_agent/features/pigmi/data/services/upi_ocr_parser.dart';

/// Result returned by [UpiOcrService.scanImage].
class UpiOcrScanResult {
  const UpiOcrScanResult({
    required this.imageFile,
    required this.parsed,
    this.isBlurry = false,
    this.sharpnessScore,
    this.ocrFailed = false,
    this.errorMessage,
  });

  final XFile imageFile;
  final UpiOcrParseResult parsed;
  final bool isBlurry;
  final double? sharpnessScore;
  final bool ocrFailed;
  final String? errorMessage;
}

/// Abstract text recognizer so tests can inject a mock without platform channels.
abstract class OcrTextEngine {
  Future<String> extractText(String imagePath);
}

class MlKitOcrTextEngine implements OcrTextEngine {
  const MlKitOcrTextEngine();

  @override
  Future<String> extractText(String imagePath) async {
    final TextRecognizer recognizer = TextRecognizer(
      script: TextRecognitionScript.latin,
    );
    try {
      final InputImage inputImage = InputImage.fromFilePath(imagePath);
      final RecognizedText recognized = await recognizer.processImage(
        inputImage,
      );
      return recognized.text;
    } finally {
      await recognizer.close();
    }
  }
}

/// Offline UPI payment screenshot scanner powered by Google ML Kit Text Recognition.
class UpiOcrService {
  UpiOcrService({OcrTextEngine? engine})
      : _engine = engine ?? const MlKitOcrTextEngine();

  final OcrTextEngine _engine;

  /// Laplacian variance threshold below which a photo is flagged as blurry.
  static const double minSharpnessVariance = 40.0;

  Future<UpiOcrScanResult> scanImage(XFile imageFile) async {
    await ImageUploadHelper.validate(imageFile);

    bool isBlurry = false;
    double? sharpness;
    try {
      final Uint8List bytes = await imageFile.readAsBytes();
      sharpness = await computeLaplacianVariance(bytes);
      if (sharpness != null && sharpness < minSharpnessVariance) {
        isBlurry = true;
      }
    } catch (_) {
      // Blur estimation is best-effort; continue to OCR.
    }

    try {
      final String rawText = await _engine.extractText(imageFile.path);
      final UpiOcrParseResult parsed = UpiOcrParser.parse(rawText);
      final List<String> mergedWarnings = <String>[
        if (isBlurry)
          'Photo looks blurry or low contrast. Retake clearly or verify fields manually.',
        ...parsed.warnings,
      ];

      return UpiOcrScanResult(
        imageFile: imageFile,
        parsed: UpiOcrParseResult(
          transactionDate: parsed.transactionDate,
          transactionTime: parsed.transactionTime,
          transactionSeconds: parsed.transactionSeconds,
          utrNumber: parsed.utrNumber,
          rawDateText: parsed.rawDateText,
          rawTimeText: parsed.rawTimeText,
          rawUtrText: parsed.rawUtrText,
          warnings: mergedWarnings,
        ),
        isBlurry: isBlurry,
        sharpnessScore: sharpness,
        ocrFailed: parsed.isEmpty,
      );
    } catch (e) {
      return UpiOcrScanResult(
        imageFile: imageFile,
        parsed: UpiOcrParseResult(
          warnings: <String>[
            if (isBlurry)
              'Photo looks blurry. Please retake or enter details manually.',
            'Offline text recognition could not read this image. Please enter UTR, date and time manually.',
          ],
        ),
        isBlurry: isBlurry,
        sharpnessScore: sharpness,
        ocrFailed: true,
        errorMessage: e.toString(),
      );
    }
  }

  /// Estimates image sharpness on a downsampled grayscale buffer using Laplacian variance.
  static Future<double?> computeLaplacianVariance(Uint8List imageBytes) async {
    if (imageBytes.isEmpty) return null;

    final ui.Codec codec = await ui.instantiateImageCodec(
      imageBytes,
      targetWidth: 256,
    );
    final ui.FrameInfo frame = await codec.getNextFrame();
    final ui.Image image = frame.image;
    try {
      final ByteData? byteData = await image.toByteData(
        format: ui.ImageByteFormat.rawRgba,
      );
      if (byteData == null) return null;

      final int width = image.width;
      final int height = image.height;
      if (width < 4 || height < 4) return null;

      final Uint8List rgba = byteData.buffer.asUint8List();
      final Float64List gray = Float64List(width * height);
      for (int i = 0, p = 0; i < gray.length; i++, p += 4) {
        gray[i] = 0.299 * rgba[p] + 0.587 * rgba[p + 1] + 0.114 * rgba[p + 2];
      }

      double sum = 0.0;
      double sumSq = 0.0;
      int count = 0;

      for (int y = 1; y < height - 1; y++) {
        final int row = y * width;
        for (int x = 1; x < width - 1; x++) {
          final int idx = row + x;
          final double lap = gray[idx - width] +
              gray[idx + width] +
              gray[idx - 1] +
              gray[idx + 1] -
              4.0 * gray[idx];
          sum += lap;
          sumSq += lap * lap;
          count++;
        }
      }

      if (count == 0) return null;
      final double mean = sum / count;
      return (sumSq / count) - (mean * mean);
    } finally {
      image.dispose();
      codec.dispose();
    }
  }
}
