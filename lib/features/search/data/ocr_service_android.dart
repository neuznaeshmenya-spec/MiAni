import 'dart:io';
import 'dart:typed_data';
import 'package:path_provider/path_provider.dart';
import 'package:tesseract_ocr/ocr_engine_config.dart';
import 'package:tesseract_ocr/tesseract_ocr.dart';

abstract class OcrService {
  Future<String> recognize({
    required String? filePath,
    required Uint8List bytes,
    String language = 'rus+eng',
  });
}

OcrService createOcrService() => _AndroidTesseractOcrService();

/// Local on-device Tesseract OCR (supports Russian Cyrillic + English).
class _AndroidTesseractOcrService implements OcrService {
  @override
  Future<String> recognize({
    required String? filePath,
    required Uint8List bytes,
    String language = 'rus+eng',
  }) async {
    String pathToRead;
    File? tempFile;

    if (filePath != null &&
        filePath.isNotEmpty &&
        await File(filePath).exists()) {
      pathToRead = filePath;
    } else {
      final dir = await getTemporaryDirectory();
      tempFile = File(
        '${dir.path}/ocr_${DateTime.now().millisecondsSinceEpoch}.png',
      );
      await tempFile.writeAsBytes(bytes, flush: true);
      pathToRead = tempFile.path;
    }

    try {
      return await TesseractOcr.extractText(
        pathToRead,
        config: OCRConfig(
          language: language,
          engine: OCREngine.tesseract,
          options: const {
            TesseractConfig.pageSegMode: PageSegmentationMode.auto,
            TesseractConfig.preserveInterwordSpaces: '1',
          },
        ),
      );
    } finally {
      if (tempFile != null && await tempFile.exists()) {
        try {
          await tempFile.delete();
        } catch (_) {}
      }
    }
  }
}
