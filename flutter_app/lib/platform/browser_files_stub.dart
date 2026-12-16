import 'dart:typed_data';

Future<Uint8List?> pickBrowserFile(
        {required String accept, required int maxBytes}) =>
    throw UnsupportedError('Browser file picker requires a browser.');

void downloadBrowserFile(Uint8List bytes, String name, String mimeType) =>
    throw UnsupportedError('Browser download requires a browser.');

Future<List<({String name, Uint8List bytes})>> pickBrowserFiles({
  required String accept,
  required int maxBytes,
  required int maxFiles,
}) =>
    throw UnsupportedError('Browser file picker requires a browser.');
