import '../../models/campus_action_error.dart';
import '../../models/campus_appearance.dart';
import '../../models/campus_run.dart';
import '../../models/game.dart';

import '../campus_achievement_engine.dart';

import '../campus_gameplay.dart';
import '../campus_weekly_rewards.dart';
import '../major_catalog.dart';
import '../campus_gameplay_action_rules.dart';

String? _text(Object? value) => value is String ? value : null;
List<String>? _courses(Object? value) =>
    value is List ? value.whereType<String>().toList() : null;
Map<String, ({String? professorName, CampusCustomPortrait? packPortrait})>
    _courseInstructors(Object? value) {
  if (value is! Map) return const {};
  final result =
      <String, ({String? professorName, CampusCustomPortrait? packPortrait})>{};
  for (final entry in value.entries) {
    final courseId = entry.key;
    final payload = entry.value;
    if (courseId is! String || payload is! Map) continue;
    final professorName = _text(payload['professorName']);
    final packRaw = payload['packPortrait'];
    final packPortrait = packRaw is Map
        ? CampusCustomPortrait.fromJson(Map<String, dynamic>.from(packRaw))
        : null;
    result[courseId] = (
      professorName: professorName,
      packPortrait: packPortrait,
    );
  }
  return result;
}

sealed class CampusLifecycleCommand {
  const CampusLifecycleCommand();

  static CampusLifecycleCommand decode(Object? action, Json args) =>
      switch (action) {
        'editCampusProfile' => EditCampusProfile(
            args['studentName'],
            args.containsKey('appearance') ? CampusAppearance.fromJson(args['appearance']) : null,
            args.containsKey('pronouns') ? CampusRun.validPronouns(args['pronouns']) : null,
            args.containsKey('gender') ? CampusRun.validGender(args['gender']) : null,
          ),
        'roguelikeCourses' || 'roguelikeEditCourses' => ChangeCampusCourses(
            _courses(args['courseIds']),
            action == 'roguelikeEditCourses',
            roommateId: _text(args['roommateId']),
            randomNewRoommate: args['randomNewRoommate'] == true,
          ),
        'assignCampusCourseInstructor' => AssignCourseInstructor(
            _text(args['courseId']),
            _text(args['professorName']),
            args['packPortrait'] is Map
                ? CampusCustomPortrait.fromJson(
                    Map<String, dynamic>.from(args['packPortrait'] as Map),
                  )
                : null,
          ),
        'roguelikeExtendSprint' => const ExtendCampusSprint(),
        'roguelikeSelectPrimaryEnding' => SelectCampusEnding(_text(args['itemId'])),
        _ => throw const CampusActionError('Unknown campus action', '未知的校园操作'),
      };
}

final class StartCampusRun {
  StartCampusRun.decode(Json args, {required this.demo})
      : slot = _text(args['slotId']),
        seed = args['seed'] as int?,
        weeks = args['campaignWeeks'] as int? ?? 24,
        name = (hasValue: args.containsKey('studentName'), value: args['studentName']),
        gender = CampusRun.validGender(args['gender']),
        pronouns = CampusRun.validPronouns(args['pronouns']),
        endingHints = demo ? true : args['endingHintsEnabled'] as bool? ?? true,
        goal = _text(args['goal']),
        appearance = !demo && args.containsKey('appearance')
            ? CampusAppearance.fromJson(args['appearance'])
            : null,
        major = _text(args['majorId']),
        trait = _text(args['traitId']),
        courses = _courses(args['courseIds']),
        courseInstructors = _courseInstructors(args['courseInstructors']);

  final bool demo, endingHints;
  final int? seed;
  final int weeks;
  final String gender, pronouns;
  final String? slot, goal, major, trait;
  final ({bool hasValue, Object? value}) name;
  final List<String>? courses;
  final Map<String, ({String? professorName, CampusCustomPortrait? packPortrait})>
      courseInstructors;
  final CampusAppearance? appearance;
}

