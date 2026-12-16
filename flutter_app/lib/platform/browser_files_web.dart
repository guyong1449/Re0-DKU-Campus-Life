import 'dart:async';
import 'dart:js_interop';
import 'dart:typed_data';
import 'package:web/web.dart' as web;

Future<Uint8List?> pickBrowserFile(
    {required String accept, required int maxBytes}) async {
  final picked = await pickBrowserFiles(
    accept: accept,
    maxBytes: maxBytes,
    maxFiles: 1,
  );
  return picked.isEmpty ? null : picked.single.bytes;
}

/// Checks every file's size before allocating any buffers.
Future<List<({String name, Uint8List bytes})>> pickBrowserFiles({
  required String accept,
  required int maxBytes,
  required int maxFiles,
}) async {
  if (maxFiles < 1) throw ArgumentError.value(maxFiles, 'maxFiles');
  final input = web.HTMLInputElement()
    ..type = 'file'
    ..accept = accept
    ..multiple = maxFiles > 1
    ..hidden = true.toJS;
  final selection = Completer<web.FileList?>();
  void finish(web.FileList? files) {
    if (!selection.isCompleted) selection.complete(files);
  }

  input.onchange = ((web.Event _) => finish(input.files)).toJS;
  input.addEventListener('cancel', ((web.Event _) => finish(null)).toJS);
  web.document.body!.append(input);
  try {
    input.click();
    final files = await selection.future;
    if (files == null) return [];
    if (files.length > maxFiles) throw const FormatException('Too many files.');
    final chosen = [for (var i = 0; i < files.length; i++) files.item(i)!];
    if (chosen.any((file) => file.size > maxBytes)) {
      throw const FormatException('File too large.');
    }
    return [
      for (final file in chosen)
        (
          name: file.name,
          bytes: (await file.arrayBuffer().toDart).toDart.asUint8List()
        ),
    ];
  } finally {
    input.remove();
  }
}

void downloadBrowserFile(Uint8List bytes, String name, String mimeType) {
  final blob = web.Blob([bytes.toJS].toJS, web.BlobPropertyBag(type: mimeType));
  final url = web.URL.createObjectURL(blob);
  final link = web.HTMLAnchorElement()
    ..href = url
    ..download = name
    ..hidden = true.toJS;
  web.document.body!.append(link);
  try {
    link.click();
  } finally {
    link.remove();
    Timer(const Duration(seconds: 30), () => web.URL.revokeObjectURL(url));
  }
}
