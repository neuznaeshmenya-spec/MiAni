import 'dart:js_interop';
import 'dart:typed_data';
import 'package:tesseract_ocr/ocr_engine_config.dart';
import 'package:tesseract_ocr/tesseract_ocr.dart';
import 'package:web/web.dart' as web;

abstract class OcrService {
  Future<String> recognize({
    required String? filePath,
    required Uint8List bytes,
    String language = 'rus+eng',
  });
}

OcrService createOcrService() => _WebTesseractOcrService();

/// Web Tesseract.js WASM OCR service using bundled `rus+eng` traineddata.
class _WebTesseractOcrService implements OcrService {
  @override
  Future<String> recognize({
    required String? filePath,
    required Uint8List bytes,
    String language = 'rus+eng',
  }) async {
    final blob = web.Blob(
      [bytes.toJS].toJS,
      web.BlobPropertyBag(type: 'image/png'),
    );
    final objectUrl = web.URL.createObjectURL(blob);
    try {
      return await TesseractOcr.extractText(
        objectUrl,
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
      web.URL.revokeObjectURL(objectUrl);
    }
  }
}
