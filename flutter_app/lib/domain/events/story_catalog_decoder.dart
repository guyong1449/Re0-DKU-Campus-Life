import '../engine/campus_activity_tab_map.dart';
import '../models/campus_content_tag.dart';
import '../models/campus_dialogue.dart';
import '../models/campus_person.dart' show isCampusSceneOnlyActorKey;
import 'campus_story_event.dart';
import 'queued_story.dart';
import 'scheduled_story.dart';
import 'story_eligibility.dart';

typedef AuthoredCampusStories = ({
  List<QueuedCampusStory> queued,
  List<ScheduledCampusStory> scheduled,
});

AuthoredCampusStories decodeCampusStories(List<Map<String, dynamic>> rows) {
  final ids = <String>{};
  final queued = <QueuedCampusStory>[];
  final scheduled = <ScheduledCampusStory>[];
  for (final row in rows) {
    final id = row['id'] as String;
    if (id.isEmpty || !ids.add(id)) {
      throw FormatException('Empty or duplicate campus story ID: $id');
    }
    final title = _copy(row['title']);
    final opening = _copy(row['opening']);
    final cast = _cast(row['cast'] as Map<String, dynamic>);
    final temporary =
        cast is CampusRoleStoryCast && isCampusSceneOnlyActorKey(cast.styleKey);
    if (temporary &&
        (cast.name == null ||
            cast.name!.$1.trim().isEmpty ||
            cast.name!.$2.trim().isEmpty ||
            row['role'] != null)) {
      throw FormatException('Temporary actor must declare its bilingual name in cast for $id');
    }
    final tags = Set<CampusContentTag>.unmodifiable(
        _strings(row['tags']).map(CampusContentTag.values.byName));
    switch ((row['kind'], row['order'])) {
      case ('queued', int index) when index == queued.length:
        final source = row['dialogue'] as Map<String, dynamic>;
        if (temporary &&
            const ['contactId', 'speakerNameEn', 'speakerNameZh']
                .any(source.containsKey)) {
          throw FormatException('Temporary actor has a second speaker definition for $id');
        }
        final dialogue = DialogueScene.fromJson({
          ...source,
          if (cast case CampusRoleStoryCast(name: (final en, final zh))) ...{
            'speakerNameEn': en,
            'speakerNameZh': zh,
          },
        });
        if (dialogue.sceneId != id ||
            dialogue.choices.isEmpty ||
            dialogue.choices.map((choice) => choice.choiceId).toSet().length !=
                dialogue.choices.length) {
          throw FormatException('Invalid scene or choice keys for $id');
        }
        if (cast is CampusDialogueStoryCast &&
            (dialogue.contactId == null ||
                dialogue.contactId!.trim().isEmpty ||
                isCampusSceneOnlyActorKey(dialogue.contactId!))) {
          throw FormatException('Dialogue cast must refer to a roster contact for $id');
        }
        final deadline = row['deadlineWeeks'] as int? ?? 1;
        if (deadline != 1 && deadline != 2) {
          throw FormatException('Invalid deadline for $id');
        }
        queued.add(QueuedCampusStory(
          id: id,
          titleEn: title.$1,
          titleZh: title.$2,
          lineEn: opening.$1,
          lineZh: opening.$2,
          cast: cast,
          actionId: row['actionId'] as String,
          activityTab: CampusActivityTab.requireQueuedTab(row['activityTab'], id),
          sceneSource: row['sceneSource'] as String,
          pool: CampusEventPool.values.byName(row['pool'] as String),
          majorIds: List.unmodifiable(_strings(row['majorIds'])),
          anchorRouteIds: Set.unmodifiable(_strings(row['anchorRouteIds'])),
          tags: tags,
          oneShot: row['oneShot'] as bool? ?? false,
          eligibility: authoredStoryEligibility[id],
          deadlineWeeks: deadline,
          delayStrategy: CampusDelayStrategy.values
              .byName(row['delayStrategy'] as String? ?? 'none'),
          usesFixedStorySettlement:
              row['usesFixedStorySettlement'] as bool? ?? false,
          choiceOnlyRewards: row['choiceOnlyRewards'] as bool? ?? false,
          dialogue: dialogue,
        ));
      case ('scheduled', int index) when index == scheduled.length:
        final choices = List<ApprovedCampusChoice>.unmodifiable(
            (row['choices'] as List).cast<Map<String, dynamic>>().map(_choice));
        if (choices.isEmpty) throw FormatException('No choices for $id');
        scheduled.add(ScheduledCampusStory(id, title, opening,
            _optionalCopy(row['role']), row['scene'] as String?, choices,
            tags: tags, cast: cast));
      default:
        throw FormatException('Unknown story kind or out-of-order entry: $id');
    }
  }
  if (queued.isEmpty || scheduled.isEmpty) {
    throw const FormatException('Incomplete story catalog.');
  }
  final eligibleIds = queued.map((e) => e.id).toSet();
  if (!eligibleIds.containsAll(authoredStoryEligibility.keys)) {
    throw const FormatException(
        'An eligibility rule has no authored queued story.');
  }
  return (
    queued: List.unmodifiable(queued),
    scheduled: List.unmodifiable(scheduled)
  );
}

CampusStoryCast _cast(Map<String, dynamic> row) => switch (row['kind']) {
      'solo' => const CampusSoloStoryCast(),
      'dialogue' => const CampusDialogueStoryCast(),
      'role'
          when row['styleKey'] is String &&
              (row['styleKey'] as String).isNotEmpty =>
        CampusRoleStoryCast(row['styleKey'] as String,
            name: _optionalCopy(row['name'])),
      _ => throw FormatException('Invalid campus cast: $row'),
    };

ApprovedCampusChoice _choice(Map<String, dynamic> row) => ApprovedCampusChoice(
      _copy(row['label']),
      _copy(row['result']),
      _optionalCopy(row['miss']),
      _stats(row['deltas']),
      _stats(row['required']),
      row['riskStat'] as String?,
      outcomeSceneKey: row['outcomeSceneKey'] as String?,
    );

(String, String) _copy(Object? value) => switch (value) {
      [String en, String zh] => (en, zh),
      _ => throw FormatException('Expected [English, Chinese] copy: $value'),
    };
(String, String)? _optionalCopy(Object? value) =>
    value == null ? null : _copy(value);
Iterable<String> _strings(Object? value) =>
    (value as List? ?? const []).cast<String>();
Map<String, int> _stats(Object? value) =>
    Map.unmodifiable((value as Map).cast<String, int>());
