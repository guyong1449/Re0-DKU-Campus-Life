import 'dart:async';
import 'dart:js_interop';
import 'dart:typed_data';
import 'package:web/web.dart' as web;

Future<Uint8List?> pickBrowserFile(
    {required String accept, required int maxBytes}) async {
  final input = web.HTMLInputElement()
    ..type = 'file'
    ..accept = accept
    ..hidden = true.toJS;
  final selection = Completer<web.File?>();
  void finish(web.File? file) {
    if (!selection.isCompleted) selection.complete(file);
  }

  input.onchange = ((web.Event _) => finish(input.files?.item(0))).toJS;
  input.addEventListener('cancel', ((web.Event _) => finish(null)).toJS);
  web.document.body!.append(input);
  try {
    input.click();
    final file = await selection.future;
    if (file == null) return null;
    if (file.size > maxBytes) throw const FormatException('File too large.');
    return (await file.arrayBuffer().toDart).toDart.asUint8List();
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
