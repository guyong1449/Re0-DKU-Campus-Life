part of 'campus_dialogue_engine.dart';

DialogueChoice _resolveChoiceNames(
  CampusRun run,
  DialogueChoice choice, {
  String? contactId,
}) {
  final json = choice.toJson();
  for (final key in const [
    'labelZh',
    'resultTextZh',
    'riskNearTextZh',
    'riskMissTextZh',
  ]) {
    final value = json[key];
    if (value is String) {
      json[key] = resolveCampusStoryNames(
        run,
        value,
        chinese: true,
        contactId: contactId,
      );
    }
  }
  for (final key in const [
    'labelEn',
    'resultTextEn',
    'riskNearTextEn',
    'riskMissTextEn',
  ]) {
    final value = json[key];
    if (value is String) {
      json[key] = resolveCampusStoryNames(
        run,
        value,
        contactId: contactId,
      );
    }
  }
  return DialogueChoice.fromJson(json);
}

DialogueScene _regularScene(CampusRun run, String actionId) {
  final outingChoice = campusOutingChoice(actionId);
  if (outingChoice != null && campusRotatingOuting(actionId) != null) {
    final outing = campusRotatingOuting(actionId)!;
    final exit = campusOutingExitCopy(actionId);
    return DialogueScene(
      sceneId: 'regular:$actionId',
      speakerNameZh:
          resolveCampusStoryNames(run, outing.title.$2, chinese: true).trim(),
      speakerNameEn: resolveCampusStoryNames(run, outing.title.$1),
      expressionTag: 'warm',
      linesZh: [
        resolveCampusStoryNames(run, outing.detail.$2, chinese: true),
      ],
      linesEn: [
        resolveCampusStoryNames(run, outing.detail.$1),
      ],
      choices: [
        DialogueChoice(
          choiceId: 'outing_stay:$actionId',
          labelZh: resolveCampusStoryNames(
            run,
            outingChoice.label.$2,
            chinese: true,
          ),
          labelEn: resolveCampusStoryNames(run, outingChoice.label.$1),
          statDeltas: outingChoice.stats,
          moneyDelta: -outingChoice.cost,
          fixedEffects: true,
          resultTextZh: resolveCampusStoryNames(
            run,
            outingChoice.result.$2,
            chinese: true,
          ),
          resultTextEn: resolveCampusStoryNames(run, outingChoice.result.$1),
        ),
        DialogueChoice(
          choiceId: 'outing_leave:$actionId',
          fixedEffects: true,
          labelZh: resolveCampusStoryNames(run, exit.label.$2, chinese: true),
          labelEn: resolveCampusStoryNames(run, exit.label.$1),
          statDeltas: const {'energy': 2},
          resultTextZh:
              resolveCampusStoryNames(run, exit.result.$2, chinese: true),
          resultTextEn: resolveCampusStoryNames(run, exit.result.$1),
        ),
      ],
    );
  }
  final template = campusRegularDialogueScene(actionId);
  if (template == null) {
    throw StateError(
      'Missing authored dialogue scene for "$actionId". '
      'Silent fallback dialogue is disabled.',
    );
  }
  final resolvedContactId = switch (template.contactId) {
    'professor:@active' => 'professor:${run.activeProfessor().$1}',
    final cid => cid,
  };
  final (speakerZh, speakerEn) = switch (resolvedContactId) {
    final cid? when CampusMilestoneCopyCatalog.roleForNode(cid) != null =>
      (_networkName(run, cid), _networkNameEn(run, cid)),
    final cid? when cid.startsWith('professor:') => () {
        final display = run.professorDisplayName(cid);
        return (display.$2, display.$1);
      }(),
    _ => (
        resolveCampusStoryNames(run, template.speakerNameZh, chinese: true)
            .trim(),
        resolveCampusStoryNames(run, template.speakerNameEn),
      ),
  };
  return DialogueScene(
    sceneId: template.sceneId,
    contactId: resolvedContactId,
    speakerNameZh: speakerZh,
    speakerNameEn: speakerEn,
    expressionTag: template.expressionTag,
    linesZh: [
      for (final line in template.linesZh)
        resolveCampusStoryNames(
          run,
          line,
          chinese: true,
          contactId: resolvedContactId,
        ),
    ],
    linesEn: [
      for (final line in template.linesEn)
        resolveCampusStoryNames(
          run,
          line,
          contactId: resolvedContactId,
        ),
    ],
    choices: [
      for (final choice in template.choices)
        _resolveChoiceNames(run, choice, contactId: resolvedContactId),
    ],
  );
}

