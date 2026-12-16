import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../domain/models/game.dart';
import 'storage_isolate.dart';

abstract interface class SaveRepository {
  Future<GameSave> load();
  Future<void> save(GameSave state);
}

class LocalFileSaveRepository implements SaveRepository {
  static const webPath = 'amcs-save.json';
  static const _storage = MethodChannel('edu.dku.cs306/storage');
  String? _path;

  Future<String> _resolvePath() async {
    if (kIsWeb) return webPath;
    if (_path case final path?) return path;
    final directory = await _storage.invokeMethod<String>('filesDirectory');
    if (directory == null) {
      throw StateError('Local save directory is unavailable.');
    }
    return _path = '$directory/amcs-save.json';
  }

  @override
  Future<GameSave> load() async => StorageWorker.load(await _resolvePath());

  @override
  Future<void> save(GameSave state) async =>
      StorageWorker.write(await _resolvePath(), state);
}

class InMemorySaveRepository implements SaveRepository {
  InMemorySaveRepository([GameSave? initial])
      : _snapshot = jsonEncode((initial ?? GameSave()).toJson());

  String _snapshot;

  @override
  Future<GameSave> load() async =>
      GameSave.fromJson(jsonDecode(_snapshot) as Json);

  @override
  Future<void> save(GameSave state) async {
    _snapshot = jsonEncode(state.toJson());
  }
}