final class EditCampusProfile extends CampusLifecycleCommand {
  const EditCampusProfile(this.name, this.appearance, this.pronouns, this.gender);
  final Object? name;
  final CampusAppearance? appearance;
  final String? pronouns, gender;
}

final class ChangeCampusCourses extends CampusLifecycleCommand {
  const ChangeCampusCourses(
    this.courses,
    this.optionalEdit, {
    this.roommateId,
    this.randomNewRoommate = false,
  });
  final List<String>? courses;
  final bool optionalEdit;
  final String? roommateId;
  final bool randomNewRoommate;
}

final class AssignCourseInstructor extends CampusLifecycleCommand {
  const AssignCourseInstructor(
    this.courseId,
    this.professorName,
    this.packPortrait,
  );
  final String? courseId;
  final String? professorName;
  final CampusCustomPortrait? packPortrait;
}

final class ExtendCampusSprint extends CampusLifecycleCommand {
  const ExtendCampusSprint();
}

final class SelectCampusEnding extends CampusLifecycleCommand {
  const SelectCampusEnding(this.id);
  final String? id;
}

class CampusLifecycleHandler {
  const CampusLifecycleHandler(this.catalog, this.now);
  final GameCatalog catalog;
  final int now;

  GameSave start(GameSave save, StartCampusRun command) {
    final demo = command.demo;
      final requestedSlot = command.slot;
      if (!demo && requestedSlot != null) {
        if (!GameSave.isValidCampusSlotId(requestedSlot)) {
          throw const CampusActionError("Select a valid save slot", "请选择有效的存档槽位");
        }
        save.syncActiveCampusSlot();
        save.activeCampusSlot = requestedSlot;
      }
      final seed = command.seed ?? now;
      final campaignWeeks = command.weeks;
      if (!demo && campaignWeeks != 7 && campaignWeeks != 24) {
        throw const CampusActionError("Select a valid campaign length", "请选择有效的游戏周数");
      }
      final created = demo
          ? CampusRun(seed, demo: true)
          : CampusRun.fresh(seed, campaignWeeks: campaignWeeks);
      if (demo) {
        save.campusDemo = created
          ..phase = CampusPhase.plan
          ..session = 6
          ..track = 'cs'
          ..courses = ['CS306'];
      } else {
        if (command.name.hasValue) {
          created.studentName = _studentName(command.name.value);
        }
        created
          ..gender = command.gender
          ..pronouns = command.pronouns
          ..endingHintsEnabled = command.endingHints;
        final goal = command.goal;
        if (const {'open', 'balanced', 'gpa', 'life', 'research', 'romance'}
            .contains(goal)) {
          created.goal = goal!;
        }
        if (command.appearance != null) {
          save.appearance = command.appearance!;
        }
        if (created.gender == 'unspecified') {
          created.gender = save.appearance.look.isWoman ? 'woman' : 'man';
        }
        created.roommateBySession.putIfAbsent(1, () => 'roommate');
        final majorId = command.major;
        final traitId = command.trait;
        final selectedCourses = command.courses;
        if (majorId != null || traitId != null || selectedCourses != null) {
          if (majorId == null ||
              !majorPacks.containsKey(majorId) ||
              traitId == null ||
              !const {
                'perfect_gpa',
                'tech_lover',
                'have_fun',
                'popular_maybe',
              }.contains(traitId) ||
              selectedCourses == null) {
            throw const CampusActionError("Choose a valid major, trait, and course load", "请选择有效的专业、性格与课程");
          }
          created.majorId = majorId;
          if (!isValidCourseSelection(
            majorId,
            selectedCourses,
            sessionIndex: 1,
            progress: created,
          )) {
            throw const CampusActionError("Choose a valid major, trait, and course load", "请选择有效的专业、性格与课程");
          }
          created
            ..traitId = traitId
            ..enrolledCourseIds = selectedCourses.toList();
          CampusRoguelikeEngine.initializeNewRun(created);
          for (final entry in command.courseInstructors.entries) {
            if (!created.enrolledCourseIds.contains(entry.key) ||
                !campusCourseCatalog.containsKey(entry.key)) {
              continue;
            }
            created.assignCourseInstructor(
              entry.key,
              entry.value.professorName,
              packPortrait: entry.value.packPortrait,
            );
          }
        }
        final snapshots = save.campusAchievementState['runSnapshots'] as Map?;
        final prefix = 'campus:${save.activeCampusSlot}:$seed:$now';
        var ordinal = 0;
        while (snapshots?.containsKey('$prefix:$ordinal') == true) {
          ordinal++;
        }
        created.achievementRunId = '$prefix:$ordinal';
        syncAchievementState(save, created, catalog);
        CampusActionRules.applyMoneyDelta(
          created,
          AchievementBonusSnapshot.fromRun(created)
              .points(AchievementBonusKind.startingMoney),
          countAsEarned: false,
        );
        initializeWeeklyRewardTracking(created);
        save.campus = created;
        save.syncActiveCampusSlot();
      }
      return save;
  }

