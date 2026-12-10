import 'dart:convert';

import '../../models/campus_action_error.dart';
import '../../models/campus_relationship.dart';
import '../../models/campus_run.dart';
import '../../models/game.dart';
import '../campus_catalog.dart';

sealed class CampusSocialCommand {
  const CampusSocialCommand();

  static CampusSocialCommand decode(Object? action, Json args, {
    required bool demo,
  }) {
    switch (action) {
      case 'renameCampusContact':
      case 'customizeCampusContact':
        final id = args['contactId'];
        final look = args['look'];
        final crush = args['isCrush'];
        return CustomizeCampusContact(
          id is String ? id : null,
          relationshipText(args['name'], 24),
          args.containsKey('role')
              ? (relationshipText(args['role'], 24) ?? '')
              : null,
          look is String ? look : null,
          crush is bool ? crush : null,
          CampusContactSpriteOverride.fromJson(args['sprite']),
        );
      case 'setRomancePartnerLimit':
        final limit = args['limit'];
        if (limit is int) return SetRomancePartnerLimit(limit);
        throw const CampusActionError('Choose a valid dating limit', '请选择有效的恋爱人数上限');
      case 'peerRelationship':
        return AdvanceCampusRelationship(
          args['person'] as String, args['choice'] as String,
        );
      case 'relationships':
        if (demo) {
          throw const CampusActionError(
            'Set campus relationships in a regular run', '请在正式生涯设置校园关系',
          );
        }
        final raw = args['settings'] as Map;
        return SetCampusRelationships(
          CampusRelationships.fromJson(raw),
          hasCustom: raw['custom'] != null,
          hasFacultyCustom: raw['facultyCustom'] != null,
          suppliedFacultyCustom: raw.containsKey('facultyCustom'),
        );
      default:
        throw const CampusActionError('Unknown campus action', '未知的校园操作');
    }
  }
}

final class CustomizeCampusContact extends CampusSocialCommand {
  const CustomizeCampusContact(
      this.id, this.name, this.role, this.look, this.crush, this.sprite);
  final String? id, name, role, look;
  final bool? crush;
  final CampusContactSpriteOverride? sprite;
}

final class SetRomancePartnerLimit extends CampusSocialCommand {
  const SetRomancePartnerLimit(this.limit);
  final int limit;
}

final class AdvanceCampusRelationship extends CampusSocialCommand {
  const AdvanceCampusRelationship(this.person, this.choice);
  final String person, choice;
}

final class SetCampusRelationships extends CampusSocialCommand {
  const SetCampusRelationships(
    this.relationships, {
    required this.hasCustom,
    required this.hasFacultyCustom,
    required this.suppliedFacultyCustom,
  });
  final CampusRelationships relationships;
  final bool hasCustom, hasFacultyCustom, suppliedFacultyCustom;
}

class CampusSocialHandler {
  const CampusSocialHandler._();

  static void apply(CampusRun run, CampusSocialCommand command) {
    switch (command) {
      case CustomizeCampusContact(:final id, :final name, :final role, :final look, :final crush, :final sprite):
        if (id == null ||
            name == null ||
            !(campusPeers.containsKey(id) ||
                campusRecurringContacts.containsKey(id) ||
                id == 'crush' ||
                run.crushIds.contains(id) ||
                run.socialNetwork.containsKey(id) ||
                run.contactNames.containsKey(id) ||
                run.studentHistory.containsKey(id) ||
                {
                  for (final course in {
                    ...run.enrolledCourseIds,
                    ...run.courses
                  })
                    'professor:${run.instructor(course).$2}',
                  for (final profKey in run.knownProfessors().keys)
                    'professor:$profKey',
                  for (final name in run.professorEncounters.values)
                    'professor:${name.$2}',
                  'professor:${run.contact(CampusBond.mentor).$2}',
                }.contains(id))) {
          throw const CampusActionError("Enter a character name between 1 and 24 characters", "请输入 1–24 个字符的人物名字");
        }
        run.applyContactCustomization(
          id,
          name: name,
          role: role,
          lookName: look,
          isCrush: crush,
          sprite: sprite,
        );
      case SetRomancePartnerLimit(:final limit):
        setCampusRomancePartnerLimit(run, limit);
      case AdvanceCampusRelationship(:final person, :final choice):
        choosePeerRelationship(run, person, choice);
      case SetCampusRelationships():
        final updated = command.relationships;
        if ((command.hasCustom &&
                updated.custom == null &&
                updated.facultyCustom == null) ||
            (command.hasFacultyCustom &&
                updated.facultyCustom?.bond != CampusBond.mentor)) {
          throw const CampusActionError("Enter a valid custom event", "请填写有效的自定义事件");
        }
        final current = run.relationships;
        final changed = jsonEncode(current.custom?.toJson()) !=
            jsonEncode(updated.custom?.toJson());
        if (changed && current.custom != null) {
          final id = 'relationCustom:${current.customRevision}';
          final previous = campusSharedEpisodes(run, current.custom!.bond)
              .where((episode) => episode.id == id)
              .firstOrNull;
          if (previous != null) run.completedCustomInvites[id] = previous;
        }
        // Older settings forms only submit the peer event.
        if (!command.suppliedFacultyCustom &&
            updated.facultyCustom == null) {
          updated.facultyCustom = current.facultyCustom;
        }
        final facultyChanged = jsonEncode(current.facultyCustom?.toJson()) !=
            jsonEncode(updated.facultyCustom?.toJson());
        run.relationships = updated
          ..affinity = Map.of(current.affinity)
          ..customRevision = current.customRevision + (changed ? 1 : 0)
          ..facultyRevision =
              current.facultyRevision + (facultyChanged ? 1 : 0);
    }
  }
}
