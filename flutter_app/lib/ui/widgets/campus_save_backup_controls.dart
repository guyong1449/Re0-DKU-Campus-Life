import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../platform/browser_files.dart';
import '../../workers/storage_isolate.dart';
import '../game_controller.dart';
import '../language.dart';
import '../theme.dart' show campusFontFallback;

class CampusSaveBackupControls extends StatefulWidget {
  const CampusSaveBackupControls({super.key, required this.controller});

  final GameController controller;

  @override
  State<CampusSaveBackupControls> createState() =>
      _CampusSaveBackupControlsState();
}

class _CampusSaveBackupControlsState extends State<CampusSaveBackupControls> {
  static const _storage = MethodChannel('edu.dku.cs306/storage');
  bool _working = false;

  void _feedback(String en, String zh) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(context.choose(en, zh))));
  }

  Future<void> _transfer({required bool importing}) async {
    final controller = widget.controller;
    final current = controller.save;
    if (_working ||
        controller.busy ||
        (importing && !controller.canRestoreBackup)) {
      return;
    }
    setState(() => _working = true);
    try {
      if (!importing) {
        if (current == null) return;
        final bytes = await StorageWorker.exportBackup(current);
        final date = DateTime.now().toIso8601String().substring(0, 10);
        final name = 'AMCS-save-$date.json';
        if (kIsWeb) {
          downloadBrowserFile(bytes, name, 'application/json');
          _feedback(
            'Downloading all saves. Export custom portraits separately.',
            '正在下载全部存档。自定义立绘请另存为角色包。',
          );
          return;
        }
        final saved = await _storage.invokeMethod<bool>('exportBackup', {
          'bytes': bytes,
          'name': name,
        });
        if (saved == true) _feedback('Exported.', '已导出。');
        return;
      }
      final bytes = kIsWeb
          ? await pickBrowserFile(
              accept: '.json,application/json',
              maxBytes: 32 * 1024 * 1024,
            )
          : await _storage.invokeMethod<Uint8List>('importBackup');
      if (bytes == null || !mounted) return;
      final incoming = await StorageWorker.readBackup(bytes);
      if (!mounted) return;
      final count = incoming.campusSlots.length;
      final name = incoming.studentName.trim();
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialog) => AlertDialog(
          title: Text(kIsWeb
              ? dialog.choose('Import all saves?', '导入全部存档？')
              : dialog.choose('Restore backup?', '覆盖本机存档？')),
          content: Text(kIsWeb
              ? dialog.choose(
                  'This backup ($count saves${name.isEmpty ? '' : ' · $name'}) will replace all saves and game settings in this browser. Reselect custom portraits in the library after importing.',
                  '这份备份（$count 个存档${name.isEmpty ? '' : ' · $name'}）会覆盖当前浏览器中的全部存档和游戏设置。导入后请在图库重新选择自定义立绘。',
                )
              : dialog.choose(
                  'Replace local saves with $count saves${name.isEmpty ? '' : ' · $name'}? Reapply custom portraits from your library after importing.',
                  '将用这 $count 个存档${name.isEmpty ? '' : ' · $name'} 覆盖本机进度。导入后需在图库重新选择自定义立绘。',
                )),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialog, false),
              child: Text(dialog.choose('Cancel', '取消')),
            ),
            FilledButton(
              key: const ValueKey('campus-save-confirm-restore'),
              onPressed: () => Navigator.pop(dialog, true),
              child: Text(dialog.choose('Overwrite', '覆盖')),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;
      if (await controller.restoreBackup(incoming, expected: current)) {
        _feedback('Restored.', '已导入。');
      } else {
        _feedback('Could not restore the backup. Try again.', '恢复失败。请重试。');
      }
    } on SaveFromNewerVersionError {
      _feedback(
          'This backup requires a newer game version.', '请用更新的游戏版本导入这份备份。');
    } on FormatException {
      _feedback(
          'This file is not a compatible game backup.', '这个文件不是可读取的游戏备份。');
    } catch (_) {
      if (importing) {
        _feedback('Could not open the backup file.', '打不开这份备份。');
      } else {
        _feedback('Could not export the backup.', '导出备份失败。');
      }
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final enabled = !_working && !widget.controller.busy;
    final style = OutlinedButton.styleFrom(
        visualDensity: VisualDensity.compact,
        minimumSize: const Size(0, 32),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        textStyle: const TextStyle(
            fontFamilyFallback: campusFontFallback,
            fontSize: 12,
            fontWeight: FontWeight.w500),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)));
    final controls = Wrap(
      spacing: 8,
      runSpacing: 4,
      children: [
        if (widget.controller.save != null)
          OutlinedButton.icon(
            key: const ValueKey('campus-save-export'),
            style: style,
            onPressed: enabled ? () => _transfer(importing: false) : null,
            icon: const Icon(
                kIsWeb ? Icons.download_outlined : Icons.upload_file_outlined,
                size: 15),
            label: Text(kIsWeb
                ? context.choose('Export saves', '导出存档')
                : context.choose('Export', '导出')),
          ),
        OutlinedButton.icon(
          key: const ValueKey('campus-save-import'),
          style: style,
          onPressed: enabled && widget.controller.canRestoreBackup
              ? () => _transfer(importing: true)
              : null,
          icon: const Icon(
              kIsWeb ? Icons.upload_outlined : Icons.download_outlined,
              size: 15),
          label: Text(kIsWeb
              ? context.choose('Import saves', '导入存档')
              : context.choose('Import', '导入')),
        ),
      ],
    );
    if (!kIsWeb || widget.controller.save == null) return controls;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.choose(
            'Progress is saved in this browser after each action.',
            '每次行动后，进度会自动保存在当前浏览器。',
          ),
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 6),
        controls,
      ],
    );
  }
}
