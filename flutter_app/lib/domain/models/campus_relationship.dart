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

  bool get isPeerInvitation =>
      id.startsWith('peerInvite:') ||
      (id.startsWith('encounter:') && id.endsWith(':regular:peerInvite'));

  static CampusRelationshipEpisode? fromJson(Object? value) {
    if (value is! Map) return null;
    final id = value['id'];
    final bond = CampusBond.values.asNameMap()[value['bond']];
    final affinity = value['affinity'];
    final romanticOutcome = value['romanticOutcome'];
    if (id is! String ||
        id.isEmpty ||
        bond == null ||
        affinity is! int ||
        (romanticOutcome != null && romanticOutcome is! String)) {
      return null;
    }
    RelationshipCopy? copy(String key) {
      final pair = value[key];
      if (pair is! List || pair.length < 2) return null;
      final en = pair[0];
      final zh = pair[1];
      if (en is! String || zh is! String) return null;
      return (en, zh);
    }

    final contact = copy('contact');
    final title = copy('title');
    final message = copy('message');
    final action = copy('action');
    final success = copy('success');
    if (contact == null ||
        title == null ||
        message == null ||
        action == null ||
        success == null) {
      return null;
    }

    return CampusRelationshipEpisode(
        id: id,
        bond: bond,
        contact: contact,
        title: title,
        message: message,
        action: action,
        success: success,
        affinity: affinity,
        romanticOutcome: romanticOutcome as String?);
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
    if (value == null) return CampusRelationships();
    final json = value as Map;
    final result = CampusRelationships();
    final enabled = json['enabled'] as List?;
    if (enabled != null) {
      result.enabled = {
        for (final name in enabled) CampusBond.values.byName(name as String),
      };
    }
    final contacts = (json['contacts'] as Map?) ?? const {};
    final points = (json['affinity'] as Map?) ?? const {};
    for (final bond in CampusBond.values) {
      final name = relationshipText(contacts[bond.name], 24);
      if (name != null) result.contacts[bond] = name;
      final score = points[bond.name];
      if (score != null) {
        result.affinity[bond] = (score as int).clamp(0, 99);
      }
    }
    result.custom = CustomCampusRelationshipEvent.fromJson(json['custom']);
    result.customRevision = json['customRevision'] as int? ?? 0;
    result.facultyCustom =
        CustomCampusRelationshipEvent.fromJson(json['facultyCustom']);
    result.facultyRevision = json['facultyRevision'] as int? ?? 0;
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