  static void apply(GameSave save, CampusRun run, CampusLifecycleCommand command, {required bool demo}) {
    switch (command) {
      case EditCampusProfile():
        if (demo) throw const CampusActionError("Edit your profile in a regular run", "请在正式生涯修改人物档案");
        run.studentName = _studentName(command.name);
        if (command.appearance != null) {
          save.appearance = command.appearance!;
        }
        if (command.pronouns != null) {
          run.pronouns = command.pronouns!;
        }
        if (command.gender != null) {
          run.gender = command.gender!;
        } else if (command.appearance != null &&
            run.gender == 'unspecified') {
          run.gender = save.appearance.look.isWoman ? 'woman' : 'man';
        }
        run.ensureActiveRoommateMatchesPlayerGender();
      case ChangeCampusCourses():
        final optionalEdit = command.optionalEdit;
        if (demo ||
            !(optionalEdit
                ? run.canEditCurrentCourses
                : run.courseSelectionOpen)) {
          throw const CampusActionError("No course change is needed right now", "当前不需要重选课程");
        }
        final selectedCourses = command.courses;
        if (selectedCourses == null ||
            !isValidCourseSelection(
              run.majorId,
              selectedCourses,
              sessionIndex: run.sessionIndex,
              progress: run,
            )) {
          throw const CampusActionError("Stay within this session’s credit limit", "请在当前学分上限内选课");
        }
        final isNewTermSelection = run.courseSelectionOpen;
        if (command.randomNewRoommate || command.roommateId != null) {
          if (!isNewTermSelection) {
            throw const CampusActionError(
              'Roommate can only be changed at the start of a new session',
              '只能在每学期换课时更换舍友',
            );
          }
          run.bindRoommateForSession(
            session: run.sessionIndex,
            friendId: command.roommateId,
            randomNew: command.randomNewRoommate,
          );
        } else if (isNewTermSelection) {
          run.bindRoommateForSession(session: run.sessionIndex);
        }
        run
          ..enrolledCourseIds = selectedCourses.toList()
          ..counters.courseSelectionRequired = false;
      case AssignCourseInstructor(
          :final courseId,
          :final professorName,
          :final packPortrait,
        ):
        if (demo) {
          throw const CampusActionError(
            'Assign instructors in a regular run',
            '请在正式生涯指定授课教授',
          );
        }
        final cid = courseId?.trim();
        if (cid == null || !campusCourseCatalog.containsKey(cid)) {
          throw const CampusActionError(
            'Choose a valid course',
            '请选择有效的课程',
          );
        }
        run.assignCourseInstructor(
          cid,
          professorName,
          packPortrait: packPortrait,
        );
      case ExtendCampusSprint():
        CampusRoguelikeEngine.extendSprintToFullCampaign(run);
      case SelectCampusEnding(:final id):
        final endingId = id;
        if (endingId != null && endingId.isNotEmpty) {
          run.primaryEndingOverrideId = endingId;
        }
    }
  }

  static String _studentName(Object? value) =>
      CampusRun.validStudentName(value) ??
      (throw const CampusActionError("Enter a name between 1 and 24 characters", "请输入 1 到 24 个字符的姓名"));
}
