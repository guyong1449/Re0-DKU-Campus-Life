enum CampusBond {
  friendship(('Friendship', '朋友'), ('Lin', '小林')),
  club(('Club', '社团'), ('Qiao', '小乔')),
  romance(('Romance', '恋爱'), ('Ning', '小宁')),
  mentor(('Professor', '教授'), ('Prof. Chen', '陈老师'));

  const CampusBond(this.label, this.defaultContact);
  final (String, String) label;
  final (String, String) defaultContact;
}

class CustomCampusRelationshipEvent {
  const CustomCampusRelationshipEvent(
      {required this.bond,
      required this.title,
      required this.message,
      required this.action,
      required this.affinity});

  final CampusBond bond;
  final String title;
  final String message;
  final String action;
  final int affinity;

  static CustomCampusRelationshipEvent? fromJson(Object? value) {
    if (value is! Map) return null;
    final bond = CampusBond.values.asNameMap()[value['bond']];
    final title = relationshipText(value['title'], 32);
    final message = relationshipText(value['message'], 140);
    final action = relationshipText(value['action'], 30);
    final affinity = value['affinity'];
    if (bond == null ||
        title == null ||
        message == null ||
        action == null ||
        affinity is! int ||
        affinity < -3 ||
        affinity > 3) {
      return null;
    }
    return CustomCampusRelationshipEvent(
        bond: bond,
        title: title,
        message: message,
        action: action,
        affinity: affinity);
  }

  Map<String, Object> toJson() => {
        'bond': bond.name,
        'title': title,
        'message': message,
        'action': action,
        'affinity': affinity
      };
}

String? relationshipText(Object? value, int maxLength) {
  if (value is! String) return null;
  final text = value.trim();
  return text.isEmpty ||
          text.runes.length > maxLength ||
          text.contains(RegExp(r'[\x00-\x1f\x7f]'))
      ? null
      : text;
}

typedef RelationshipCopy = (String, String);

class CampusRelationshipEpisode {
  const CampusRelationshipEpisode(
      {required this.id,
      required this.bond,
      required this.contact,
      required this.title,
      required this.message,
      required this.action,
      required this.success,
      required this.affinity,
      this.romanticOutcome});

  final String id;
  final CampusBond bond;
  final RelationshipCopy contact;
  final RelationshipCopy title;
  final RelationshipCopy message;
  final RelationshipCopy action;
  final RelationshipCopy success;
  final int affinity;
  final String? romanticOutcome;

  static CampusRelationshipEpisode? fromJson(Object? value) {
    if (value is! Map) return null;
    final bond = CampusBond.values.asNameMap()[value['bond']];
    if (bond == null) return null;
    RelationshipCopy copy(String key) {
      final pair = value[key] as List;
      return (pair[0] as String, pair[1] as String);
    }

    final id = value['id'] as String;
    var success = copy('success');
    // Version 2.1 saved the generated restaurant sentence in the diary.
    if ((id.startsWith('peerMeal:') && id.endsWith(':goobne') ||
            id.startsWith('outing:') && id.endsWith(':1')) &&
        success.$2.startsWith('我们分着吃了一盘烤鸡，盘子都空了')) {
      success = (
        success.$1.replaceFirst(
            'We shared the chicken', 'We shared a plate of fried chicken'),
        success.$2.replaceFirst('一盘烤鸡', '一盘炸鸡')
      );
    }
    // Named peer records saved before Maya's name was standardized.
    final oldContact = copy('contact');
    final maya = oldContact == ('Maya', '玛雅') &&
        (id.startsWith('meet:') ||
            id.startsWith('peer') ||
            id.startsWith('relationship:'));
    RelationshipCopy display(RelationshipCopy pair) =>
        maya ? (pair.$1, pair.$2.replaceAll('玛雅', 'Maya')) : pair;
    return CampusRelationshipEpisode(
        id: id,
        bond: bond,
        contact: display(copy('contact')),
        title: display(copy('title')),
        message: display(copy('message')),
        action: display(copy('action')),
        success: display(success),
        affinity: value['affinity'] as int,
        romanticOutcome: value['romanticOutcome'] as String?);
  }

  Map<String, Object> toJson() => {
        'id': id,
        'bond': bond.name,
        'contact': [contact.$1, contact.$2],
        'title': [title.$1, title.$2],
        'message': [message.$1, message.$2],
        'action': [action.$1, action.$2],
        'success': [success.$1, success.$2],
        'affinity': affinity,
        if (romanticOutcome != null) 'romanticOutcome': romanticOutcome!,
      };
}

class CampusRelationships {
  Set<CampusBond> enabled = CampusBond.values.toSet();
  Map<CampusBond, String> contacts = {};
  Map<CampusBond, int> affinity = {};
  CustomCampusRelationshipEvent? custom;
  int customRevision = 0;
  CustomCampusRelationshipEvent? facultyCustom;
  int facultyRevision = 0;

  CampusRelationships();

  factory CampusRelationships.fromJson(Object? value) {
    final result = CampusRelationships();
    if (value is! Map) return result;
    final enabled = value['enabled'];
    if (enabled is List) {
      result.enabled = CampusBond.values
          .where((bond) => enabled.contains(bond.name))
          .toSet();
    }
    final contacts = value['contacts'];
    final points = value['affinity'];
    for (final bond in CampusBond.values) {
      if (contacts is Map) {
        final name = relationshipText(contacts[bond.name], 24);
        if (name != null) result.contacts[bond] = name;
      }
      if (points is Map && points[bond.name] is int) {
        result.affinity[bond] = (points[bond.name] as int).clamp(0, 99);
      }
    }
    result.custom = CustomCampusRelationshipEvent.fromJson(value['custom']);
    result.customRevision = value['customRevision'] as int? ?? 0;
    result.facultyCustom =
        CustomCampusRelationshipEvent.fromJson(value['facultyCustom']);
    result.facultyRevision = value['facultyRevision'] as int? ?? 0;
    if (result.custom?.bond == CampusBond.mentor) {
      result.facultyCustom ??= result.custom;
      result.facultyRevision = result.customRevision;
      result.custom = null;
    }
    return result;
  }

  RelationshipCopy contact(CampusBond bond) {
    final name = contacts[bond];
    return name == null ? bond.defaultContact : (name, name);
  }

  int points(CampusBond bond) => affinity[bond] ?? 0;

  int changeFor(CampusRelationshipEpisode event) {
    final before = points(event.bond);
    return (before + event.affinity).clamp(0, 99) - before;
  }

  Map<String, Object?> toJson() => {
        'enabled': enabled.map((bond) => bond.name).toList(),
        'contacts': {
          for (final entry in contacts.entries) entry.key.name: entry.value
        },
        'affinity': {
          for (final entry in affinity.entries) entry.key.name: entry.value
        },
        'custom': custom?.toJson(),
        'customRevision': customRevision,
        'facultyCustom': facultyCustom?.toJson(),
        'facultyRevision': facultyRevision,
      };
}
