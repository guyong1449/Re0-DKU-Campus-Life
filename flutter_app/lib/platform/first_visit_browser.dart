import 'dart:js_interop';

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:web/web.dart' as web;

import '../domain/models/campus_appearance.dart';
import '../domain/models/campus_run.dart';
import '../domain/models/game.dart';
import '../workers/save_repository.dart';
import '../workers/storage_isolate.dart';
import '../workers/storage_web.dart' as storage;
import 'first_visit.dart' show FirstVisit;

@JS('campusFirstVisit')
external JSPromise<JSObject?>? get _welcome;

Future<FirstVisit?> firstVisit() async {
  final pending = _welcome;
  if (pending == null) return null;
  web.window.dispatchEvent(web.Event('campus-engine-ready'));
  try {
    final data = (await pending.toDart)?.dartify();
    if (data is! Map) return null;
    final language = data['language'] == 'en' ? 'en' : 'zh';
    final play = data['play'] == true;
    if (!play && language == GameSave.defaultLanguage) return null;
    final weeks = data['weeks'] == 24 ? 24 : 7;
    final name = CampusRun.validStudentName(data['name']) ?? 'Alex';
    final look = CampusPortraitLook.values
        .where((look) => look.name == data['look'])
        .firstOrNull;
    const defaults = CampusAppearance();
    final appearance = look == null || look == defaults.look
        ? defaults
        : defaults.withPortrait(look);

    // The normal Start action records the notice before opening the studio.
    // Claim only a truly empty profile. Another tab may have played or imported
    // since this tab first displayed the form. Boot reads the winning save.
    final profile = GameSave()
      ..language = language
      ..seenAiNotice = play;
    return FirstVisit(
      profile: profile,
      play: play,
      weeks: weeks,
      name: name,
      appearance: appearance,
      create: (save) => storage.createIfAbsent(
        LocalFileSaveRepository.webPath,
        StorageWorker.encodeSnapshot(save),
      ),
    );
  } catch (error) {
    // The regular boot path owns storage errors, recovery and backup handling.
    debugPrint('Cannot open the first visit form: $error');
    return null;
  }
}
