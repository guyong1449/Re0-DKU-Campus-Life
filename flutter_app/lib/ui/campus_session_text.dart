import 'package:flutter/material.dart';

import '../domain/models/campus_session.dart';
import 'language.dart';

String sessionActivityLabel(BuildContext context, SessionActivity activity) =>
    switch (activity) {
      SessionActivity.study => context.choose('Study', '补课学习'),
      SessionActivity.project => context.choose('Project milestone', '推进项目'),
      SessionActivity.club => context.choose('Build peer support', '积累同伴支持'),
      SessionActivity.rest => context.choose('Rest and recharge', '休息恢复'),
    };

String sessionActivityDetail(BuildContext context, SessionActivity activity) =>
    switch (activity) {
      SessionActivity.study => context.choose(
          'Build academic progress.',
          '积累学业进度。',
        ),
      SessionActivity.project => context.choose(
          'Move one small project milestone forward.',
          '推进一个项目小里程碑。',
        ),
      SessionActivity.club => context.choose(
          'Meet peers who can support a project or study session.',
          '积累同伴支持，找到项目或复习伙伴。',
        ),
      SessionActivity.rest => context.choose(
          'Recover energy. You can use this slot to eat at the dining hall.',
          '恢复精力。这一格也可以去食堂吃饭。',
        ),
    };

String sessionOpportunityLabel(
        BuildContext context, SessionOpportunity opportunity) =>
    switch (opportunity) {
      SessionOpportunity.adjustCourses =>
        context.choose('Adjust course schedule', '调整选课'),
      SessionOpportunity.lunchWithTa =>
        context.choose('Lunch with the TA', '食堂偶遇助教'),
      SessionOpportunity.lateLab =>
        context.choose('Last-minute lab slot', '实验室临时放号'),
      SessionOpportunity.clubCover =>
        context.choose('Cover for the club', '社团临时救场'),
      SessionOpportunity.showcase => context.choose('Demo showcase', '展示 demo'),
      SessionOpportunity.studyTogether =>
        context.choose('Study with peers', '和同伴一起复习'),
    };

String sessionOpportunityDetail(
        BuildContext context, SessionOpportunity opportunity) =>
    switch (opportunity) {
      SessionOpportunity.adjustCourses => context.choose(
          'Find a better class time. Study +2.',
          '换到合适的课时。学业 +2。',
        ),
      SessionOpportunity.lunchWithTa => context.choose(
          'Talk through the hard parts. Study +2, support +1.',
          '和助教聊聊卡住的题。学业 +2，同伴支持 +1。',
        ),
      SessionOpportunity.lateLab => context.choose(
          'Test your demo. Project +3.',
          '加测 demo。项目进度 +3。',
        ),
      SessionOpportunity.clubCover => context.choose(
          'Cover a club shift. Support +2, project +1.',
          '替社团顶班。同伴支持 +2，项目进度 +1。',
        ),
      SessionOpportunity.showcase => context.choose(
          'Present your demo. Project +2.',
          '展示 demo。项目进度 +2。',
        ),
      SessionOpportunity.studyTogether => context.choose(
          'Study with peers. Study +2, support +1.',
          '和同伴学习。学业 +2，同伴支持 +1。',
        ),
    };
