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
  final template = campusRegularDialogueScene(actionId);
  if (template == null) {
    throw StateError(
      'Missing authored dialogue scene for "$actionId". '
      'Silent fallback dialogue is disabled.',
    );
  }
  final resolvedContactId = switch (template.contactId) {
    'professor:@active' => 'professor:${run.activeProfessor().$1}',
    'roommate' => run.activeRoommateId,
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
  final canonical = CampusRun.canonicalContactId(id);
  if (canonical.isEmpty || canonical.startsWith('professor:')) {
    CampusFallbackPolicy.failMissingConfig(
      'dialogue.contact_role',
      'Unknown classmate contactId "$id"',
    );
  }
  final role = CampusMilestoneCopyCatalog.roleForNode(canonical) ?? canonical;
  final name = run.classmateName(canonical);
  final person = chinese ? name.$2 : name.$1;
  final label = run.isCurrentRoommate(canonical)
      ? (chinese ? '室友' : 'Roommate')
      : switch (role) {
          'roommate' => chinese ? '前室友' : 'Former roommate',
          _ when CampusClassmateRoster.isDynamicRoommateSlot(role) =>
            chinese ? '前室友' : 'Former roommate',
          'study_partner' || 'rival' || 'che' || 'maya' || 'he' || 'yan' => '',
          'crush' => chinese ? '心动对象' : 'Someone special',
          'senior' => chinese
              ? (run.contactIsWoman('senior') == true ? '学姐' : '学长')
              : 'Senior',
          'mentor_club' => chinese ? '社团朋友' : 'Club friend',
          _ => CampusFallbackPolicy.failMissingConfig(
              'dialogue.contact_role',
              'Unknown contact role "$role" for contactId "$id"',
            ),
        };
  return label.isEmpty ? person : '$label · $person';
}

String _networkName(CampusRun run, String id) =>
    _networkDisplayName(run, id, chinese: true);

String _networkNameEn(CampusRun run, String id) =>
    _networkDisplayName(run, id, chinese: false);
