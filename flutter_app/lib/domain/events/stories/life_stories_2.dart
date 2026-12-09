import '../campus_story_event.dart';

import '../scheduled_story.dart';

const lifeScheduledStories = <(int, ScheduledCampusStory)>[
  (7,
  ScheduledCampusStory(
      "festival:mooncake",
      ("Sharing Mid-Autumn Mooncakes", "中秋分月饼"),
      (
        "Your roommate drops a box of mooncakes onto the dorm table. “Pork, five-nut, molten custard—want to cut them into quarters so we can try them all?”",
        "室友拎回来一盒月饼摊在宿舍桌上：“鲜肉、五仁、流心都有，全切四瓣分着尝两口？”"
      ),
      ("Roommate", "室友"),
      "dormMooncake",
      [
        ApprovedCampusChoice(
            (
              "Quarter every mooncake so each person gets a bite",
              "拿刀把每种切四瓣，一人尝一口"
            ),
            (
              "You talk over hot tea and mooncakes until eleven before getting ready for bed.",
              "热茶配月饼，聊到十一点才各自洗漱"
            ),
            null,
            {'energy': 11, 'social': 3},
            {},
            null),
        ApprovedCampusChoice((
          "Take a couple of pieces next door",
          "带两块去隔壁寝室串门"
        ), (
          "They’re already having a late snack, so you join the table.",
          "刚好碰上隔壁也在吃夜宵，直接拼成了一大桌"
        ), (
          "They’re all working on deadlines, so you leave the mooncakes on the corner of their desk and head back without bothering them.",
          "隔壁几个人正盯着电脑赶 DDL，你把月饼放他们桌角，没多打扰就退出来了。"
        ), {
          'social': 4,
          'energy': -9
        }, {}, "social"),
        ApprovedCampusChoice(
            (
              "Buy two cups of hot tea to go with the mooncakes",
              "下楼买两杯热茶回来配着吃"
            ),
            (
              "The tea cuts through the richness. Your roommate says this beats going out.",
              "热茶解腻，室友直说这顿比外头聚餐还舒坦"
            ),
            null,
            {'energy': 12, 'social': 3, 'money': -20},
            {},
            null)
      ],
    cast: CampusRoleStoryCast('roommate'),
  )),
  (8,
  ScheduledCampusStory(
      "festival:halloweenPumpkin",
      ("Halloween Pumpkin Carving", "万圣节刻南瓜"),
      (
        "Round pumpkins cover the activity-room table. A friend hands you a carving knife. “These go in the hallway tonight. What face should we give it?”",
        "活动室长桌上排满圆滚滚的南瓜，朋友递来一把小刻刀：“今晚摆廊道用的，刻个啥表情？”"
      ),
      ("Club friend", "社团朋友"),
      "pumpkinCarve",
      [
        ApprovedCampusChoice(
            ("Carve a classic grin with triangular eyes", "老老实实刻个经典三角眼笑脸"),
            (
              "An electric candle lights it up nicely in the hall.",
              "点上电子蜡烛往走廊一放，效果还挺像样"
            ),
            null,
            {'energy': 9, 'social': 3},
            {},
            null),
        ApprovedCampusChoice((
          "Use a pixel grid to carve a detailed pattern",
          "照着像素画网格刻个复杂图案"
        ), (
          "The lit outline is crisp and several people stop to take photos.",
          "透光出来轮廓特别利落，好几个路人停下来拍照"
        ), (
          "You slice the nose off and have to stick it back on with a toothpick.",
          "下刀太狠把鼻子刻断了，只好拿牙签勉强插回去"
        ), {
          'tech': 3,
          'social': 3,
          'energy': -10
        }, {}, "tech"),
        ApprovedCampusChoice(
            (
              "Carve one side each and make a two-faced pumpkin",
              "和朋友一人刻一半拼成双面南瓜灯"
            ),
            (
              "One side smiles and the other makes a face. The club votes it the best.",
              "一面微笑一面搞怪，被社团评成全场最佳"
            ),
            null,
            {'social': 4, 'energy': 9},
            {"social": 55},
            null)
      ],
    cast: CampusRoleStoryCast('role:festival:halloweenPumpkin:club-friend'),
  )),
  (9,
  ScheduledCampusStory(
      "festival:thanksgivingKitchen",
      ("Thanksgiving in the Dorm Kitchen", "感恩节宿舍厨房"),
      (
        "The dorm hallway smells like roasted chicken. Your dinner buddy leans out of the shared kitchen in an apron: “Oven’s almost done—come help chop the veggies and plate up.”",
        "公共厨房的香味飘了半条走廊，饭搭子系着围裙探出头喊你：“烤箱快好了，快来搭把手切个菜摆盘。”"
      ),
      ("Dinner buddy", "饭搭子"),
      "thanksKitchen",
      [
        ApprovedCampusChoice(
            ("Roll up your sleeves and prep the vegetables", "挽起袖子洗菜切配菜"),
            (
              "Everyone crowds around the long table. It’s livelier than the dining hall.",
              "大伙围着长桌吃得热火朝天，比食堂热闹多了"
            ),
            null,
            {'energy': 10, 'social': 3},
            {},
            null),
        ApprovedCampusChoice((
          "Volunteer to cook your favorite stir-fry",
          "自告奋勇掌勺炒个拿手菜"
        ), (
          "Half disappears as soon as it hits the table and everyone asks for the recipe.",
          "刚端上桌就被抢光一半，大家追着要菜谱"
        ), (
          "The edges burn a little, but it still tastes pretty good.",
          "火候稍微大了点，边焦了但味道还行"
        ), {
          'social': 4,
          'energy': -10
        }, {}, "energy"),
        ApprovedCampusChoice(
            (
              "Bring two bottles of sparkling drinks to dinner",
              "顺路买两瓶气泡饮料带去聚餐"
            ),
            (
              "Everyone raises a glass and no one mentions next week’s exam.",
              "一桌人举杯碰了一轮，谁都没提下周的考试"
            ),
            null,
            {'social': 4, 'energy': 10, 'money': -25},
            {},
            null)
      ],
    cast: CampusRoleStoryCast('role:festival:thanksgivingKitchen:meal-friend'),
  )),
  (10,
  ScheduledCampusStory(
      "festival:newYearDumpling",
      ("New Year’s Eve Dumplings", "跨年包饺子"),
      (
        "There’s an hour until midnight. Wrappers and filling cover the counter, and everyone’s comparing their folds to see which dumplings will hold.",
        "窗外倒计时还有一小时，公共区案板上摆着面皮和馅，大家正比谁包的饺子最不会露馅。"
      ),
      ("Roommate", "室友"),
      "newYearTable",
      [
        ApprovedCampusChoice(
            ("Fold carefully and boil a full tray", "老实捏褶子，包满一整盘下锅"),
            (
              "The dumplings come out just after midnight. Dipped in vinegar, they’re just right.",
              "零点刚过端上热腾腾的饺子，蘸着醋吃得胃里暖暖的"
            ),
            null,
            {'energy': 11, 'social': 3},
            {},
            null),
        ApprovedCampusChoice((
          "Hide a piece of candy in one dumpling for luck",
          "偷偷往一个饺子里塞颗糖当彩头"
        ), (
          "Your roommate bites into it first and jokes that the year is set.",
          "室友第一口就咬到了，笑着说今年好运稳了"
        ), (
          "You forget which dumpling it was, and nobody tastes it.",
          "下锅时自己忘了记号，结果谁也没吃出来"
        ), {
          'social': 4,
          'energy': 8
        }, {}, "social"),
        ApprovedCampusChoice(
            (
              "Get everyone together for a New Year’s postcard photo",
              "组织大伙合影发张跨年明信片"
            ),
            (
              "Everyone squeezes into the frame flashing peace signs, making it the warmest photo of the term.",
              "一屋子人挤在镜头前比耶，成了这学期最暖的一张照片"
            ),
            null,
            {'social': 5, 'energy': 9},
            {"social": 60},
            null)
      ],
    cast: CampusRoleStoryCast('roommate'),
  )),
  (11,
  ScheduledCampusStory(
      "festival:winterReturn",
      ("Back from Winter Break", "寒假收尾返校"),
      (
        "You wheel your suitcase into the dorm. The sticky notes from before break are still on your desk, and the new term’s timetable is already up.",
        "拖着行李箱推开宿舍门，书桌角还贴着放假前留的便签，新学期课表已经挂出来了。"
      ),
      null,
      "winterReturnDorm",
      [
        ApprovedCampusChoice(
            ("Unpack and make a first-week to-do list", "把行李归置整齐，列好第一周待办"),
            (
              "With a clear desk, it’s easier to get back into the swing of term.",
              "桌面清爽了，进新学期状态快了不少"
            ),
            null,
            {'academic': 3, 'energy': 9},
            {},
            null),
        ApprovedCampusChoice((
          "Read the prep materials in the library before everyone gets back",
          "趁着人还没全到，先去图书馆把预习材料翻一遍"
        ), (
          "When the instructor asks a question in the first class, you’re the only one with a ready answer.",
          "开学第一节课老师提问，只有你顺口答了上来"
        ), (
          "You get sleepy after half an hour and call it a day early.",
          "坐了半小时犯困，效率一般，早早回了宿舍"
        ), {
          'academic': 4,
          'energy': -10
        }, {}, "energy"),
        ApprovedCampusChoice(
            (
              "Share treats from home with people on your floor",
              "把从家带的特产分给同楼层同学"
            ),
            (
              "Making the rounds also gives you a good sense of how this term’s courses will go.",
              "一圈串门下来，顺便打听清了这学期各门课的节奏"
            ),
            null,
            {'social': 4, 'energy': 8},
            {},
            null)
      ],
    cast: CampusSoloStoryCast(),
  )),
  (15,
  ScheduledCampusStory(
      "festival:nationalDay",
      ("A Quiet National Day on Campus", "国庆留校慢节奏"),
      (
        "Day three of the holiday: the teaching buildings are nearly empty, the canteen has zero line, and the library window seats are all open.",
        "国庆第三天，教学楼几乎没人，食堂不用排队，连图书馆靠窗的好位置都空着一大排。"
      ),
      null,
      "nationalDayCampus",
      [
        ApprovedCampusChoice(
            (
              "Grab a library window seat and make the most of the quiet",
              "趁清静去图书馆占个窗边座位安心自习"
            ),
            (
              "Nobody interrupts you all afternoon, and you finish two weeks’ worth of reading.",
              "一整下午没人打扰，把两周的阅读任务全清了"
            ),
            null,
            {'academic': 4, 'energy': -9},
            {},
            null),
        ApprovedCampusChoice((
          "Build the little personal project you’ve been putting off",
          "一口气把拖了很久的个人小项目搭起来"
        ), (
          "Without interruptions, you work twice as fast and have a demo by evening.",
          "没杂事打断效率翻倍，晚上就跑出了初版演示"
        ), (
          "A dependency trips you up and you spend the evening in the documentation.",
          "中途卡在一个依赖冲突上，查了一晚上文档"
        ), {
          'tech': 5,
          'energy': -10
        }, {}, "tech"),
        ApprovedCampusChoice(
            (
              "Ask the group chat who’s still on campus and get hot pot together",
              "在群里喊一声，约同样留校的同学吃顿火锅"
            ),
            (
              "You fill a table with people who stayed behind and have a livelier dinner than the holiday itself.",
              "凑齐一桌留校党，吃得比过节还热闹"
            ),
            null,
            {'social': 4, 'energy': 11, 'money': -25},
            {},
            null)
      ],
    cast: CampusSoloStoryCast(),
  )),
  (20,
  ScheduledCampusStory(
      "outing:gardenWalk",
      ("A Walk in the Campus Garden", "校园花园散步"),
      (
        "Three hours of staring at a screen have left your eyes dry. Out by the sunny garden path, the bench is warm and a couple of campus cats are curled up asleep on the grass.",
        "连盯三小时屏幕眼睛直发酸，走到花园小道边，阳光刚好晒暖了长椅，几只校猫正蜷在草边打盹。"
      ),
      null,
      "gardenBenchWalk",
      [
        ApprovedCampusChoice(
            (
              "Sit in the sun for fifteen minutes without thinking about anything",
              "什么都不想，坐长椅上晒十五分钟太阳"
            ),
            (
              "Your eyes feel better, and you get more done when you head back to class.",
              "眼睛舒服多了，回教室效率高了一截"
            ),
            null,
            {'energy': 12, 'social': 4},
            {},
            null),
        ApprovedCampusChoice((
          "Crouch by the grass and gently play with a cat",
          "凑过去蹲着轻轻逗逗草边的小猫"
        ), (
          "It rubs against your trousers and rolls over, and you chat with another student there to see the cats.",
          "小猫蹭着裤脚翻肚皮，还和同样来撸猫的同学聊了起来"
        ), (
          "The cat bolts as soon as you reach out, but it’s fun just to watch.",
          "刚伸手猫就扭头跑了，不过看着也挺乐"
        ), {
          'social': 3,
          'energy': 10
        }, {}, "social"),
        ApprovedCampusChoice(
            (
              "Use the quiet to run through your afternoon presentation in your head",
              "趁着安静在脑子里把下午的展示顺一遍"
            ),
            (
              "It goes surprisingly smoothly without notes and you feel ready.",
              "没看稿子也顺顺当当过了一遍，心里稳了"
            ),
            null,
            {'academic': 3, 'energy': 9},
            {"academic": 55},
            null)
      ],
    cast: CampusSoloStoryCast(),
  )),
  (22,
  ScheduledCampusStory(
      "outing:parcelKit",
      ("Moving Supplies from the Parcel Station", "快递站抬物资"),
      (
        "The club’s supply boxes are stacked by the parcel station. The top box is split at the corner, and a sweaty classmate is looking for tape.",
        "快递站门口堆着社团刚到的几大箱物料，最上面那箱边角裂开了，同学正满头汗找胶带。"
      ),
      ("Club member", "社团同学"),
      "parcelKit",
      [
        ApprovedCampusChoice(
            (
              "Borrow tape, seal the box, and carry it back together",
              "借来胶带封好箱口，两人一起抬回去"
            ),
            (
              "Nothing falls out, and you chat the whole way.",
              "没掉一件东西，一路聊着把活干完了"
            ),
            null,
            {'social': 3, 'energy': -10},
            {},
            null),
        ApprovedCampusChoice((
          "Carry two boxes at once and save everyone a trip",
          "一口气扛起两箱替大家省一趟来回"
        ), (
          "Everything’s in the activity room in ten minutes and someone hands you cold water.",
          "十来分钟全搬进活动室，大家赶紧递来冰水"
        ), (
          "Your arms ache going up the stairs, so you take a two-minute break.",
          "上楼梯时胳膊有点酸，歇了两分钟才歇过劲"
        ), {
          'social': 4,
          'energy': -11
        }, {}, "energy"),
        ApprovedCampusChoice(
            (
              "Check the packing list before splitting up the load",
              "先按清单快速清点核对再分装搬运"
            ),
            (
              "You find a missing pack on the spot, instead of discovering it on the day of the event.",
              "当场查出商家少发了一包，省得活动当天抓瞎"
            ),
            null,
            {'academic': 3, 'social': 3, 'energy': -10},
            {"tech": 50},
            null)
      ],
    cast: CampusRoleStoryCast('role:outing:parcelKit:clubmate'),
  )),
  (24,
  ScheduledCampusStory(
      "outing:nightRun",
      ("Lakeside Night Run", "湖畔夜跑"),
      (
        "Your head feels foggy after evening study. You lace up and jog onto the lakeside track; the night breeze is cool, and a few runners ahead are already picking up pace.",
        "晚自习出来脑子有点发沉，换上跑鞋踏上环湖跑道，晚风正好，前面几个夜跑社的同学刚迈开步子。"
      ),
      null,
      "trackLaps",
      [
        ApprovedCampusChoice(
            (
              "Run three kilometers at your own pace and stretch afterward",
              "按自己节奏慢跑三公里再拉伸"
            ),
            (
              "After a light sweat and a hot shower, you’re sure you’ll sleep well.",
              "微微出汗后冲个热水澡，今晚肯定睡得特别香"
            ),
            null,
            {'energy': 12, 'academic': 4},
            {},
            null),
        ApprovedCampusChoice((
          "Dig in and match the group for five kilometers",
          "咬牙跟上前面配速冲一趟五公里"
        ), (
          "You beat your best pace and add a few of the runners afterward.",
          "破了自己最好配速，跑完和夜跑社同学加了好友"
        ), (
          "You get a stitch halfway and walk back to the dorm instead.",
          "后半程岔了点气，改快走溜达回宿舍"
        ), {
          'energy': 10,
          'social': 3
        }, {}, "energy"),
        ApprovedCampusChoice(
            ("Put on music and run two steady laps", "戴上耳机听着歌匀速刷完两圈"),
            (
              "Somewhere on the run, you work out what to do on the day’s assignment.",
              "跑完两圈，白天卡住的作业思路也顺了"
            ),
            null,
            {'energy': 12, 'academic': 3},
            {"energy": 65},
            null)
      ],
    cast: CampusSoloStoryCast(),
  )),
  (41,
  ScheduledCampusStory(
      'outing:poolSwim',
      ('A Swim at the Pool', '泳池游泳'),
      (
        'Your shoulders are stiff from sitting for days. You change into your swimsuit and head to the poolside. The lanes aren’t busy and the water’s just warm enough.',
        '连坐几天肩膀发僵，换好泳衣站到池边，今天泳道人不多，水温刚好不凉。'
      ),
      null,
      'poolSwim',
      [
        ApprovedCampusChoice(
            ('Swim a few easy laps at your own pace', '按自己节奏慢游几个来回活动开'),
            (
              'Twenty minutes in the pool loosens up your neck and shoulders.',
              '水里游完二十分钟，僵硬的肩颈一下舒展开了'
            ),
            null,
            {'energy': 12, 'academic': 4},
            {},
            null),
        ApprovedCampusChoice((
          'Set yourself a target of one thousand meters in one go',
          '给自己定个目标，一口气刷满一千米'
        ), (
          'You feel refreshed afterward and can concentrate better on your writing that evening.',
          '游完神清气爽，晚上写东西专注度高了一截'
        ), (
          'Your arms ache for the last two hundred meters. You climb out and sit for ten minutes before showering.',
          '最后两百米胳膊发酸，爬上岸歇了十分钟才去冲澡'
        ), {
          'energy': 11,
          'academic': 3
        }, {}, 'energy'),
        ApprovedCampusChoice(
            (
              'Team up with the swimmer in the next lane for a relay set',
              '和隔壁泳道的同学约着游了组接力'
            ),
            (
              'You pace each other and swim faster than usual, then head back to the dorm together.',
              '互相带着配速游得比平时快不少，游完顺路一起回了宿舍'
            ),
            null,
            {'energy': 12, 'social': 4},
            {'energy': 65},
            null),
      ],
    cast: CampusSoloStoryCast(),
  )),
  (42,
  ScheduledCampusStory(
      'outing:pianoRoom',
      ('Piano Practice', '琴房练琴'),
      (
        'Passing the arts building, you find an unlocked practice room. You sit at the piano bench, looking out at the lawn.',
        '路过艺术楼发现有间空琴房没锁，推门坐到琴凳上，窗外正好能看见草坪。'
      ),
      null,
      'pianoPracticeRoom',
      [
        ApprovedCampusChoice(
            (
              'Play your best-known piece slowly to loosen up your fingers',
              '慢慢弹一遍最熟的曲子放松手指'
            ),
            (
              'After ten minutes at the piano, the noise in your head has quieted down.',
              '弹完十分钟，脑子里乱糟糟的杂念一下静了下来'
            ),
            null,
            {'energy': 12, 'academic': 4},
            {},
            null),
        ApprovedCampusChoice((
          'Try the fast passage you got stuck on last time',
          '趁手感不错，把上次卡住的那段快板顺下来'
        ), (
          'You flubbed the same bar three times before. This time you get it in one, and you can’t help feeling pleased.',
          '连错三遍的小节这次一次过了，心里暗爽'
        ), (
          'You still miss two notes, so you laugh, close the lid and call it a break.',
          '还是弹错两个音，索性合上琴盖笑着歇了'
        ), {
          'energy': 10,
          'academic': 3
        }, {}, 'tech'),
        ApprovedCampusChoice(
            (
              'Play an improvised duet with the student from the next room',
              '碰上隔壁琴房的同学来串门，两人即兴合了一段四手联弹'
            ),
            (
              'You play surprisingly well together and agree to perform at the next club show.',
              '配合得意外默契，约好下次社团演出一起上台'
            ),
            null,
            {'energy': 11, 'social': 5},
            {'social': 55},
            null),
      ],
    cast: CampusSoloStoryCast(),
  )),
];
