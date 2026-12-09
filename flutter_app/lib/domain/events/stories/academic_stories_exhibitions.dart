import '../campus_story_event.dart';

import '../scheduled_story.dart';

const photoAcademicEvents = [
  ScheduledCampusStory(
    'acad:ballroomConference',
    ('Academic Conference', '学术会议'),
    (
      'You find a seat at a round table. Along the back wall, presenters are pinning up their posters.',
      '你在圆桌旁找了个空位。靠后墙的展板旁，还有人在贴研究海报。',
    ),
    ('Tablemate', '同桌'),
    'ballroomConference',
    [
      ApprovedCampusChoice(
        ('Listen and talk through one question with the table', '听完主讲，和同桌对一下刚才的疑问'),
        ('Your tablemate circles the part of the study you were puzzled by, then uses an example to explain why it matters.', '同桌圈出你没听懂的那一步，拿了个例子讲清楚为什么那一步重要。'),
        null, {'academic': 3, 'social': 1, 'energy': -4}, {}, null,
      ),
      ApprovedCampusChoice(
        ('Walk the poster rows after the talk', '散场后去展板那边看看'),
        ('A presenter shows you the raw figure behind the plot; it makes much more sense now.', '展板旁的人给你翻出图表背后的原图，你这才看明白。'),
        null, {'tech': 3, 'social': 2, 'energy': -5}, {}, null,
      ),
    ],
    cast: CampusRoleStoryCast('role:acad:ballroomConference:tablemate'),
  ),
  ScheduledCampusStory(
    'acad:srsPoster',
    ('SRS Poster Session', 'SRS 研究海报展'),
    (
      'You straighten the blue-and-white poster on its stand. A student stops at the figure in the middle and asks, “What changed between these two groups?”',
      '你把立式展架上的蓝白海报扶正。有人停在中间那张图前问：“这两组之间，你们只改了哪个条件？”',
    ),
    ('Poster visitor', '看展的同学'),
    'srsPoster',
    [
      ApprovedCampusChoice(
        ('Point to the figure and explain one result', '指着图讲清一个结果'),
        ('They follow the comparison and ask for the title of the paper.', '对方顺着图看明白了，还把论文题目记了下来。'),
        null, {'academic': 3, 'social': 2, 'energy': -4}, {}, null,
      ),
      ApprovedCampusChoice(
        ('Ask what was unclear and mark it for revision', '问哪里看不明白，记下来回去改'),
        ('You write a clearer legend in the margin before the next visitor arrives.', '下一位观众过来之前，你在页边先写下了更清楚的图例。'),
        null, {'tech': 3, 'social': 1, 'energy': -4}, {}, null,
      ),
    ],
    cast: CampusRoleStoryCast('role:acad:srsPoster:poster-visitor'),
  ),
  ScheduledCampusStory(
    'acad:cctTheaterTalk',
    ('A Talk in the CCT Theater', '去 CCT 三楼剧场听讲座'),
    (
      'You head down the stepped aisle and take a seat halfway to the stage. During the talk, a figure on the screen makes you think of a problem you have been working on.',
      '你顺着台阶往下走，在离舞台还有一半的地方坐下。听到一半，屏幕上一张图让你想起自己正在做的题。',
    ),
    ('Classmate', '同学'),
    'cctTheaterTalk',
    [
      ApprovedCampusChoice(
        ('Write down the connection before you forget', '趁没忘，把想到的联系记下来'),
        ('Your note ends with one concrete thing to try tomorrow.', '你在笔记最后补了一条，打算明天就试试。'),
        null, {'academic': 2, 'tech': 2, 'energy': -4}, {}, null,
      ),
      ApprovedCampusChoice(
        ('Compare notes with your classmate on the way out', '散场时和同学对一对笔记'),
        ('You each caught a different part of the answer.', '你们两个人正好各记下了回答的一半。'),
        null, {'academic': 2, 'social': 2, 'energy': -4}, {}, null,
      ),
    ],
    cast: CampusRoleStoryCast('role:acad:cctTheaterTalk:seatmate'),
  ),
];
