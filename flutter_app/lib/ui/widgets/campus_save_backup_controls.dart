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
        if (saved == true) _feedback('Exported.', '已导出。');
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
          title: Text(dialog.choose('Restore backup?', '覆盖本机存档？')),
          content: Text(dialog.choose(
            'Replace local saves with $count saves${name.isEmpty ? '' : ' · $name'}?',
            '导入含 $count 个存档${name.isEmpty ? '' : ' · $name'}，会覆盖当前本机存档。',
            // 1
            //
            //
            //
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
    final style = OutlinedButton.styleFrom(visualDensity: VisualDensity.compact, minimumSize: const Size(0, 32), padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6), textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)));
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      children: [
        if (widget.controller.save != null)
          OutlinedButton.icon(
            key: const ValueKey('campus-save-export'), style: style,
            onPressed: enabled ? () => _transfer(importing: false) : null,
            icon: const Icon(Icons.upload_file_outlined, size: 15),
            label: Text(context.choose('Export', '导出')),
          ),
        OutlinedButton.icon(
          key: const ValueKey('campus-save-import'), style: style,
          onPressed: enabled && widget.controller.canRestoreBackup
              ? () => _transfer(importing: true)
              : null,
          icon: const Icon(Icons.download_outlined, size: 15),
          label: Text(context.choose('Import', '导入')),
        ),
      ],
    );
  }
}
