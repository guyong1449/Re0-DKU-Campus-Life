import 'dart:convert';
import 'dart:io';

import 'package:image/image.dart' as img;

import 'package:dku_amcs_os_simulator/domain/services/campus_photo_outfit.dart';

Future<void> main(List<String> args) async {
  final files = Directory(args.single)
      .listSync()
      .whereType<File>()
      .where((f) => f.path.endsWith('.campuspack'))
      .toList()
    ..sort((a, b) => a.path.compareTo(b.path));
  final edits = <String, Object>{};
  final ids = <String>{};
  for (final f in files) {
    final pack = jsonDecode(await f.readAsString());
    for (final entry in pack['entries']) {
      final id = entry['id'] as String;
      if (!ids.add(id)) throw StateError('Duplicate ID $id');
      final bust = img.decodePng(base64Decode(entry['bust']))!;
      final rgba = img
          .copyResize(bust,
              width: 48, height: 64, interpolation: img.Interpolation.average)
          .getBytes(order: img.ChannelOrder.rgba);
      final outfit = detectPhotoOutfit(rgba);
      if (outfit != null) {
        edits[id] = {
          'clothes': outfit.clothes,
          'shirtColorHex': outfit.shirt,
          'collarColorHex': outfit.collar
        };
      }
    }
  }
  if (ids.length != 239) {
    throw StateError('Expected 239 people, got ${ids.length}');
  }
  final out = File('build/web-qa/faculty-clothes.json');
  await out.parent.create(recursive: true);
  await out.writeAsString(jsonEncode(edits));
  stdout.writeln('${edits.length} changes for ${ids.length} people');
}
