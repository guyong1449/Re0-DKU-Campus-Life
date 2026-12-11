import 'dart:convert';

import '../../models/campus_action_error.dart';
import '../../models/campus_appearance.dart';
import '../campus_character_rosters.dart';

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
        final id = args['contactId'] ?? args['id'];
        return CustomizeCampusContact(
          id is String ? id : null,
          CampusContactPatch.fromJson(args),
        );
      case 'resetCampusContact':
        final id = args['contactId'] ?? args['id'];
        return ResetCampusContact(id is String ? id : null);
      case 'clearAllCampusContactCustomizations':
        return const ClearAllCampusContactCustomizations();
      case 'batchMapProfessors':
        final rawMappings = args['mappings'];
        final mappings = <({String id, CampusContactPatch patch})>[];
        if (rawMappings is List) {
          for (final item in rawMappings) {
            if (item is Map) {
              final map = Map<String, dynamic>.from(item);
              final rawId = map['contactId'] ?? map['id'];
              if (rawId is String && rawId.trim().isNotEmpty) {
                mappings.add((
                  id: rawId.trim(),
                  patch: CampusContactPatch.fromJson(map),
                ));
              }
            }
          }
        }
        return BatchMapProfessors(mappings);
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
  const CustomizeCampusContact(this.id, this.patch);
  final String? id;
  final CampusContactPatch patch;
}

final class ResetCampusContact extends CampusSocialCommand {
  const ResetCampusContact(this.id);
  final String? id;
}

final class ClearAllCampusContactCustomizations extends CampusSocialCommand {
  const ClearAllCampusContactCustomizations();
}

final class BatchMapProfessors extends CampusSocialCommand {
  const BatchMapProfessors(this.mappings);
  final List<({String id, CampusContactPatch patch})> mappings;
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
      case CustomizeCampusContact(:final id, :final patch):
        final trimmedName = patch.name?.trim();
        if (trimmedName != null &&
            trimmedName.isNotEmpty &&
            relationshipText(trimmedName, 24) == null) {
          throw const CampusActionError(
            "Enter a character name between 1 and 24 characters",
            "请输入 1–24 个字符的人物名字",
          );
        }
        final canonical =
            id == null ? null : CampusRun.canonicalContactId(id);
        final isKnownProfessor = canonical != null &&
            canonical.startsWith('professor:') &&
            canonical.length > 10;
        if (id == null || (!isKnownProfessor && !(campusPeers.containsKey(id) || campusRecurringContacts.containsKey(id) || (canonical != null && CampusClassmateRoster.isDynamicRoommateSlot(canonical)) || id == 'crush' || run.crushIds.contains(id) || run.socialNetwork.containsKey(id) || run.contactNames.containsKey(id) || run.studentHistory.containsKey(id) || { for (final course in {...run.enrolledCourseIds, ...run.courses}) 'professor:${run.instructor(course).$2}', for (final profKey in run.knownProfessors().keys) 'professor:$profKey', for (final name in run.professorEncounters.values) 'professor:${name.$2}', 'professor:${run.contact(CampusBond.mentor).$2}', }.contains(id)))) {
          throw const CampusActionError(
            'Choose a valid character to customize',
            '请选择有效的人物进行设置',
          );
        }
        if (canonical != null &&
            run.playerIsWoman != null &&
            run.isCurrentRoommate(canonical)) {
          final requestedGender = patch.gender?.trim();
          if (requestedGender == 'man' || requestedGender == 'woman') {
            final requestedWoman = requestedGender == 'woman';
            if (requestedWoman != run.playerIsWoman) {
              throw const CampusActionError(
                'Your roommate must stay the same gender as you',
                '当前舍友必须与玩家保持同性别',
              );
            }
          }
          final requestedLook = patch.lookName?.trim();
          if (requestedLook != null && requestedLook.isNotEmpty) {
            for (final look in CampusPortraitLook.values) {
              if (look.name == requestedLook &&
                  look.isWoman != run.playerIsWoman) {
                throw const CampusActionError(
                  'Your roommate must stay the same gender as you',
                  '当前舍友必须与玩家保持同性别',
                );
              }
            }
          }
        }
        run.applyContactPatch(id, patch);
      case ResetCampusContact(:final id):
        if (id == null || id.trim().isEmpty) {
          throw const CampusActionError(
            'Choose a character to restore',
            '请选择要还原的人物',
          );
        }
        CampusPersonRegistry(run).clearContactCustomizations(id);
      case ClearAllCampusContactCustomizations():
        CampusPersonRegistry(run).clearAllContactCustomizations();
      case BatchMapProfessors(:final mappings):
        if (mappings.isEmpty) {
          throw const CampusActionError(
            'No professor mappings selected',
            '未选择任何教授映射',
          );
        }
        for (final entry in mappings) {
          final canonical = CampusRun.canonicalContactId(entry.id);
          if (!canonical.startsWith('professor:') || canonical.length <= 10) {
            continue;
          }
          final safePatch = CampusContactPatch(
            name: preferredProfessorPackName(entry.patch.name),
            gender: entry.patch.gender,
            sprite: entry.patch.sprite,
          );
          run.applyContactPatch(canonical, safePatch);
        }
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
