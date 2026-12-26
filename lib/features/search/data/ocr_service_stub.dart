import 'dart:typed_data';

abstract class OcrService {
  Future<String> recognize({
    required String? filePath,
    required Uint8List bytes,
    String language = 'rus+eng',
  });
}

OcrService createOcrService() => _StubOcrService();

class _StubOcrService implements OcrService {
  @override
  Future<String> recognize({
    required String? filePath,
    required Uint8List bytes,
    String language = 'rus+eng',
  }) async {
    return '';
  }
}
