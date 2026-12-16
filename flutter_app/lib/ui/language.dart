import 'package:flutter/material.dart';

extension GameLanguage on BuildContext {
  List<String> get gameTitlePhrases => isChinese
      ? const ['从零开始的', 'DKU CS 生活']
      : const ['DKU CS Life', 'from Zero'];
  String get gameTitle => gameTitlePhrases.join(' ');
  bool get isChinese => Localizations.localeOf(this).languageCode == 'zh';
  String choose(String english, String chinese) => isChinese ? chinese : english;
}

const campusEnterLabel = 'Enter';
