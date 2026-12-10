import 'package:flutter/material.dart';
import '../domain/models/campus_appearance.dart';
import '../domain/models/campus_run.dart';
import 'campus_page_contract.dart';
import 'language.dart';
import 'widgets/campus_portrait.dart';

typedef _CampusStudentSetup = ({
  String name,
  String gender,
  String pronouns,
  CampusAppearance appearance,
});

Future<CampusStart?> chooseCampusStart(
    BuildContext context, CampusAppearance current, String goal,
    {String studentName = ''}) async {
  final student = await _chooseStudentSetup(context, studentName, current);
  if (student == null || !context.mounted) return null;
  return (
    goal: goal,
    studentName: student.name,
    gender: student.gender,
    pronouns: student.pronouns,
    appearance: student.appearance,
  );
}

Future<_CampusStudentSetup?> _chooseStudentSetup(
        BuildContext context, String current,
        [CampusAppearance appearance = const CampusAppearance()]) =>
    showDialog<_CampusStudentSetup>(
        context: context,
        builder: (_) => _StudentNameDialog(
              initial: current,
              appearance: appearance,
              preferences: true,
            ));

class _StudentNameDialog extends StatefulWidget {
  const _StudentNameDialog({
    required this.initial,
    required this.appearance,
    this.preferences = false,
  });
  final String initial;
  final CampusAppearance appearance;
  final bool preferences;

  @override
  State<_StudentNameDialog> createState() => _StudentNameDialogState();
}

class _StudentNameDialogState extends State<_StudentNameDialog> {
  final _form = GlobalKey<FormState>();
  late String _name = widget.initial.trim().isEmpty ? 'Alex' : widget.initial;
  late CampusAppearance _appearance = widget.appearance;

  void _submit() {
    if (!_form.currentState!.validate()) return;
    final isWoman = _appearance.look.isWoman;
    Navigator.pop(context, (
      name: CampusRun.validStudentName(_name)!,
      gender: isWoman ? 'woman' : 'man',
      pronouns: isWoman ? 'she' : 'he',
      appearance: _appearance,
    ));
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        scrollable: true,
        title: Text(widget.preferences
            ? context.choose('Your character', '你的角色')
            : context.choose('Set your name', '修改姓名')),
        content: Form(
          key: _form,
          child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  key: const ValueKey('campus-student-name'),
                  autofocus: true,
                  initialValue: _name,
                  textInputAction: TextInputAction.done,
                  decoration:
                      InputDecoration(labelText: context.choose('Name', '姓名')),
                  onChanged: (value) => _name = value,
                  validator: (value) =>
                      CampusRun.validStudentName(value) == null
                          ? context.choose('Enter a name of 1–24 characters.',
                              '请输入 1 到 24 个字符的名字')
                          : null,
                ),
                if (widget.preferences) ...[
                  const SizedBox(height: 12),
                  Row(children: [
                    CampusPortrait(size: 68, appearance: _appearance),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton(
                        key: const ValueKey('campus-start-appearance'),
                        onPressed: () async {
                          final appearance = await chooseCampusAppearance(
                            context,
                            _appearance,
                            starting: true,
                          );
                          if (appearance != null && mounted) {
                            setState(() => _appearance = appearance);
                          }
                        },
                        child: Text(
                            context.choose('Customize appearance', '自定义造型')),
                      ),
                    ),
                  ]),
                ],
                const SizedBox(height: 8),
              ]),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(context.choose('Cancel', '取消'))),
          FilledButton(
              onPressed: _submit,
              child: Text(widget.preferences
                  ? context.choose('Start', '开始')
                  : context.choose('Confirm name', '确认名字'))),
        ],
      );
}
