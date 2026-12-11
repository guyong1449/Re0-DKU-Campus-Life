import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../workers/storage_isolate.dart';
import '../game_controller.dart';
import '../language.dart';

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
        final saved = await _storage.invokeMethod<bool>('exportBackup', {
          'bytes': bytes,
          'name': 'AMCS-save-$date.json',
        });
        if (saved == true) _feedback('Backup exported.', '已导出全部存档。');
        return;
      }
      final bytes = await _storage.invokeMethod<Uint8List>('importBackup');
      if (bytes == null || !mounted) return;
      final incoming = await StorageWorker.readBackup(bytes);
      if (!mounted) return;
      final count = incoming.campusSlots.length;
      final name = incoming.studentName.trim();
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialog) => AlertDialog(
          title: Text(dialog.choose('Overwrite local saves?', '覆盖本机存档？')),
          content: Text(dialog.choose(
            'This backup contains $count saves${name.isEmpty ? '' : ' · $name'}. '
                'It will replace all local slots, achievements and settings. '
                '${current == null ? '' : 'To keep your current progress, cancel and export it first.'}',
            '备份中有 $count 个存档${name.isEmpty ? '' : ' · $name'}。'
                '导入会替换本机所有存档、成就和设置。'
                '${current == null ? '' : '想保留现有进度可以先取消并导出。'}',
          )),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialog, false),
              child: Text(dialog.choose('Cancel', '取消')),
            ),
            FilledButton(
              key: const ValueKey('campus-save-confirm-restore'),
              onPressed: () => Navigator.pop(dialog, true),
              child: Text(dialog.choose('Overwrite', '覆盖存档')),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;
      if (await controller.restoreBackup(incoming, expected: current)) {
        _feedback('Backup restored.', '已恢复备份。');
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
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      children: [
        if (widget.controller.save != null)
          OutlinedButton.icon(
            key: const ValueKey('campus-save-export'),
            onPressed: enabled ? () => _transfer(importing: false) : null,
            icon: const Icon(Icons.upload_file_outlined, size: 17),
            label: Text(context.choose('Export saves', '导出存档')),
          ),
        OutlinedButton.icon(
          key: const ValueKey('campus-save-import'),
          onPressed: enabled && widget.controller.canRestoreBackup
              ? () => _transfer(importing: true)
              : null,
          icon: const Icon(Icons.download_outlined, size: 17),
          label: Text(context.choose('Import saves', '导入存档')),
        ),
      ],
    );
  }
}
