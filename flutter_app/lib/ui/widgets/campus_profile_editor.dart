import 'package:flutter/material.dart';

import '../../domain/models/campus_appearance.dart';
import '../../domain/models/campus_run.dart';
import '../language.dart';
import 'campus_idle_face_picker.dart';
import 'campus_portrait.dart';

typedef CampusProfileEdit = ({
  String name,
  CampusAppearance appearance,
});

Future<CampusProfileEdit?> showCampusProfileEditor(
  BuildContext context, {
  required String name,
  required CampusAppearance appearance,
}) =>
    showDialog<CampusProfileEdit>(
      context: context,
      builder: (_) => _ProfileEditor(
        name: name,
        appearance: appearance,
      ),
    );

class _ProfileEditor extends StatefulWidget {
  const _ProfileEditor({
    required this.name,
    required this.appearance,
  });
  final String name;
  final CampusAppearance appearance;

  @override
  State<_ProfileEditor> createState() => _ProfileEditorState();
}

class _ProfileEditorState extends State<_ProfileEditor> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(
    text: CampusRun.validStudentName(widget.name) ?? 'Alex',
  );
  late CampusAppearance _appearance = widget.appearance;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _finish() {
    if (!_form.currentState!.validate()) return;
    Navigator.pop(context, (
      name: CampusRun.validStudentName(_name.text)!,
      appearance: _appearance,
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
