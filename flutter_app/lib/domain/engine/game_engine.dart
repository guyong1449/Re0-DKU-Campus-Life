import '../models/campus_action_error.dart';
import '../models/campus_appearance.dart';
import '../models/campus_run.dart';
import '../models/game.dart';
import 'campus_execution.dart';
import 'campus_gameplay_models.dart';

enum GameAction {
  campus,
  aiNotice,
  studentName,
  language,
  appearance,
  lounge,
}

class GameEngine {
  final GameCatalog catalog;
  final int nowMs;
  GameEngine(this.catalog, this.nowMs);

  GameSave apply(GameSave save, GameAction action,
      [Json args = const {},
      void Function(CampusActionMetrics)? onActionSettled]) {
    if (action == GameAction.campus) {
      return applyCampusAction(catalog, nowMs, save, args, onActionSettled);
    }
    return applySettings(save, action, args);
  }

  static GameSave applySettings(GameSave save, GameAction action, Json args) {
    switch (action) {
      case GameAction.campus:
        throw ArgumentError.value(action, 'action');
      case GameAction.aiNotice:
        save.seenAiNotice = true;
      case GameAction.studentName:
        final name = CampusRun.validStudentName(args['studentName']);
        if (name == null) {
          throw const CampusActionError("Enter a name between 1 and 24 characters", "请输入 1 到 24 个字符的名字");
        }
        save.studentName = name;
      case GameAction.lounge:
        if (args.containsKey('loungeResidentIds')) {
          save.loungeResidentIds =
              GameSave.validLoungeResidentIds(args['loungeResidentIds']);
        }
        if (args.containsKey('loungeBackdropId')) {
          save.loungeBackdropId =
              GameSave.validLoungeKey(args['loungeBackdropId']);
        }
        if (args.containsKey('loungeActivityOverride')) {
          save.loungeActivityOverride =
              GameSave.validLoungeKey(args['loungeActivityOverride']);
        }
        if (args.containsKey('loungeExpressionOverride')) {
          save.loungeExpressionOverride =
              GameSave.validLoungeKey(args['loungeExpressionOverride']);
        }
        if (args.containsKey('loungeFxOverride')) {
          save.loungeFxOverride =
              GameSave.validLoungeKey(args['loungeFxOverride']);
        }
      case GameAction.language:
        final language = args['language'];
        if (language != 'zh' && language != 'en') {
          throw const CampusActionError(
            'Choose a supported language',
            '请选择受支持的语言',
          );
        }
        save.language = language as String;
      case GameAction.appearance:
        save.appearance = CampusAppearance.fromJson(args['appearance']);
        if (save.campus != null && save.campus!.gender == 'unspecified') {
          save.campus!.gender = save.appearance.look.isWoman ? 'woman' : 'man';
        }
    }
    return save;
  }
}
