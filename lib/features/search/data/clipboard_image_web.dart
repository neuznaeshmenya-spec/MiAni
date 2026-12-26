import 'dart:js_interop';
import 'dart:typed_data';
import 'package:web/web.dart' as web;

bool get supportsClipboardImagePaste => true;

/// Reads an image blob from the browser clipboard API (Safari/Chrome/Firefox).
Future<Uint8List?> readImageFromClipboard() async {
  try {
    final clipboard = web.window.navigator.clipboard;
    final items = await clipboard.read().toDart;
    for (final item in items.toDart) {
      final types = item.types.toDart;
      for (final typeJs in types) {
        final type = typeJs.toDart;
        if (type.startsWith('image/')) {
          final blob = await item.getType(type).toDart;
          final buffer = await blob.arrayBuffer().toDart;
          return buffer.toDart.asUint8List();
        }
      }
    }
  } catch (_) {
    return null;
  }
  return null;
}
