import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

Future<T> run<T>(FutureOr<T> Function() task, {required String debugName}) =>
    Isolate.run(task, debugName: debugName);

// Invalid UTF-8 is corrupt data, distinct from a missing file.
String? _readFile(File file) {
  if (!file.existsSync()) return null;
  try {
    return utf8.decode(file.readAsBytesSync());
  } on FormatException {
    return '';
  }
}

Future<T> read<T>(String path, T Function(Iterable<String?>) decode) async =>
    decode([File(path), File('$path.bak')].map(_readFile));

Future<void> write(String path, String snapshot, int nonce,
    bool Function(String?, String?) shouldRotate) async {
  final file = File(path);
  final backup = File('$path.bak');
  final temporary =
      File('$path.${DateTime.now().microsecondsSinceEpoch}.$nonce.tmp');
  await file.parent.create(recursive: true);
  try {
    await temporary.writeAsString(snapshot, flush: true);
    if (shouldRotate(_readFile(file), _readFile(backup))) {
      await file.rename(backup.path);
    }
    await temporary.rename(file.path);
  } catch (_) {
    if (await temporary.exists()) {
      try {
        await temporary.delete();
      } catch (_) {}
    }
    rethrow;
  }
}
