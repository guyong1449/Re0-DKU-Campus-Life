import 'package:flutter/material.dart';

import 'english_content.dart';

extension GameLanguage on BuildContext {
  String get gameTitle => tr('从零开始的 DKU AMCS 生活');
  bool get isChinese => Localizations.localeOf(this).languageCode == 'zh';
  String choose(String english, String chinese) =>
      isChinese ? chinese : english;
  String tr(String text) => isChinese ? text : englishText(text);
}

class GameText extends StatelessWidget {
  const GameText(this.data,
      {super.key, this.style, this.maxLines, this.overflow, this.textAlign});
  final String data;
  final TextStyle? style;
  final int? maxLines;
  final TextOverflow? overflow;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) => Text(
        context.tr(data),
        style: style,
        maxLines: maxLines,
        overflow: overflow,
        textAlign: textAlign,
      );
}

final _han = RegExp(r'[\u3400-\u9fff]');
final _formats = <(RegExp, String Function(Match))>[
  (RegExp(r'^第 (\d+) / 4 回合$'), (m) => 'Round ${m[1]} of 4'),
  (RegExp(r'^第 (\d+) / 8 学期$'), (m) => 'Term ${m[1]} of 8'),
  (
    RegExp(r'^第 (\d+) 回合。进度已保存在此设备。$'),
    (m) => 'Round ${m[1]}. Your progress is saved on this device.'
  ),
  (RegExp(r'^第 (\d+) 回合$'), (m) => 'Round ${m[1]}'),
  (RegExp(r'^([\d.]+) 学分$'), (m) => '${m[1]} credits'),
  (RegExp(r'^难度 (\d+)$'), (m) => 'Difficulty ${m[1]}'),
  (RegExp(r'^每回合 8 AP$'), (_) => '8 AP per round'),
  (RegExp(r'^已选 (\d+ / \d+)$'), (m) => '${m[1]} selected'),
  (RegExp(r'^提交倒计时$'), (_) => 'Deadline'),
  (RegExp(r'^(\d+) 秒$'), (m) => '${m[1]} s'),
  (RegExp(r'^([\d.]+) AP 等待结算$'), (m) => '${m[1]} AP queued'),
  (RegExp(r'^(\d+) 次$'), (m) => '${m[1]} calls'),
  (RegExp(r'^(\d{4}) 入学$'), (m) => 'Class entry ${m[1]}'),
  (RegExp(r'^已遇到 (\d+) / 15 种事件$'), (m) => '${m[1]} / 15 events seen'),
  (RegExp(r'^(\d+ / 32) 回合$'), (m) => '${m[1]} rounds'),
  (RegExp(r'^睡眠 (\d+)$'), (m) => 'Sleep ${m[1]}'),
  (RegExp(r'^理智 (\d+)$'), (m) => 'Focus ${m[1]}'),
  (RegExp(r'^按当前进度折算 GPA ([\d.]+)$'), (m) => 'GPA at current progress ${m[1]}'),
  (RegExp(r'^选择 (CS|MATH)$'), (m) => 'Choose ${m[1]}'),
  (
    RegExp(r'^专业 · AMCS / (.+)$'),
    (m) => 'Major · AMCS / ${englishText(m[1]!)}'
  ),
  (
    RegExp(r'^(.+)选课完成，(\d+) 门课程进入就绪队列。$'),
    (m) => '${englishText(m[1]!)}: ${m[2]} courses joined the ready queue.'
  ),
  (RegExp(r'^(.+) 已退课。$'), (m) => '${englishText(m[1]!)} was dropped.'),
  (
    RegExp(r'^(.+) 连续三个回合没有 AP，进度减少 10%。$'),
    (m) =>
        '${englishText(m[1]!)} received no AP for three rounds and lost 10% progress.'
  ),
  (
    RegExp(r'^学期 GPA 低于 1.0，收到第 (\d+) 次学业警告。$'),
    (m) => 'Term GPA below 1.0. Academic warning #${m[1]}.'
  ),
];

String englishText(String text) {
  if (!_han.hasMatch(text)) return text;
  final translated = englishContent[text];
  if (translated != null) return translated;
  for (final (pattern, format) in _formats) {
    final match = pattern.firstMatch(text);
    if (match != null) return format(match);
  }
  if (text.endsWith('（跳过）')) {
    return '${englishText(text.substring(0, text.length - 4))} (skipped)';
  }
  if (text.contains('\n')) return text.split('\n').map(englishText).join('\n');
  if (text.contains(' · ')) {
    return text.split(' · ').map(englishText).join(' · ');
  }
  return text;
}

const campusEnterLabel = 'Enter';
