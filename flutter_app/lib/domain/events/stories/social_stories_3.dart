import '../../models/campus_content_tag.dart';
import '../campus_story_event.dart';

import '../scheduled_story.dart';

const socialScheduledStories = <(int, ScheduledCampusStory)>[
  (6,
  ScheduledCampusStory(
      "festival:midAutumnRiddle",
      ("Mid-Autumn Lantern Riddles", "中秋猜灯谜"),
      (
        "A row of paper lanterns hangs over the plaza. Students crowd around the riddles, and the hardest one has stumped everyone.",
        "广场挂了一排纸灯笼，摊位前挤满猜谜的同学，最后一条难谜半天没人揭下来。"
      ),
      null,
      "midAutumn",
      [
        ApprovedCampusChoice(
            (
              "Solve two easy riddles and trade them for a small lantern",
              "挑两条简单的猜中换个小灯笼"
            ),
            (
              "You carry it around the lake in the pleasant autumn breeze.",
              "提着纸灯笼绕湖走了一圈，秋风吹得很舒服"
            ),
            null,
            {'energy': 10, 'social': 3},
            {},
            null),
        ApprovedCampusChoice((
          "Squeeze to the front and tackle the final riddle",
          "挤到前面把压轴灯谜揭了"
        ), (
          "The stallholder applauds when you get it and gives you a snack.",
          "答对那一刻摊主直接鼓掌，送了份小零食"
        ), (
          "You guess the wrong radical and laugh with the students beside you.",
          "猜偏了一个偏旁，和旁边同学一起笑场"
        ), {
          'academic': 3,
          'social': 3,
          'energy': -9
        }, {}, "academic"),
        ApprovedCampusChoice(
            (
              "Team up with someone you know and solve five for the prizes",
              "拉上朋友组队连猜五条分奖品"
            ),
            (
              "Working together, you win the stall’s mooncake voucher.",
              "一人想一半，把摊位上的月饼券赢走了"
            ),
            null,
            {'social': 4, 'energy': 9},
            {"social": 50},
            null)
      ],
    cast: CampusRoleStoryCast('role:festival:midAutumnRiddle:riddle-player', name: ('Student at the lantern stall', '猜灯谜的同学')),
  )),
  (12,
  ScheduledCampusStory(
      "festival:earthDay",
      ("Earth Day", "世界地球日"),
      (
        "Sorting bins and grabbers line the lawn. An environmental club member hands you canvas gloves. “Pick up litter for half an hour and get a plant?”",
        "草坪边摆着分类桶和夹子，环保社同学递来一双帆布手套：“绕校园捡半小时垃圾换绿植，来不来？”"
      ),
      ("Environmental club member", "环保社同学"),
      "earthDay",
      [
        ApprovedCampusChoice(
            (
              "Fill a bag around the lake and pick up a little succulent",
              "绕湖边走一圈捡满一袋，领盆小多肉"
            ),
            (
              "Even seeing it in the corner of your desk lifts your mood.",
              "多肉摆在书桌角，看着心情都轻快了"
            ),
            null,
            {'energy': 9, 'social': 3},
            {},
            null),
        ApprovedCampusChoice((
          "Clear old plastic bottles out of the bushes and corners",
          "去灌木丛和角落把陈年塑料瓶清干净"
        ), (
          "You fill two large bags, and the club lead makes sure your volunteer hours are logged.",
          "清出整整两大袋，社长特意记了你的志愿时长"
        ), (
          "A branch brushes dirt on your face, so you hurry back to wash it off.",
          "被树枝刮了点灰，回去赶紧洗了把脸"
        ), {
          'social': 4,
          'academic': 3,
          'energy': -10
        }, {}, "energy"),
        ApprovedCampusChoice(
            (
              "Help the club put together a quick tally of campus recycling",
              "帮社团整理校园垃圾分类小统计"
            ),
            (
              "People stop to read the simple charts on the display board.",
              "几张简明图表贴在展板上，路过的人都在看"
            ),
            null,
            {'academic': 3, 'social': 3, 'energy': 8},
            {"academic": 55},
            null)
      ],
    cast: CampusRoleStoryCast('role:festival:earthDay:environment-club-member'),
  )),
  (13,
  ScheduledCampusStory(
      "festival:springPicnic",
      ("Spring Picnic on the Lawn", "春游草坪野餐"),
      (
        "It’s sunny and mild for once. A friend waves from a picnic blanket: “Bring something to eat and get some sun. No laptops today.”",
        "难得天晴不冷不热，朋友在草坪上铺好野餐垫冲你招手：“带点吃的来晒太阳，今天谁都不准开电脑。”"
      ),
      ("Friend", "朋友"),
      "springPicnic",
      [
        ApprovedCampusChoice(
            (
              "Lie on the blanket and clear your head for half an hour",
              "躺垫子上吹半小时风彻底放空"
            ),
            (
              "Listening to the breeze with your eyes shut takes the edge off several late nights.",
              "闭眼听了一会儿风声，连着熬夜攒的疲惫散了一大半"
            ),
            null,
            {'energy': 12, 'social': 4},
            {},
            null),
        ApprovedCampusChoice((
          "Get a few nearby groups together for Frisbee",
          "拿飞盘拉着旁边几组一起玩"
        ), (
          "Everyone’s laughing by halftime, and you meet students from several majors.",
          "半场下来满草坪都是笑声，新认识了好几个不同专业的同学。"
        ), (
          "The disc lands in a bush and takes ten minutes to find. Everyone doubles over laughing.",
          "飞盘甩进灌木丛找了十分钟，大家笑得直不起腰"
        ), {
          'social': 4,
          'energy': -9
        }, {}, "social"),
        ApprovedCampusChoice(
            ("Pick up cut fruit and cold drinks on the way", "顺路买份切果和冷饮带过去"),
            (
              "Everyone compliments your fruit platter. You chat all afternoon.",
              "果盘一摆出来就被夸会挑，聊了一整个下午"
            ),
            null,
            {'energy': 12, 'social': 4, 'money': -20},
            {},
            null)
      ],
    cast: CampusRoleStoryCast('role:festival:springPicnic:picnic-friend'),
  )),
  (14,
  ScheduledCampusStory(
      "festival:mayDayTrip",
      ("May Day Day Trip", "五一周边短途"),
      (
        "On the first morning of the break, a classmate meets you by the campus gate: “The old town is twenty minutes by train—want to get away for half a day?”",
        "小长假第一天早上，同学在校门口朝你招手：“高铁二十分钟就到隔壁老街，出去逛半天喘口气？”"
      ),
      ("Travel companion", "同行同学"),
      "mayDayTripScene",
      [
        ApprovedCampusChoice(
            (
              "Sleep in on campus and clear your backlog of chores",
              "留校睡个自然醒，把积压的杂事清掉"
            ),
            (
              "No alarm for once. Getting through your list is a relief.",
              "难得没闹钟，清完待办整个人轻松不少"
            ),
            null,
            {'energy': 12, 'academic': 3},
            {},
            null),
        ApprovedCampusChoice((
          "Buy a ticket on the spot and spend half a day exploring the old streets on foot",
          "说走就走，买票去老街暴走半天"
        ), (
          "You avoid the main drag, find a proper local noodle shop down an alley, and come back refreshed.",
          "避开主街钻进小巷吃了顿地道面馆，回来满血复活"
        ), (
          "The sights are packed. Your legs ache after all the queues.",
          "景区人挤人，排完队回来腿有点酸"
        ), {
          'social': 4,
          'energy': -10,
          'money': -30
        }, {}, "energy"),
        ApprovedCampusChoice(
            (
              "Get four people together and split a ride to a lake outside town",
              "提前约齐四个人拼车去郊外湖边"
            ),
            (
              "Splitting the fare helps, and you take plenty of group photos in the lake breeze.",
              "车费平摊便宜不少，吹着湖风拍了一堆合照"
            ),
            null,
            {'social': 5, 'energy': 10, 'money': -20},
            {"social": 55},
            null)
      ],
    cast: CampusRoleStoryCast('role:festival:mayDayTrip:trip-friend'),
  )),
  (16,
  ScheduledCampusStory(
      "outing:galleryTour",
      ("Gallery Tour", "画廊导览"),
      (
        "There’s a new show in the atrium gallery. A student curator says, “I’m about to take a ten-minute tour around. Want to come?”",
        "中庭展厅刚换了新展，策展的同学站在入口：“刚好要带一轮十分钟导览，来听听不？”"
      ),
      ("Student curator", "策展同学"),
      "galleryTalk",
      [
        ApprovedCampusChoice(
            (
              "Follow the tour and take your time looking at the work",
              "跟着听完导览，慢慢把几幅画看完"
            ),
            (
              "Knowing how the pieces came about makes them much more interesting.",
              "听懂了背后的创作背景，觉得比干看有意思多了"
            ),
            null,
            {'energy': 10, 'academic': 3},
            {},
            null),
        ApprovedCampusChoice((
          "Bring up an idea from another field during questions",
          "在提问环节抛个跨学科视角的看法"
        ), (
          "The curator’s eyes light up, and they keep chatting with you for ten minutes afterward.",
          "策展同学眼睛一亮，散场特意拉着你多聊了十分钟"
        ), (
          "The question is a little heavy on jargon, and the room goes quiet for a moment.",
          "问得有点偏专业术语，现场小小冷场了两秒"
        ), {
          'academic': 3,
          'social': 3,
          'energy': -10
        }, {}, "academic"),
        ApprovedCampusChoice(
            (
              "Cover the sign-in desk for half an hour and chat about the exhibits",
              "帮着照看半小时签到台并和观众聊展品"
            ),
            (
              "You end up meeting an art instructor and several upper-year students.",
              "还认识了艺术课老师和几位高年级学长"
            ),
            null,
            {'social': 4, 'energy': -10},
            {"social": 50},
            null)
      ],
    cast: CampusRoleStoryCast('role:outing:galleryTour:student-guide'),
  )),
  (17,
  ScheduledCampusStory(
      "outing:kunquOpera",
      ("Trying Kunqu Opera", "昆曲体验"),
      (
        "A clear bamboo flute carries from the rehearsal stage. A Kunqu club member demonstrating the footwork waves you over: “Don’t just watch from the aisle—come try a couple of steps.”",
        "剧场排练台上传来清亮的笛声，昆曲社同学正带着大家走台步，朝你抬抬手：“别光在过道站着看，上来试两步？”"
      ),
      ("Kunqu club member", "戏曲社同学"),
      "kunquSinging",
      [
        ApprovedCampusChoice(
            ("Sit in the back and listen to the full scene", "坐后排安静听完一折戏"),
            (
              "The flute and singing take away the tension you’ve been carrying all week.",
              "笛声和唱腔很压躁气，紧绷了一周的神经一下松了"
            ),
            null,
            {'energy': 11, 'social': 4},
            {},
            null),
        ApprovedCampusChoice((
          "Get up and try a few spoken lines and sleeve movements",
          "上场跟着学两句念白和水袖动作"
        ), (
          "Your movements look convincing, and the club says you have a good sense of rhythm.",
          "动作还挺像模像样，社团同学直夸你节奏感好"
        ), (
          "Your arm and leg move on the same side and the whole room bursts out laughing.",
          "手脚稍微同边顺拐，逗得全场笑成一片"
        ), {
          'social': 4,
          'energy': -10
        }, {}, "social"),
        ApprovedCampusChoice(
            (
              "Note the references in the lyrics and look up some local Kunshan history",
              "记下唱词典故，回去查了段昆山本地史料"
            ),
            (
              "Something you learned in a humanities class connects with the tradition right in front of you.",
              "把课堂人文知识和身边的非遗对上了号"
            ),
            null,
            {'academic': 4, 'energy': 8},
            {"academic": 55},
            null)
      ],
    cast: CampusRoleStoryCast('role:outing:kunquOpera:opera-club-member'),
  )),
  (18,
  ScheduledCampusStory(
      "outing:theatreBackstage",
      ("Backstage Theatre Rehearsal", "剧场后台走台"),
      (
        "Backstage is hectic the night before the show. Lighting and props are racing for time. A friend calls, “Can you watch for the cues in the wings?”",
        "演出前夜后台乱成一团，灯光和道具都在抢时间对位，剧社朋友冲你喊：“帮我盯一下侧幕提示词！”"
      ),
      ("Theatre club member", "剧社同学"),
      "theatreNight",
      [
        ApprovedCampusChoice(
            (
              "Hold the script in the wings and track two scenes",
              "拿着台本在侧幕盯完两场"
            ),
            (
              "The scene changes are flawless, and everyone high-fives backstage at curtain call.",
              "换场一点没乱，谢幕时大伙在后台互相击掌"
            ),
            null,
            {'social': 3, 'energy': -10},
            {},
            null),
        ApprovedCampusChoice((
          "Go to the console and sort out the mixed-up lighting cues",
          "上控台帮忙理顺几条错乱的灯光 cue"
        ), (
          "The follow spot hits right on the line. The director gives you a thumbs-up.",
          "追光精准卡在台词落点上，导演直接给你竖大拇指"
        ), (
          "One change is a beat late, but the actor covers it on the fly.",
          "有一场切慢了一拍，好在演员临场接住了"
        ), {
          'tech': 4,
          'social': 3,
          'energy': -11
        }, {}, "tech"),
        ApprovedCampusChoice(
            ("Stay to strike the set and put away props", "留到最后帮大家一起拆台收道具"),
            (
              "The club treats everyone to a hot late supper. You feel much closer afterward.",
              "社团请全员吃了顿热乎夜宵，关系铁了不少"
            ),
            null,
            {'social': 4, 'money': 25, 'energy': -11},
            {"energy": 60},
            null)
      ],
    cast: CampusRoleStoryCast('role:outing:theatreBackstage:theatre-club-member'),
  )),
  (19,
  ScheduledCampusStory(
      "outing:podcastLive",
      ("Recording the Campus Podcast", "校园播客录播"),
      (
        "The red light is still off. The host slides the spare mic toward you: “It’s about picking classes and managing your day. Just talk like you normally would.”",
        "录音间红灯还没亮，主播把另一支麦推到你面前：“这期聊选课和作息，你就当平时聊天就行。”"
      ),
      ("Podcast host", "播客主播"),
      "podcastLive",
      [
        ApprovedCampusChoice(
            (
              "Share two practical tips from the outline you agreed on",
              "按提前聊好的提纲分享两条实用经验"
            ),
            (
              "The edit is genuinely useful, and several first-years like it in the comments.",
              "剪出来听着干货挺多，不少新生在评论区点赞"
            ),
            null,
            {'social': 3, 'academic': 3, 'energy': 8},
            {},
            null),
        ApprovedCampusChoice((
          "Tell them what really went wrong and the funny parts",
          "放开聊自己踩过的真坑和翻车趣事"
        ), (
          "Everyone keeps laughing. It becomes the most played episode on the channel.",
          "现场笑声不断，这期节目成了频道播放最高的一集"
        ), (
          "You nearly go off topic in your excitement, and they cut another ten minutes.",
          "说得太嗨差点跑题，后期多剪了十分钟"
        ), {
          'social': 5,
          'energy': -10
        }, {}, "social"),
        ApprovedCampusChoice(
            (
              "Clean up the noise and adjust the tracks afterward",
              "录完帮他们降噪调了下音轨"
            ),
            (
              "The voices come through clearly. The host invites you back for the next episode.",
              "人声一下清亮起来，主播约你下期再来当嘉宾"
            ),
            null,
            {'tech': 3, 'social': 3, 'energy': 8},
            {"tech": 55},
            null)
      ],
    cast: CampusRoleStoryCast('role:outing:podcastLive:host'),
  )),
  (21,
  ScheduledCampusStory(
      "outing:cultureFest",
      ("Multicultural Festival", "多元文化节"),
      (
        "Food and craft stalls line the plaza, smelling of spices and baked dough. A student behind one booth holds out a sample tray with a grin.",
        "广场一字排开各国美食和手工摊位，香料味飘得老远，摊位后的同学笑着端出试吃盘递给你。"
      ),
      ("Booth volunteer", "展位同学"),
      "cultureFestBooth",
      [
        ApprovedCampusChoice(
            ("Taste a few snacks and fill your stamp card", "边逛边尝几家小吃，把集章卡盖满"),
            (
              "You’re full, you’ve seen the stalls, and you trade the stamps for a souvenir badge.",
              "吃撑了也逛美了，换了个纪念徽章"
            ),
            null,
            {'energy': 11, 'social': 3},
            {},
            null),
        ApprovedCampusChoice((
          "Get on stage and improvise a dance with the band",
          "上台跟着乐队跳一段即兴合舞"
        ), (
          "The crowd gets into it, raising their phones and clapping along.",
          "气氛直接被带热，台下好多人举着手机一起拍手"
        ), (
          "You miss a beat, so you grin, wave, and slip off the stage.",
          "踩慢了半拍，索性笑着比了个手势溜下台"
        ), {
          'social': 5,
          'energy': -11
        }, {}, "social"),
        ApprovedCampusChoice(
            (
              "Buy two desserts from abroad for your roommate to try",
              "买两份异国甜点带回去给室友尝鲜"
            ),
            (
              "After one bite, your roommate asks where the stall is.",
              "室友尝了一口直问是哪个摊位买的"
            ),
            null,
            {'social': 4, 'energy': 9, 'money': -20},
            {},
            null)
      ],
    cast: CampusRoleStoryCast('role:outing:cultureFest:booth-host'),
  )),
  (23,
  ScheduledCampusStory(
      "outing:bayBoardGame",
      ("Dayuwan Board Game Night", "大渔湾桌游局"),
      (
        "A game has just finished at the big window table. A friend pulls out a chair: “We need one more. Strategy or a light mystery?”",
        "窗边大桌刚开完一局，朋友把空椅子拉出来：“正好缺个玩家，下把开策略局还是轻松推理？”"
      ),
      ("Board game friend", "桌游搭子"),
      "bayBoardGame",
      [
        ApprovedCampusChoice(
            (
              "Choose a light mystery game and play two rounds over snacks",
              "选轻松推理局，边吃零食边玩两把"
            ),
            (
              "Nobody has to think too hard. You spend the night laughing and blaming each other.",
              "不用费脑子，光顾着互相甩锅笑了半晚上"
            ),
            null,
            {'energy': 11, 'social': 3},
            {},
            null),
        ApprovedCampusChoice((
          "Pick a tough strategy game and plan out the resource routes",
          "开硬核策略局，认真算一波资源路线"
        ), (
          "You make a last-round comeback and win the table’s respect.",
          "最后一轮极限翻盘，整桌人都服气"
        ), (
          "You play too greedily early on, and they team up to knock you out.",
          "前期布局太贪，中盘就被联手针对出局"
        ), {
          'academic': 3,
          'social': 4,
          'energy': -11
        }, {}, "academic"),
        ApprovedCampusChoice(
            (
              "Order some fried snacks for the table while you play",
              "请大家拼份炸物边吃边玩"
            ),
            (
              "It makes the evening. You agree to play again next week.",
              "全场玩得很嗨，散场约好了下周再战"
            ),
            null,
            {'social': 5, 'energy': 9, 'money': -20},
            {},
            null)
      ], tags: {CampusContentTag.mealOuting},
    cast: CampusRoleStoryCast('role:outing:bayBoardGame:tabletop-friend'),
  )),
  (25,
  ScheduledCampusStory(
      "outing:nyuQiantan",
      ("Exchange at NYU Shanghai’s Qiantan Campus", "上纽前滩交流"),
      (
        "You take a bus to Qiantan for a half-day exchange. Over tea, students in the same major start comparing their schedules.",
        "坐大巴到前滩新校区交流半天，茶歇时碰上那边同专业的同学，两拨人立刻聊起了各自的课表。"
      ),
      ("Exchange student", "交流同学"),
      "nyuQiantan",
      [
        ApprovedCampusChoice(
            (
              "Listen to both schools’ project presentations and take notes",
              "认真听完两校学生项目展示并记笔记"
            ),
            (
              "You get several practical ideas for choosing projects.",
              "看到不少不一样的选题思路，收获挺实在"
            ),
            null,
            {'academic': 3, 'tech': 3, 'energy': -10},
            {},
            null),
        ApprovedCampusChoice((
          "Trade contact details and ask about a joint event",
          "主动上去换联系方式，聊两校合办小活动的可能"
        ), (
          "They’re also looking for partners across schools and start a group chat on the spot.",
          "对面正好也在找跨校搭子，当场拉了个小群"
        ), (
          "The conversation is friendly, but your schedules don’t line up.",
          "聊得挺客气，但彼此时间表对不上"
        ), {
          'social': 5,
          'energy': -11
        }, {}, "social"),
        ApprovedCampusChoice(
            (
              "Give a five-minute talk about your current project",
              "上台用五分钟讲了自己正在做的课题"
            ),
            (
              "Several Qiantan students ask for links to your materials afterward.",
              "台下好几位前滩同学散场来要你的资料链接"
            ),
            null,
            {'tech': 4, 'social': 3, 'energy': -10},
            {"tech": 60},
            null)
      ],
    cast: CampusRoleStoryCast('role:outing:nyuQiantan:visiting-student'),
  )),
  (37,
  ScheduledCampusStory(
      "acad:profCoffee",
      ("Coffee with Your Professor", "和教授喝咖啡"),
      (
        "Between classes you find yourself behind your professor in the coffee line. They smile: “How’s this week’s assignment going? Have five minutes to sit?”",
        "课间在咖啡台刚好排在任课教授后面，老师端着杯子笑问：“这周作业做着还行吗？有空坐五分钟聊聊？”"
      ),
      ("Course professor", "任课教授"),
      "profCoffee",
      [
        ApprovedCampusChoice(
            (
              "Ask about a concept that’s been holding you up this week",
              "请教一道这周卡住的课堂概念"
            ),
            (
              "Three sentences from your professor do more than two hours alone with the book.",
              "老师三句话点透了本质，比自己啃两小时书管用"
            ),
            null,
            {'academic': 4, 'social': 3, 'energy': -12},
            {},
            null),
        ApprovedCampusChoice((
          "Bring up an idea of your own beyond the course material",
          "顺口聊聊你对课程延伸方向的独立想法"
        ), (
          "Your professor is interested and asks if you might like to visit their group next term.",
          "老师很感兴趣，主动问你下学期愿不愿意进组看看"
        ), (
          "You rush through it, and they smile and remind you to review the basic definitions first.",
          "说得有点急，老师笑着提醒你先把基础定义再看一遍"
        ), {
          'academic': 4,
          'social': 4,
          'energy': -18
        }, {}, "academic"),
        ApprovedCampusChoice(
            ("Ask about future courses and further study", "顺便请教后续选课与深造规划"),
            (
              "Your professor gives you concrete advice and says to ask anytime you need a reference.",
              "老师给了一串非常具体的建议，还说需要推荐信随时找他"
            ),
            null,
            {'academic': 3, 'tech': 3, 'social': 4, 'energy': -14},
            {"academic": 65},
            null)
      ],
    cast: CampusDialogueStoryCast(),
  )),
  (38,
  ScheduledCampusStory(
      "acad:profLunch",
      ("Faculty Lunch", "教授午餐会"),
      (
        "A spot opens at the department’s small weekly faculty lunch. Five or six students are already at the long table talking with the professor about research and the industry.",
        "系里每周的小规模教授午餐会刚好空出一个名额，长桌上五六个同学正围着老师聊研究和行业近况。"
      ),
      ("Course professor", "任课教授"),
      "profLunch",
      [
        ApprovedCampusChoice(
            (
              "Eat a simple lunch and listen to the upper-year students talk with the professor",
              "边吃简餐边认真听学长学姐和老师对谈"
            ),
            (
              "You get a free lunch and plenty of tips on choosing courses.",
              "免费吃了顿午饭，还听到了不少选课避坑经验"
            ),
            null,
            {'energy': 6, 'academic': 3},
            {},
            null),
        ApprovedCampusChoice((
          "Fill a lull by talking about a small experiment you just ran",
          "趁冷场接个话题，分享自己最近做的小实验"
        ), (
          "The table opens up; two older students add you on WeChat afterward.",
          "大家一下聊开了，散场时好两位学长主动加了你微信"
        ), (
          "Nerves make you talk too fast, but the professor kindly helps you get back on track.",
          "紧张之下语速太快，好在老师温和地帮你圆了场"
        ), {
          'social': 4,
          'tech': 3,
          'energy': 6
        }, {}, "social"),
        ApprovedCampusChoice(
            (
              "Stay five minutes to discuss possible summer research topics",
              "饭后留五分钟和老师对了一下暑期科研课题"
            ),
            (
              "The professor notes your name and asks you to send your résumé next week.",
              "老师记下了你的名字，让你下周把简历发到邮箱"
            ),
            null,
            {'tech': 4, 'social': 4, 'energy': 6},
            {"tech": 65},
            null)
      ],
    cast: CampusDialogueStoryCast(),
  )),
  (39,
  ScheduledCampusStory(
      'outing:mammamiaPizza',
      ('Dayu Bay Pizza Night', '大渔湾披萨聚餐'),
      (
        'The oven-baked pizza arrives on a wooden board, the cheese still steaming. Your friend holds up the pizza cutter: “First slice or first photo?”',
        '窑烤披萨刚端上木盘，芝士还在冒热气，饭搭子拿着切刀问：“先抢第一块，还是先拍张照？”'
      ),
      ('Meal buddy', '饭搭子'),
      'mammamiaPizza',
      [
        ApprovedCampusChoice(
            ('Eat two big slices while they’re hot', '趁热先吃两大块把肚子填饱'),
            (
              'The crust is crisp and nicely charred. Two slices later, you feel human again.',
              '刚出炉的饼边焦香酥脆，吃完胃里舒坦多了'
            ),
            null,
            {'money': -28, 'energy': 12, 'social': 3},
            {},
            null),
        ApprovedCampusChoice((
          'Ask the person next to you for their wildest story this week',
          '拉着同桌聊起这周各自的离谱见闻'
        ), (
          'The stories keep getting better. By the last slice, you’ve already picked the next place to go.',
          '越聊越起劲，一盘披萨分完还约了下次去处'
        ), (
          'You talk so long the last slice goes cold, but everyone still has a good time.',
          '聊太嗨最后一块凉掉了，不过大家依然吃得很开心'
        ), {
          'money': -28,
          'social': 5,
          'energy': 9
        }, {}, 'social'),
        ApprovedCampusChoice(
            ('Order a snack platter for the table', '多加一份小食拼盘请大家分着吃'),
            (
              'Everyone perks up. Your friend insists on paying next time.',
              '一桌人聊得很热乎，饭搭子直说下回换他买单'
            ),
            null,
            {'money': -40, 'social': 5, 'energy': 10},
            {'social': 55},
            null),
      ], tags: {CampusContentTag.mealOuting},
    cast: CampusRoleStoryCast('role:outing:mammamiaPizza:meal-friend'),
  )),
  (40,
  ScheduledCampusStory(
      'outing:goobneChicken',
      ('Roast Chicken After the Midterm', '烤鸡约饭'),
      (
        'Right after a tough midterm, you all head to a roast chicken place. Honey-glazed chicken and iced drinks are already on the table.',
        '期中刚考完一门硬课，几个人考完试直接杀到烤鸡店，蜂蜜烤鸡配冰饮刚端上桌。'
      ),
      ('Meal buddy', '饭搭子'),
      'goobneChicken',
      [
        ApprovedCampusChoice(
            ('Put on the disposable gloves and dig in', '戴上一次性手套专心干饭回血'),
            (
              'That first bite of hot roast chicken after an exam does more for you than any supplement.',
              '考完试的第一口热烤鸡，比啥补品都管用'
            ),
            null,
            {'money': -28, 'energy': 12, 'social': 3},
            {},
            null),
        ApprovedCampusChoice((
          'Compare unusual solutions to the final exam problem over dinner',
          '边吃边复盘刚考完那道压轴题的奇葩解法'
        ), (
          'Hearing how the others solved it finally clears up a mistake you keep making.',
          '听完大家的思路，把一个易错点彻底搞明白了'
        ), (
          'Checking answers, you realize you missed a minus sign. Two more bites of chicken help take the edge off.',
          '一对答案发现自己看漏了个负号，赶紧多啃两口烤鸡压压惊。'
        ), {
          'money': -28,
          'academic': 3,
          'social': 4,
          'energy': 8
        }, {}, 'social'),
        ApprovedCampusChoice(
            (
              'Walk around Dayu Bay after dinner before heading back',
              '吃爽了顺路逛一圈大渔湾消食再回校'
            ),
            (
              'The evening breeze on the walk back to the dorm takes away half the week’s stress.',
              '吹着晚风溜达回宿舍，这周的压力清零了一半'
            ),
            null,
            {'money': -28, 'energy': 11, 'social': 4},
            {'energy': 60},
            null),
      ], tags: {CampusContentTag.mealOuting},
    cast: CampusRoleStoryCast('role:outing:goobneChicken:meal-friend'),
  )),
  (43,
  ScheduledCampusStory(
      'outing:arcadePlay',
      ('A Break at the Arcade', '电玩城放松'),
      (
        'You’re out shopping over the weekend and find an arcade upstairs. Both the rhythm game and the racing game are free. Your roommate shakes a handful of tokens: “Which one first?”',
        '周末逛到商圈楼上电玩城，音游机和赛车机正好空着，室友晃了晃手里的游戏币：“先来哪台？”'
      ),
      ('Roommate', '室友'),
      'shoppingArcadePlay',
      [
        ApprovedCampusChoice(
            (
              'Get a few tokens and play a couple of casual races',
              '换一小把币随便玩两把赛车过过瘾'
            ),
            (
              'Two laps of full-throttle drifting shake off a whole week’s frustration.',
              '油门踩到底漂移两圈，积攒一周的郁闷全甩没了'
            ),
            null,
            {'money': -20, 'energy': 12, 'social': 3},
            {},
            null),
        ApprovedCampusChoice((
          'Try a difficult rhythm chart and go for a full combo',
          '上音游机挑战一首高难谱面冲全连'
        ), (
          'You’re locked in from start to finish. A few people watching nearby start clapping.',
          '手感在线一路顺畅打完，旁边围观的路人都在鼓掌'
        ), (
          'You slip in the last ten seconds and break the combo. You and your roommate laugh in frustration.',
          '最后十秒手一滑断了连击，和室友一起扼腕大笑'
        ), {
          'money': -20,
          'energy': 10,
          'social': 4
        }, {}, 'tech'),
        ApprovedCampusChoice(
            (
              'Team up with your roommate to beat a co-op arcade game',
              '和室友双人合作打通街机闯关'
            ),
            (
              'You cover each other all the way to the final boss and take a photo with the high-score board.',
              '互相掩护一路推到关底，拿了张高分榜单合影'
            ),
            null,
            {'money': -20, 'energy': 11, 'social': 5},
            {'social': 55},
            null),
      ],
    cast: CampusRoleStoryCast('roommate'),
  )),
  (44,
  ScheduledCampusStory(
      'festival:hauntedHouse',
      ('Halloween Haunted House', '万圣节鬼屋探险'),
      (
        'A club has turned the old activity room into a Halloween haunted house. There’s a line outside and bursts of screaming and laughter inside. Your friend clutches the tickets: “Want to lead or bring up the rear?”',
        '社团把旧活动室改成了万圣节鬼屋，门口排着长队，里面时不时传出一阵尖叫和笑声，朋友攥着入场券问：“走前排还是殿后？”'
      ),
      ('Friend', '朋友'),
      'halloween',
      [
        ApprovedCampusChoice(
            (
              'Stay in the middle of the group and take it slow',
              '老实跟在队伍中间慢慢走完'
            ),
            (
              'A prop around the corner makes you jump, but everyone comes out laughing.',
              '虽然被拐角道具吓了一跳，但出来后大家笑成一团'
            ),
            null,
            {'energy': 10, 'social': 3},
            {},
            null),
        ApprovedCampusChoice((
          'Volunteer to lead and open all the hidden doors',
          '自告奋勇打头阵带大家推开所有暗门'
        ), (
          'You stay cool the whole way. Your friend tells you you’ve got guts.',
          '全程稳如老狗，朋友直夸你胆子真大'
        ), (
          'A student behind the curtain nails the jump scare. You leap half a foot off the ground.',
          '被躲在帘后的同学精准跳脸，吓得原地蹦起半尺高'
        ), {
          'social': 5,
          'energy': -9
        }, {}, 'energy'),
        ApprovedCampusChoice(
            (
              'Stay for half an hour as a scare actor for the next group',
              '走完不过瘾，留下来客串半小时 NPC 吓下一批同学'
            ),
            (
              'You hide in a corner and scare two people you know. It becomes the best joke of the week.',
              '藏在角落成功吓到两个朋友，成了这周最好笑的梗'
            ),
            null,
            {'social': 5, 'energy': 9},
            {'social': 60},
            null),
      ],
    cast: CampusRoleStoryCast('role:festival:hauntedHouse:friend'),
  )),
];