DialogueScene _milestoneScene(CampusRun run, String nodeId, int level) {
  final copy = CampusMilestoneCopyCatalog.forNode(nodeId, level);
  final person = run.classmateName(nodeId);
  final isWoman = run.contactIsWoman(nodeId);
  String zh(String s) => resolveCampusContactPronouns(
        s.replaceAll('{name}', person.$2),
        isWoman: isWoman,
        chinese: true,
      );
  String en(String s) => resolveCampusContactPronouns(
        s.replaceAll('{name}', person.$1),
        isWoman: isWoman,
        chinese: false,
        convertSingularThey: nodeId != 'mentor_club',
      );
  return DialogueScene(
    sceneId: CampusMilestoneCopyCatalog.sceneId(nodeId, level),
    contactId: nodeId,
    speakerNameZh: _networkName(run, nodeId),
    speakerNameEn: _networkNameEn(run, nodeId),
    expressionTag:
        switch (CampusMilestoneCopyCatalog.roleForNode(nodeId) ?? nodeId) {
      'crush' => 'shy',
      'rival' => 'competitive',
      'senior' || 'study_partner' => 'quiet',
      _ => 'warm',
    },
    linesZh: [zh(copy.setup.$2), zh(copy.line.$2)],
    linesEn: [en(copy.setup.$1), en(copy.line.$1)],
    choices: [
      DialogueChoice(
        choiceId: 'network_reply:$nodeId:$level',
        labelZh: zh(copy.reply.$2),
        labelEn: en(copy.reply.$1),
        requiredContactId: nodeId,
        contactDelta: 5,
        statDeltas: const {'social': 2},
        resultTextZh: zh(copy.replyResult.$2),
        resultTextEn: en(copy.replyResult.$1),
      ),
      DialogueChoice(
        choiceId: 'network_keep:$nodeId:$level',
        labelZh: zh(copy.keep.$2),
        labelEn: en(copy.keep.$1),
        resultTextZh: zh(copy.keepResult.$2),
        resultTextEn: en(copy.keepResult.$1),
      ),
    ],
  );
}

String _networkDisplayName(CampusRun run, String id, {required bool chinese}) {
  final role = CampusMilestoneCopyCatalog.roleForNode(id) ?? id;
  final name = run.classmateName(id);
  final person = chinese ? name.$2 : name.$1;
  final label = switch (role) {
    'roommate' => chinese ? '室友' : 'Roommate',
    'study_partner' => '',
    'crush' => chinese ? '心动对象' : 'Someone special',
    'senior' => chinese
        ? (run.contactIsWoman('senior') == true ? '学姐' : '学长')
        : 'Senior',
    'rival' => '',
    'mentor_club' => chinese ? '社团朋友' : 'Club friend',
    _ => null,
  };
  // FALLBACK_POLICY[optional-contact-role]: peers outside the core milestone roles have no fixed role prefix and display as generic campus friend.
  return label == null
      ? (chinese ? '校园朋友' : 'Campus friend')
      : (label.isEmpty ? person : '$label · $person');
}

String _networkName(CampusRun run, String id) =>
    _networkDisplayName(run, id, chinese: true);

String _networkNameEn(CampusRun run, String id) =>
    _networkDisplayName(run, id, chinese: false);
