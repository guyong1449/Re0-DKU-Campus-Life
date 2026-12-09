import 'package:flutter/material.dart';

import '../../domain/models/campus_appearance.dart';
import '../../domain/models/campus_run.dart';
import '../language.dart';
import 'campus_idle_face_picker.dart';
import 'campus_portrait.dart';

typedef CampusProfileEdit = ({
  String name,
  CampusAppearance appearance,
  String gender,
  String pronouns,
});

Future<CampusProfileEdit?> showCampusProfileEditor(
  BuildContext context, {
  required String name,
  required CampusAppearance appearance,
  String? pronouns,
}) =>
    showDialog<CampusProfileEdit>(
      context: context,
      builder: (_) => _ProfileEditor(
        name: name,
        appearance: appearance,
        pronouns: pronouns,
      ),
    );

class _ProfileEditor extends StatefulWidget {
  const _ProfileEditor({
    required this.name,
    required this.appearance,
    this.pronouns,
  });
  final String name;
  final CampusAppearance appearance;
  final String? pronouns;

  @override
  State<_ProfileEditor> createState() => _ProfileEditorState();
}

class _ProfileEditorState extends State<_ProfileEditor> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(
    text: CampusRun.validStudentName(widget.name) ?? 'Alex',
  );
  final _customPronounController = TextEditingController();
  late CampusAppearance _appearance = widget.appearance;
  late String _pronounChoice;

  @override
  void initState() {
    super.initState();
    final initial = widget.pronouns?.trim() ?? '';
    if (initial == 'he' || initial == 'she') {
      _pronounChoice = initial;
    } else if (initial.isNotEmpty &&
        !const {'he', 'she', 'they', 'name'}.contains(initial)) {
      _pronounChoice = 'custom';
      _customPronounController.text = initial;
    } else {
      _pronounChoice = _appearance.look.isWoman ? 'she' : 'he';
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _customPronounController.dispose();
    super.dispose();
  }

  String get _resolvedPronouns => switch (_pronounChoice) {
        'he' => 'he',
        'she' => 'she',
        _ => CampusRun.validPronouns(_customPronounController.text),
      };

  String get _resolvedGender => switch (_pronounChoice) {
        'he' => 'man',
        'she' => 'woman',
        _ => 'other',
      };

  void _finish() {
    if (!_form.currentState!.validate()) return;
    Navigator.pop(context, (
      name: CampusRun.validStudentName(_name.text)!,
      appearance: _appearance,
      gender: _resolvedGender,
      pronouns: _resolvedPronouns,
    ));
  }

  Future<void> _chooseCharacter() async {
    final picked = await chooseCampusAppearance(
      context,
      _appearance,
      starting: false,
    );
    if (mounted && picked != null) setState(() => _appearance = picked);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        key: const ValueKey('campus-profile-editor'),
        scrollable: true,
        title: Text(context.choose('Edit profile', '编辑人物档案')),
        content: Form(
          key: _form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                key: const ValueKey('campus-profile-name'),
                controller: _name,
                maxLength: 24,
                textInputAction: TextInputAction.done,
                decoration: InputDecoration(
                  labelText: context.choose('Name', '名字'),
                ),
                validator: (value) => CampusRun.validStudentName(value) == null
                    ? context.choose('Enter a name', '请输入名字')
                    : null,
                onFieldSubmitted: (_) => _finish(),
              ),
              const SizedBox(height: 6),
              Text(
                context.choose('What should we call you?', '希望被称呼为？'),
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  ChoiceChip(
                    key: const ValueKey('campus-profile-pronoun-he'),
                    showCheckmark: false,
                    label: const Text('he/him'),
                    selected: _pronounChoice == 'he',
                    onSelected: (_) => setState(() => _pronounChoice = 'he'),
                  ),
                  ChoiceChip(
                    key: const ValueKey('campus-profile-pronoun-she'),
                    showCheckmark: false,
                    label: const Text('she/her'),
                    selected: _pronounChoice == 'she',
                    onSelected: (_) => setState(() => _pronounChoice = 'she'),
                  ),
                  ChoiceChip(
                    key: const ValueKey('campus-profile-pronoun-custom'),
                    showCheckmark: false,
                    label: Text(context.choose('Other', '其他')),
                    selected: _pronounChoice == 'custom',
                    onSelected: (_) =>
                        setState(() => _pronounChoice = 'custom'),
                  ),
                ],
              ),
              if (_pronounChoice == 'custom') ...[
                const SizedBox(height: 8),
                TextField(
                  key: const ValueKey('campus-profile-pronoun-custom-input'),
                  controller: _customPronounController,
                  maxLength: 20,
                  textInputAction: TextInputAction.done,
                  decoration: InputDecoration(
                    isDense: true,
                    counterText: '',
                    labelText: context.choose('Custom pronoun / label', '自定义称呼'),
                    hintText: context.choose(
                      'Type how you want to be called',
                      '输入你想用的称呼',
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 10),
              OutlinedButton.icon(
                key: const ValueKey('campus-profile-character'),
                onPressed: _chooseCharacter,
                icon: const Icon(Icons.face_rounded),
                label: Text(context.choose('Change character', '更换人物')),
              ),
              const SizedBox(height: 6),
              Center(
                child: CampusHalfPortrait(
                  key: const ValueKey('campus-profile-face-preview'),
                  size: 68,
                  appearance: _appearance,
                  headshot: true,
                  interactive: false,
                ),
              ),
              const SizedBox(height: 12),
              CampusIdleFacePicker(
                appearance: _appearance,
                keyPrefix: 'campus-profile-idle-face',
                onSelected: (frame) {
                  setState(() => _appearance = _appearance.withIdleFace(frame));
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(context.choose('Cancel', '取消')),
          ),
          FilledButton(
            key: const ValueKey('campus-profile-save'),
            onPressed: _finish,
            child: Text(context.choose('Save', '保存')),
          ),
        ],
      );
}
