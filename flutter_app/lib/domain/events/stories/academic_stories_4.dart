import '../../models/campus_content_tag.dart';
import '../campus_story_event.dart';

import '../scheduled_story.dart';

const academicScheduledStories = <(int, ScheduledCampusStory)>[
  (0,
  ScheduledCampusStory(
      "workshop:code",
      ("Coding Workshop", "代码工作坊"),
      (
        "“I left a blank row in the test list and everything shifted. Shall we run three examples first?”",
        "“我把测试名单中间空了一行，结果后面全串位了，先拿三个样例跑跑看？”"
      ),
      ("Groupmate", "同组同学"),
      null,
      [
        ApprovedCampusChoice(
            ("Check three boundary cases by hand", "拿三组边界样例手算核对"),
            (
              "The manual check catches the index going out of bounds right away. The logic is clear now.",
              "手算一遍立刻揪出下标越界，逻辑清清楚楚"
            ),
            null,
            {'academic': 3, 'energy': -8},
            {},
            null),
        ApprovedCampusChoice((
          "Refactor the loop on the spot and time it",
          "现场重构循环并测时间片"
        ), (
          "It runs faster and reliably. Your teammate asks for your test cases.",
          "跑得又快又稳，同组同学当场要走了你的测试用例"
        ), (
          "The fix introduces a new error, so you roll back.",
          "改完旧坑又引出新报错，最后还是退回了上一版"
        ), {
          'tech': 4,
          'energy': -14
        }, {}, "tech"),
        ApprovedCampusChoice(
            (
              "Write a short script to run the regression tests in batches",
              "直接写个小脚本批量回归测试"
            ),
            (
              "It runs twenty cases in ten seconds. Two neighboring tables come over to borrow it.",
              "十秒钟跑完二十组样例，旁边两桌也凑过来借脚本用"
            ),
            null,
            {'academic': 3, 'tech': 3, 'social': 3, 'energy': -10},
            {"tech": 55},
            null)
      ],
    cast: CampusRoleStoryCast('role:workshop:code:groupmate'),
  )),
  (1,
  ScheduledCampusStory(
      "workshop:film",
      ("Film Editing Workshop", "影像剪辑工作坊"),
      (
        "“Watch it again without the music. Those two seconds feel rushed, and there’s no time to read the subtitles.”",
        "“关掉配乐再看一遍，我总觉得转场那两秒太赶，字幕根本念不完。”"
      ),
      ("Editing partner", "剪辑搭档"),
      null,
      [
        ApprovedCampusChoice(
            ("Cut five words from the longest subtitle", "把超长字幕精简掉五个词"),
            (
              "Everyone reads along silently. This time they finish just before the cut.",
              "大家齐声默念了一遍，这回节奏刚好卡在换镜前"
            ),
            null,
            {'academic': 3, 'social': 3, 'energy': -8},
            {},
            null),
        ApprovedCampusChoice((
          "Move the cut half a second earlier and hide it in the sound of the door closing",
          "把剪辑点往前挪半秒，藏进关门声里"
        ), (
          "On playback the edit is nearly invisible. People around the screening room nod.",
          "重新回放时几乎看不出切口，放映室里一片点头"
        ), (
          "The sound is a frame out. You have to realign the tracks.",
          "音画稍微错了一帧，又得重新对齐轨道"
        ), {
          'tech': 4,
          'energy': -14
        }, {}, "tech"),
        ApprovedCampusChoice(
            ("Have everyone vote on the opening shot", "组织大家投票选开场镜头"),
            (
              "Both sides compromise and agree to make another short together.",
              "原本僵持的两派各自让了一步，顺便约了下次合拍短片"
            ),
            null,
            {'social': 4, 'energy': -10},
            {"social": 50},
            null)
      ],
    cast: CampusRoleStoryCast('role:workshop:film:editor'),
  )),
  (2,
  ScheduledCampusStory(
      "workshop:interview",
      ("Interview and Oral History Workshop", "访谈与口述工作坊"),
      (
        "“I kept interrupting in the test recording. Want to ask the questions in the next take?”",
        "“刚才试录了一段，我发现自己老爱打断对方，第二版要不要换你来问？”"
      ),
      ("Interview partner", "访谈搭档"),
      null,
      [
        ApprovedCampusChoice(
            (
              "Trim the outline to three key questions and record another take",
              "把提纲缩成三个核心问题再试录"
            ),
            (
              "After a three-second pause, the guest volunteers the detail you needed.",
              "留出三秒停顿后，对方果然自己补出了最关键的细节"
            ),
            null,
            {'academic': 3, 'energy': -8},
            {},
            null),
        ApprovedCampusChoice((
          "Set the outline aside and follow up on what they say",
          "扔开纸面提纲，顺着对方的话头追问"
        ), (
          "The conversation flows and you capture a real story that wasn’t on the outline.",
          "聊得特别自然，录到了提纲里完全没想到的真故事"
        ), (
          "The conversation wanders. You only get it back on track in the last ten minutes.",
          "话题飘得太远，最后十分钟才勉强拉回主线"
        ), {
          'social': 4,
          'energy': -14
        }, {}, "social"),
        ApprovedCampusChoice(
            (
              "Mark the timestamps as you listen and split the edit into sections",
              "边听边标时间轴，当场拆出剪辑段落"
            ),
            (
              "The footage is organized before everyone leaves, saving a night of rework.",
              "散场前素材就已经理顺，省掉一整晚返工"
            ),
            null,
            {'academic': 3, 'tech': 3, 'energy': -10},
            {"academic": 55},
            null)
      ],
    cast: CampusRoleStoryCast('role:workshop:interview:interview-partner'),
  )),
  (3,
  ScheduledCampusStory(
      "workshop:photo",
      ("Photography Critique Workshop", "摄影评图工作坊"),
      (
        "“I can’t pick between these backlit shots. One keeps the sunset; the other shows the face better. Which would you use?”",
        "“两张逆光片我挑花眼了，一张留住了晚霞，一张人脸更清楚，你选哪张？”"
      ),
      ("Photography club member", "摄影社同学"),
      null,
      [
        ApprovedCampusChoice(
            (
              "Keep the clearer face because it suits the theme",
              "按拍摄主题帮他留人脸更清的那张"
            ),
            (
              "He relaxes: “I just needed someone to make the call.”",
              "他松了口气：“我就缺个人帮我拍板，”"
            ),
            null,
            {'social': 3, 'energy': -8},
            {},
            null),
        ApprovedCampusChoice((
          "Mask the edges with white paper to try a new crop",
          "拿白纸遮边试个新裁法重新构图"
        ), (
          "With the clutter gone, even a cyclist in the background becomes a highlight.",
          "裁掉杂乱边角后，连背景里骑车的人都成了点睛之笔"
        ), (
          "The crop feels cramped, so you go back to the original.",
          "裁得太紧显得画面发闷，还是换回了原图"
        ), {
          'tech': 4,
          'social': 3,
          'energy': -14
        }, {}, "tech"),
        ApprovedCampusChoice(
            (
              "Make a set out of the candid shots of everyone laughing after the group photo",
              "挑出合照后大家笑场的抓拍排成组图"
            ),
            (
              "The set comes alive; they send you the originals when it’s over.",
              "整组照片一下活了，对方散场就把原图发给了你"
            ),
            null,
            {'social': 4, 'energy': -10},
            {"social": 55},
            null)
      ],
    cast: CampusRoleStoryCast('role:workshop:photo:photographer'),
  )),
  (4,
  ScheduledCampusStory(
      "workshop:reading",
      ("Reading and Translation Workshop", "共读与译注工作坊"),
      (
        "“I tried two ways to translate this pun. Neither feels quite right. Want to read it aloud in parts?”",
        "“这句双关我试了两种译法，总觉得哪边都差点意思，咱俩分角色念一遍？”"
      ),
      ("Reading group member", "读书会同学"),
      null,
      [
        ApprovedCampusChoice(
            (
              "Read both translations aloud and listen to the rhythm",
              "把两版译法逐字念出来听节奏"
            ),
            (
              "On the second version, everyone laughs without needing an explanation.",
              "念到第二版时谁都没解释，大家直接笑出了声"
            ),
            null,
            {'academic': 3, 'energy': -8},
            {},
            null),
        ApprovedCampusChoice((
          "Use the letter at the end to infer the hidden tone at the beginning",
          "结合结尾那封信，反推开头的隐藏语气"
        ), (
          "Reading the opening greeting again, everyone hears the distance beneath the politeness.",
          "回头再读第一段问候，整屋人都品出了那层客套下的疏离"
        ), (
          "Your interpretation goes a little far; a classmate laughs and brings you back to the text.",
          "解读有点绕远，被旁边同学笑着拉回了文本本身"
        ), {
          'academic': 4,
          'energy': -14
        }, {}, "academic"),
        ApprovedCampusChoice(
            (
              "Make a bilingual notes page and share it with the group",
              "现场整理一页双语批注共享给全组"
            ),
            (
              "Everyone takes a picture and agrees to meet again next week.",
              "大家纷纷拍照存底，约好下周继续碰头"
            ),
            null,
            {'academic': 3, 'social': 3, 'energy': -10},
            {"academic": 60},
            null)
      ],
    cast: CampusRoleStoryCast('role:workshop:reading:reader'),
  )),
  (5,
  ScheduledCampusStory(
      "workshop:research",
      ("Research Methods Workshop", "科研方法工作坊"),
      (
        "“We’re using the same data, but our controls are completely different. Want to put them on one slide?”",
        "“我们俩用的是同一套数据，但对照组设法完全相反，要不要拼一页图比比看？”"
      ),
      ("Xiao Zhou", "小周"),
      null,
      [
        ApprovedCampusChoice(
            (
              "Align the variable definitions before making a table",
              "先把两边的变量定义对齐再画表"
            ),
            (
              "You discover that even the sample filters differ, and avoid a major mistake.",
              "一对齐才发现两边连样本筛选标准都不一样，少踩个大坑"
            ),
            null,
            {'academic': 3, 'tech': 3, 'energy': -8},
            {},
            null),
        ApprovedCampusChoice((
          "Write a quick comparison script and overlay the curves",
          "现场写段对照代码把两条曲线叠一起"
        ), (
          "The differences are obvious. A passing instructor stops for another look.",
          "差异点一目了然，老师路过还停下来多看了两眼"
        ), (
          "The formats don’t match, so you leave the errors for the next session.",
          "格式没对齐报错半天，只能先留着下回再跑"
        ), {
          'tech': 4,
          'energy': -14
        }, {}, "tech"),
        ApprovedCampusChoice(
            (
              "Combine the two methods into one joint hypothesis",
              "把两种方法合并成一个联合假设"
            ),
            (
              "Two unrelated projects turn into a new direction.",
              "原本各干各的题目，聊着聊着拼出了一个新方向"
            ),
            null,
            {'academic': 3, 'tech': 3, 'social': 3, 'energy': -10},
            {"tech": 60},
            null)
      ],
    cast: CampusRoleStoryCast('peer:zhou'),
  )),
  (27,
  ScheduledCampusStory(
      "acad:majorMixer",
      ("Cross-Major Roundtable", "跨专业沙龙"),
      (
        "Students from different majors fill the table. By the third course they discuss, they realize the problems they’re stuck on might fit together.",
        "圆桌坐了一圈不同专业的同学，聊到第三门课时才发现，各自卡壳的问题正好能拼到一块。"
      ),
      ("Xiao Chen", "小陈"),
      "majorMixer",
      [
        ApprovedCampusChoice(
            (
              "Listen closely to the other majors’ project ideas",
              "认真听完其他专业的选题思路"
            ),
            (
              "You write down two courses outside your field that you want to take next term and leave with a broader view.",
              "记下两门下学期想选的跨界课，视野宽了不少"
            ),
            null,
            {
              'academic': 3,
              'social': 3,
              'crossMajorCourseCount': 1,
              'energy': -12
            },
            {},
            null),
        ApprovedCampusChoice((
          "Pitch a small interdisciplinary idea and find collaborators",
          "当场提个跨学科小点子找搭子共创"
        ), (
          "Two people from different majors volunteer and start a document on the spot.",
          "真有两个不同专业的同学举手加入，当场建了文档"
        ), (
          "The idea is a little too big, so everyone agrees to read up on it first.",
          "想法有点太大，大家聊完决定先各自回去查文献"
        ), {
          'academic': 4,
          'social': 3,
          'energy': -18,
          'crossMajorCourseCount': 1
        }, {}, "academic"),
        ApprovedCampusChoice(
            (
              "Help someone in another major untangle their data problem",
              "帮对面专业同学拆解了他们卡住的数据环节"
            ),
            (
              "They’re relieved and introduce you to someone who could advise you in their department.",
              "对面直呼救命，转头就把他们系的导师介绍给了你"
            ),
            null,
            {'tech': 3, 'social': 4, 'crossMajorCourseCount': 1, 'energy': -14},
            {"tech": 60},
            null)
      ], tags: {CampusContentTag.crossMajor},
    cast: CampusRoleStoryCast('peer:yan'),
  )),
  (28,
  ScheduledCampusStory(
      "acad:ecoHumanities",
      ("Environmental Humanities Roundtable", "生态人文圆桌"),
      (
        "Maps of how Kunshan’s waterways have changed over the last decade cover the table. The instructor asks each of you to name the change that matters most from your field’s perspective.",
        "桌面上摊着昆山近十年的水系变迁图，老师让大家从自己专业角度说一句最在意的变化。"
      ),
      ("Facilitating professor", "主持老师"),
      "ecoHumanities",
      [
        ApprovedCampusChoice(
            (
              "Use the maps to put together two pages of observations",
              "结合手头地图整理两页观察笔记"
            ),
            (
              "You connect the scattered news reports and observations you’ve made in the field.",
              "把平时散落的新闻和实地观察串成了一条线"
            ),
            null,
            {'academic': 3, 'energy': -12},
            {},
            null),
        ApprovedCampusChoice((
          "Compare quantitative indicators with interviews in an impromptu talk",
          "拿定量指标对照人文访谈做一次即兴发言"
        ), (
          "The instructor likes the angle and suggests turning it into a course paper.",
          "老师点头说这个切入点很扎实，建议写成课程论文"
        ), (
          "You get a definition in the data wrong, and a classmate gently corrects you.",
          "数据口径没记准，被旁边同学温和纠正了一下"
        ), {
          'academic': 4,
          'tech': 3,
          'energy': -18
        }, {}, "academic"),
        ApprovedCampusChoice(
            (
              "Invite a few interesting speakers to keep talking by the lake",
              "散场约几位发言精彩的同学去湖边接着聊"
            ),
            (
              "You end up forming a team for next month’s fieldwork.",
              "聊着聊着敲定了下个月的实地调研小队"
            ),
            null,
            {'social': 4, 'academic': 3, 'energy': -14},
            {"social": 55},
            null)
      ],
    cast: CampusRoleStoryCast('role:acad:ecoHumanities:instructor'),
  )),
  (29,
  ScheduledCampusStory(
      "acad:guestLecture",
      ("Guest Lecture", "嘉宾讲座"),
      (
        "The industry guest has just finished their last slide. With ten minutes left, the host asks the audience for questions.",
        "行业嘉宾刚讲完最后一页 PPT，离散场还剩十分钟，主持人举着话筒问台下有没有提问。"
      ),
      null,
      "guestLecture",
      [
        ApprovedCampusChoice(
            (
              "Photograph the key framework and reading list for your notes",
              "把关键框架和推荐书单拍照记进笔记"
            ),
            (
              "Organizing your notes afterward clears up several fuzzy concepts.",
              "回去整理完笔记，很多模糊的概念一下通透了"
            ),
            null,
            {'academic': 3, 'tech': 3, 'energy': -12},
            {},
            null),
        ApprovedCampusChoice((
          "Ask about a technical detail from the real-world case",
          "举手针对刚才的落地案例追问一个技术细节"
        ), (
          "“That’s exactly the question,” the guest says, and gives you their email afterward.",
          "嘉宾笑着说“问到点子上了”，散场还留了邮箱给你"
        ), (
          "The microphone squeals and nerves make your question more roundabout than planned.",
          "话筒有点啸叫，紧张之下问得比心里想的绕了点"
        ), {
          'tech': 4,
          'social': 3,
          'energy': -18
        }, {}, "tech"),
        ApprovedCampusChoice(
            (
              "Bring up your short summary and talk with the guest for three minutes afterward",
              "散场后拿自己的小总结上前和嘉宾聊三分钟"
            ),
            (
              "They praise how thoroughly you prepared and invite you to send an internship application.",
              "对方夸你功课做得细，让你有空把实习简历发过去"
            ),
            null,
            {'tech': 3, 'social': 4, 'energy': -14},
            {"academic": 65},
            null)
      ],
    cast: CampusRoleStoryCast('role:acad:guestLecture:moderator', name: ('Host', '主持人')),
  )),
  (32,
  ScheduledCampusStory(
      "acad:makerShow",
      ("Maker Fair Booth", "创客展摆摊"),
      (
        "The atrium booth has just powered up and a crowd is forming. Right before the demo, a light flashes on your prototype.",
        "中庭展位刚通上电，路过的同学越聚越多，你的原型机却在演示前突然闪了一下灯。"
      ),
      ("Project partner", "项目搭档"),
      "makerShow",
      [
        ApprovedCampusChoice(
            (
              "Switch to the recorded demo and explain how it works",
              "先切到录好的演示视频把原理讲清楚"
            ),
            (
              "The audience follows along and nobody notices the hiccup.",
              "观众听得明白，没人察觉刚才的小插曲"
            ),
            null,
            {'tech': 3, 'social': 3, 'energy': -12},
            {},
            null),
        ApprovedCampusChoice((
          "Reseat the cables and restart it on the spot to demo real hardware",
          "当场拔插接线热重启，坚持跑真机演示"
        ), (
          "When it runs smoothly, everyone around the booth applauds.",
          "真机丝滑跑起来那一刻，围观的同学直接鼓起掌"
        ), (
          "The restart takes half a minute too long and the moment gets a little awkward.",
          "重启慢了半分钟，气氛稍微有点尴尬"
        ), {
          'tech': 5,
          'social': 3,
          'energy': -18
        }, {}, "tech"),
        ApprovedCampusChoice(
            (
              "Let visitors try the prototype and collect feedback",
              "邀请围观同学亲手上手试玩，收集改进反馈"
            ),
            (
              "You fill a page with useful ideas and recruit two new members.",
              "一下记了满满一页真实体验建议，还拉到了两个新成员"
            ),
            null,
            {'tech': 3, 'social': 4, 'energy': -14},
            {"social": 60},
            null)
      ],
    cast: CampusRoleStoryCast('role:acad:makerShow:project-partner'),
  )),
  (33,
  ScheduledCampusStory(
      "acad:paperDraft",
      ("Paper Chain ①: Drafting", "论文链 ① · 初稿动笔"),
      (
        "The main results are in, but the document is still on its blank title page. Your advisor asks: “Can we get the problem statement and key comparison plots in place this week?”",
        "主实验结果已经齐了，文档还停在空白的标题页。导师发消息问：“这周能把问题定义和核心对照图先立起来吗？”"
      ),
      ("Research advisor", "科研导师"),
      "paperDraft",
      [
        ApprovedCampusChoice(
            ("Outline the figures and limitations first", "先把实验图表和局限性列成提纲"),
            ("You have a structure to build on next week.", "提纲和核心论点都搭好了，下周直接往里填内容就行"),
            null,
            {'academic': 3, 'tech': 3, 'energy': -12},
            {},
            null),
        ApprovedCampusChoice((
          "Write first drafts of the introduction and methods in one sitting",
          "一口气把引言和方法两节初稿写完"
        ), (
          "The argument holds together, and your advisor replies, “Much faster than expected.”",
          "逻辑一口气贯通，导师看完回复“比预期快得多”"
        ), (
          "You run out of energy near the end, and the second half repeats itself and needs serious revision.",
          "写到后面精力见底，后半段有些重复需要大改"
        ), {
          'academic': 4,
          'tech': 4,
          'energy': -18
        }, {}, "academic"),
        ApprovedCampusChoice(
            ("Align the key citations as you write", "边写边把核心引用一次性对齐"),
            (
              "The first draft is ready for someone to review, saving a great deal of rework.",
              "初稿直接达到可投读的标准，省下大量返工时间"
            ),
            null,
            {'academic': 4, 'tech': 4, 'energy': -14},
            {"academic": 65},
            null)
      ],
    cast: CampusSoloStoryCast(),
  )),
  (34,
  ScheduledCampusStory(
      "acad:paperSubmit",
      ("Paper Chain ②: Submission Night", "论文链 ② · 投稿前夜"),
      (
        "The submission site closes in three hours. Your PDF is two lines over the page limit and several references still use different formats.",
        "离投稿系统关闭还有三小时，PDF 页数刚好超了两行，引用格式还有几处不统一。"
      ),
      ("Lab partner", "实验室搭档"),
      "paperSubmit",
      [
        ApprovedCampusChoice(
            (
              "Tighten the wording line by line until it meets the page limit",
              "逐条精简措辞把版面压回页数限制"
            ),
            (
              "You get a submission number forty minutes before the deadline and finally exhale.",
              "赶在截止前四十分钟拿到投稿编号，长出一口气"
            ),
            null,
            {'academic': 3, 'tech': 3, 'energy': -12},
            {},
            null),
        ApprovedCampusChoice((
          "Redraw the last blurry figure as a sharp vector graphic",
          "把最后一张模糊的图重绘成高清矢量图"
        ), (
          "The paper looks much better, and you submit with twenty minutes to spare.",
          "整篇论文质感立马上去了，卡点前二十分钟顺利提交"
        ), (
          "An export error takes half an hour to fix. You send it right on the deadline, heart racing.",
          "导图报错折腾了半小时，心跳加速压线才交上"
        ), {
          'tech': 5,
          'energy': -18
        }, {}, "tech"),
        ApprovedCampusChoice(
            (
              "Run a script to check citations and renumber figures and tables",
              "跑一遍自检脚本批量修正引用与图表编号"
            ),
            (
              "You submit an hour early with no formatting mistakes. Your teammate is impressed.",
              "零格式瑕疵提前一小时提交，搭档直呼稳健"
            ),
            null,
            {'academic': 4, 'tech': 4, 'energy': -14},
            {"tech": 70},
            null)
      ],
    cast: CampusSoloStoryCast(),
  )),
  (35,
  ScheduledCampusStory(
      "acad:paperReply",
      ("Paper Chain ③: Reviewer Response", "论文链 ③ · 审稿意见回复"),
      (
        "The reviews are in. Two reviewers like the direction; the third has a string of questions about one additional baseline.",
        "审稿意见回来了，三位审稿人里两位肯定了思路，第三位揪着一个额外基线追问了好几条。"
      ),
      ("Research advisor", "科研导师"),
      "paperReply",
      [
        ApprovedCampusChoice(
            (
              "Answer the theoretical objections one by one and be candid about the experiment’s limits",
              "先逐条回应理论质疑，坦诚说明实验边界"
            ),
            (
              "The response is measured and clear. Your advisor approves and sends it right away.",
              "回复信写得克制有理，导师确认后第一时间发了回去"
            ),
            null,
            {'academic': 4, 'tech': 3, 'energy': -12},
            {},
            null),
        ApprovedCampusChoice((
          "Run the additional comparison the reviewer asked for overnight",
          "连夜补跑审稿人点名的那组对照实验"
        ), (
          "The new results comfortably beat the baseline, so you can answer with confidence.",
          "新数据明显压过对方提到的基线，底气十足"
        ), (
          "The results only tie, so you make the analysis more careful and detailed.",
          "数据只持平没拉开差距，只好把分析写得更细致些"
        ), {
          'tech': 6,
          'energy': -18
        }, {}, "tech"),
        ApprovedCampusChoice(
            (
              "Put the extra results and point-by-point response in a table",
              "把补跑结果和逐条回复整理成对照表附上"
            ),
            (
              "It’s easy to follow. Your advisor says, “This round looks good.”",
              "条理清清楚楚，导师看完说“这轮稳了”"
            ),
            null,
            {'academic': 4, 'tech': 5, 'energy': -14},
            {"academic": 70},
            null)
      ],
    cast: CampusSoloStoryCast(),
  )),
  (36,
  ScheduledCampusStory(
      "acad:paperDecision",
      ("Paper Chain ④: The Decision Email", "论文链 ④ · 决定信"),
      (
        "You check your inbox in the morning. The subject says “Decision Notification,” and you leave the cursor there for two seconds.",
        "清晨刷开邮箱，标题里赫然写着「Decision Notification」，光标停在邮件上顿了两秒。"
      ),
      null,
      "paperDecision",
      [
        ApprovedCampusChoice(
            (
              "Take a breath, open the email, and read the camera-ready checklist first",
              "深吸一口气点开邮件，先看终稿修改清单"
            ),
            (
              "Accepted! You send a screenshot to the project chat and the messages pour in.",
              "录用了！你把截屏发进项目群，群里直接刷屏了"
            ),
            null,
            {'academic': 5, 'tech': 5, 'energy': -12},
            {},
            null),
        ApprovedCampusChoice((
          "Invite your advisor and teammate to celebrate at a café right away",
          "立刻约上导师和搭档去咖啡厅庆祝一下"
        ), (
          "Over coffee, you settle on a direction to work on together for the next paper.",
          "大家聊着聊着定下了下一篇的合作方向"
        ), (
          "Everyone has class. You move the celebration to the weekend, still thrilled.",
          "大家刚好都有课，改成周末再聚，但心情依然飞起"
        ), {
          'social': 5,
          'energy': -18,
          'money': -30
        }, {}, "social"),
        ApprovedCampusChoice(
            (
              "Organize the open-source repository and prepare for the conference talk",
              "整理开源代码仓库，准备后续会议报告"
            ),
            (
              "Within two days of putting it on your site, a student elsewhere emails you about reproducing the work.",
              "放上主页没两天就收到外校同学发邮件讨论复现"
            ),
            null,
            {'academic': 4, 'tech': 6, 'social': 3, 'energy': -14},
            {"tech": 75},
            null)
      ],
    cast: CampusSoloStoryCast(),
  )),
];
