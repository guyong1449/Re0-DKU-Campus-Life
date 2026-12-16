@TestOn('browser')
library;

import 'package:dku_amcs_os_simulator/platform/portrait_io.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('temporary images copy into a persistent pack and rename atomically',
      () async {
    await initializePortraitStorage();
    final root = await Directory('/portraits').createTemp('pack_');
    final temp = await Directory.systemTemp.createTemp('pick_');
    final source = File('${temp.path}/照片.png');
    await source.writeAsBytes([1, 2, 3, 4]);
    final saved = await source.copy('${root.path}/avatar.png');
    await temp.delete(recursive: true);
    expect(source.existsSync(), isFalse);
    expect(saved.existsSync(), isTrue);
    expect(
        await saved.openRead().expand((chunk) => chunk).toList(), [1, 2, 3, 4]);
    final handle = await saved.open();
    expect(await handle.length(), 4);
    expect(await handle.read(2), [1, 2]);
    expect(await handle.read(4), [3, 4]);
    await handle.close();
    final library = File('${root.path}/library.json');
    await library.writeAsString('old');
    final updated = File('${library.path}.tmp');
    await updated.writeAsString('更新');
    await updated.rename(library.path);
    expect(updated.existsSync(), isFalse);
    expect(await library.readAsString(), '更新');
    await expectLater(
        updated.rename(library.path), throwsA(isA<FileSystemException>()));
    expect(await library.readAsString(), '更新');
    await root.delete(recursive: true);
    expect(saved.existsSync(), isFalse);
    await expectLater(saved.readAsBytes(), throwsA(isA<FileSystemException>()));
  });
}
