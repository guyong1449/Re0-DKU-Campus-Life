import 'package:flutter/material.dart';

import '../domain/models/campus_session.dart';
import 'language.dart';

String sessionFocusLabel(BuildContext context, SessionFocus focus) =>
    switch (focus) {
      SessionFocus.coursework => context.choose('Finals prep', '期末准备'),
      SessionFocus.project => context.choose('Finish the project', '完成项目'),
      SessionFocus.campus => context.choose('Campus life', '校园参与'),
    };

String sessionFocusDetail(BuildContext context, SessionFocus focus) =>
    switch (focus) {
      SessionFocus.coursework => context.choose(
          'Build a steady base for finals, even if project time gets tighter.',
          '稳步准备期末，但留给项目的时间会少一些。',
        ),
      SessionFocus.project => context.choose(
          'Complete a project milestone and work toward a demo showcase.',
          '完成项目里程碑，再争取展示 demo。',
        ),
      SessionFocus.campus => context.choose(
          'Meet people through campus activities and find partners to work with.',
          '通过校园活动认识伙伴，一起做事。',
        ),
    };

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
          'Catch up on coursework and lower your finals risk.',
          '补上课程进度，降低期末风险。',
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
          'Use one slot during add/drop to find a better class time. Prep +2.',
          '在选课截止前花 1 格换到合适的课时。准备度 +2。',
        ),
      SessionOpportunity.lunchWithTa => context.choose(
          'Spend 1 slot talking through the hard parts. Finals prep +3, peer support +1.',
          '花 1 格和助教聊聊卡住的题。期末准备度 +3，同伴支持 +1。',
        ),
      SessionOpportunity.lateLab => context.choose(
          'Spend 1 slot testing your demo. Project +5. You will have 2 slots next week.',
          '花 1 格加测 demo。项目进度 +5。下周只剩 2 格。',
        ),
      SessionOpportunity.clubCover => context.choose(
          'Spend 1 slot covering a club shift. Peer support +3, project +1.',
          '花 1 格替社团顶班。有人顺手帮你试了 demo。同伴支持 +3，项目进度 +1。',
        ),
      SessionOpportunity.showcase => context.choose(
          'Use one time slot to present a demo you have prepared.',
          '用一个时间格展示已经准备好的 demo。',
        ),
      SessionOpportunity.studyTogether => context.choose(
          'Use one time slot to review with peers before finals.',
          '用一个时间格和同伴考前复习。',
        ),
    };

String sessionDeadlineLabel(BuildContext context, SessionDeadline deadline) =>
    switch (deadline) {
      SessionDeadline.addDrop => context.choose('Add/drop deadline', '选课调整截止'),
      SessionDeadline.firstAssignment =>
        context.choose('First assignment deadline', '首个小作业截止'),
      SessionDeadline.milestone =>
        context.choose('Project milestone deadline', '项目里程碑截止'),
      SessionDeadline.lastClass =>
        context.choose('End of teaching week', '教学周结束'),
    };
