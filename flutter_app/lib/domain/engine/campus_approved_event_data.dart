part of 'campus_approved_events.dart';

// Approved copy: preserve the Chinese fields when tuning numeric effects.
const approvedCampusEvents = <ApprovedCampusEvent>[
  ApprovedCampusEvent(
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
              "手算一遍立刻揪出下标越界，逻辑清清楚楚。"
            ),
            null,
            {'academic': 3, 'energy': -8},
            {},
            null),
        ApprovedCampusChoice((
          "Refactor the loop on the spot and time it",
          "现场重构循环并顺手测时间片"
        ), (
          "It runs faster and reliably. Your teammate asks for your test cases.",
          "跑得又快又稳，同组同学顺手要走了你的测试用例。"
        ), (
          "The fix introduces a new error, so you roll back.",
          "改完旧坑又引出新报错，最后还是退回了上一版。"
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
              "十秒钟跑完二十组样例，旁边两桌也凑过来借脚本用。"
            ),
            null,
            {'academic': 3, 'tech': 3, 'social': 3, 'energy': -10},
            {"tech": 55},
            null)
      ]),
  ApprovedCampusEvent(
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
              "大家齐声默念了一遍，这回节奏刚好卡在换镜前。"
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
          "重新回放时几乎看不出切口，放映室里一片点头。"
        ), (
          "The sound is a frame out. You have to realign the tracks.",
          "音画稍微错了一帧，又得重新对齐轨道。"
        ), {
          'tech': 4,
          'energy': -14
        }, {}, "tech"),
        ApprovedCampusChoice(
            ("Have everyone vote on the opening shot", "组织大家投票选开场镜头"),
            (
              "Both sides compromise and agree to make another short together.",
              "原本僵持的两派各自让了一步，顺便约了下次合拍短片。"
            ),
            null,
            {'social': 4, 'energy': -10},
            {"social": 50},
            null)
      ]),
  ApprovedCampusEvent(
      "workshop:interview",
      ("Interview and Oral History Workshop", "访谈与口述工作坊"),
      (
        "“I kept interrupting in the test recording. Want to ask the questions in the next take?”",
        "“刚才试录了一段，我发现自己老忍不住打断对方，第二版要不要换你来问？”"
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
              "留出三秒停顿后，对方果然自己补出了最关键的细节。"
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
          "聊得特别自然，录到了提纲里完全没想到的真故事。"
        ), (
          "The conversation wanders. You only get it back on track in the last ten minutes.",
          "话题飘得太远，最后十分钟才勉强拉回主线。"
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
              "散场前素材就已经理顺，省掉一整晚返工。"
            ),
            null,
            {'academic': 3, 'tech': 3, 'energy': -10},
            {"academic": 55},
            null)
      ]),
  ApprovedCampusEvent(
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
              "他松了口气：“我就缺个人帮我拍板。”"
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
          "裁掉杂乱边角后，连背景里骑车的人都成了点睛之笔。"
        ), (
          "The crop feels cramped, so you go back to the original.",
          "裁得太紧显得画面发闷，还是换回了原图。"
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
              "整组照片一下活了，对方散场就把原图发给了你。"
            ),
            null,
            {'social': 4, 'energy': -10},
            {"social": 55},
            null)
      ]),
  ApprovedCampusEvent(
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
              "念到第二版时谁都没解释，大家直接笑出了声。"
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
          "回头再读第一段问候，整屋人都品出了那层客套下的疏离。"
        ), (
          "Your interpretation goes a little far; a classmate laughs and brings you back to the text.",
          "解读有点绕远，被旁边同学笑着拉回了文本本身。"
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
              "大家纷纷拍照存底，约好下周继续碰头。"
            ),
            null,
            {'academic': 3, 'social': 3, 'energy': -10},
            {"academic": 60},
            null)
      ]),
  ApprovedCampusEvent(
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
              "一对齐才发现两边连样本筛选标准都不一样，少踩个大坑。"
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
          "差异点一目了然，老师路过还停下来多看了两眼。"
        ), (
          "The formats don’t match, so you leave the errors for the next session.",
          "格式没对齐报错半天，只能先留着下回再跑。"
        ), {
          'tech': 4,
          'energy': -14
        }, {}, "tech"),
        ApprovedCampusChoice(
            (
              "Combine the two methods into one joint hypothesis",
              "顺手把两种方法合并成一个联合假设"
            ),
            (
              "Two unrelated projects turn into a new direction.",
              "原本各干各的题目居然拼出了一个新方向。"
            ),
            null,
            {'academic': 3, 'tech': 3, 'social': 3, 'energy': -10},
            {"tech": 60},
            null)
      ]),
  ApprovedCampusEvent(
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
              "提着纸灯笼绕湖走了一圈，秋风吹得很舒服。"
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
          "答对那一刻摊主直接鼓掌，顺手送了份小零食。"
        ), (
          "You guess the wrong radical and laugh with the students beside you.",
          "猜偏了一个偏旁，和旁边同学一起笑场。"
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
              "一人想一半，居然把摊位上的月饼券赢走了。"
            ),
            null,
            {'social': 4, 'energy': 9},
            {"social": 50},
            null)
      ]),
  ApprovedCampusEvent(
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
              "热茶配月饼，聊到十一点才各自洗漱。"
            ),
            null,
            {'energy': 11, 'social': 3},
            {},
            null),
        ApprovedCampusChoice((
          "Take a couple of pieces next door",
          "顺手带两块去隔壁寝室串门"
        ), (
          "They’re already having a late snack, so you join the table.",
          "刚好碰上隔壁也在吃夜宵，直接拼成了一大桌。"
        ), (
          "They’re all working on deadlines, so you leave the plate and head back after a quick hello.",
          "隔壁都在赶 DDL，放桌角寒暄两句就回来了。"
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
              "热茶解腻，室友直说这顿比外头聚餐还舒坦。"
            ),
            null,
            {'energy': 12, 'social': 3, 'money': -20},
            {},
            null)
      ]),
  ApprovedCampusEvent(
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
              "点上电子蜡烛往走廊一放，效果还挺像样。"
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
          "透光出来轮廓特别利落，好几个路人停下来拍照。"
        ), (
          "You slice the nose off and have to stick it back on with a toothpick.",
          "下刀太狠把鼻子刻断了，只好拿牙签勉强插回去。"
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
              "一面微笑一面搞怪，被社团评成全场最佳。"
            ),
            null,
            {'social': 4, 'energy': 9},
            {"social": 55},
            null)
      ]),
  ApprovedCampusEvent(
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
              "大伙围着长桌吃得热火朝天，比食堂热闹多了。"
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
          "刚端上桌就被抢光一半，大家追着要菜谱。"
        ), (
          "The edges burn a little, but it still tastes pretty good.",
          "火候稍微大了点，边焦了但味道居然还行。"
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
              "一桌人举杯碰了一轮，谁都没提下周的考试。"
            ),
            null,
            {'social': 4, 'energy': 10, 'money': -25},
            {},
            null)
      ]),
  ApprovedCampusEvent(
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
              "零点刚过端上热腾腾的饺子，蘸醋吃得特别踏实。"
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
          "室友第一口就咬到了，笑着说今年好运稳了。"
        ), (
          "You forget which dumpling it was, and nobody tastes it.",
          "下锅时自己忘了记号，结果谁也没吃出来。"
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
              "一屋子人挤在镜头前比耶，成了这学期最暖的一张照片。"
            ),
            null,
            {'social': 5, 'energy': 9},
            {"social": 60},
            null)
      ]),
  ApprovedCampusEvent(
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
            ("Unpack and make a first-week to-do list", "把行李归置整齐，顺手列好第一周待办"),
            (
              "With a clear desk, it’s easier to get back into the swing of term.",
              "桌面清爽了，进新学期状态快了不少。"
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
          "开学第一节课老师提问，只有你顺口答了上来。"
        ), (
          "You get sleepy after half an hour and call it a day early.",
          "坐了半小时犯困，效率一般，早早回了宿舍。"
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
              "一圈串门下来，顺便打听清了这学期各门课的节奏。"
            ),
            null,
            {'social': 4, 'energy': 8},
            {},
            null)
      ]),
  ApprovedCampusEvent(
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
              "多肉摆在书桌角，看着心情都轻快了。"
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
          "清出整整两大袋，社长特意记了你的志愿时长。"
        ), (
          "A branch brushes dirt on your face, so you hurry back to wash it off.",
          "被树枝刮了点灰，回去赶紧洗了把脸。"
        ), {
          'social': 4,
          'academic': 3,
          'energy': -10
        }, {}, "energy"),
        ApprovedCampusChoice(
            (
              "Help the club put together a quick tally of campus recycling",
              "顺手帮社团整理校园垃圾分类小统计"
            ),
            (
              "People stop to read the simple charts on the display board.",
              "几张简明图表贴在展板上，路过的人都在看。"
            ),
            null,
            {'academic': 3, 'social': 3, 'energy': 8},
            {"academic": 55},
            null)
      ]),
  ApprovedCampusEvent(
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
              "闭眼听了一会儿风声，连着熬夜攒的疲惫散了一大半。"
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
          "飞盘甩进灌木丛找了十分钟，大家笑得直不起腰。"
        ), {
          'social': 4,
          'energy': -9
        }, {}, "social"),
        ApprovedCampusChoice(
            ("Pick up cut fruit and cold drinks on the way", "顺路买份切果和冷饮带过去"),
            (
              "Everyone compliments your fruit platter. You chat all afternoon.",
              "果盘一摆出来就被夸会挑，聊了一整个下午。"
            ),
            null,
            {'energy': 12, 'social': 4, 'money': -20},
            {},
            null)
      ]),
  ApprovedCampusEvent(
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
              "难得没闹钟，清完待办整个人轻松不少。"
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
          "避开主街钻进小巷吃了顿地道面馆，回来满血复活。"
        ), (
          "The sights are packed. Your legs ache after all the queues.",
          "景区人挤人，排完队回来腿有点酸。"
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
              "车费平摊便宜不少，吹着湖风拍了一堆合照。"
            ),
            null,
            {'social': 5, 'energy': 10, 'money': -20},
            {"social": 55},
            null)
      ]),
  ApprovedCampusEvent(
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
              "趁清静去图书馆占个窗边好座稳稳自习"
            ),
            (
              "Nobody interrupts you all afternoon, and you finish two weeks’ worth of reading.",
              "一整下午没人打扰，把两周的阅读任务全清了。"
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
          "没杂事打断效率翻倍，晚上就跑出了初版演示。"
        ), (
          "A dependency trips you up and you spend the evening in the documentation.",
          "中途卡在一个依赖冲突上，查了一晚上文档。"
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
              "凑齐一桌留校党，吃得比过节还热闹。"
            ),
            null,
            {'social': 4, 'energy': 11, 'money': -25},
            {},
            null)
      ]),
  ApprovedCampusEvent(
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
              "听懂了背后的创作背景，觉得比干看有意思多了。"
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
          "策展同学眼睛一亮，散场特意拉着你多聊了十分钟。"
        ), (
          "The question is a little heavy on jargon, and the room goes quiet for a moment.",
          "问得有点偏专业术语，现场小小冷场了两秒。"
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
              "顺手认识了艺术课老师和几位高年级学长。"
            ),
            null,
            {'social': 4, 'energy': -10},
            {"social": 50},
            null)
      ]),
  ApprovedCampusEvent(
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
              "笛声和唱腔很压躁气，紧绷了一周的神经一下松了。"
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
          "动作居然挺像模像样，社团同学直夸你节奏感好。"
        ), (
          "Your arm and leg move on the same side and the whole room bursts out laughing.",
          "手脚稍微同边顺拐，逗得全场笑成一片。"
        ), {
          'social': 4,
          'energy': -10
        }, {}, "social"),
        ApprovedCampusChoice(
            (
              "Note the references in the lyrics and look up some local Kunshan history",
              "顺手记下唱词典故，回去查了段昆山本地史料"
            ),
            (
              "Something you learned in a humanities class connects with the tradition right in front of you.",
              "把课堂人文知识和身边的非遗对上了号。"
            ),
            null,
            {'academic': 4, 'energy': 8},
            {"academic": 55},
            null)
      ]),
  ApprovedCampusEvent(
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
              "拿着台本在侧幕稳稳盯完两场"
            ),
            (
              "The scene changes are flawless, and everyone high-fives backstage at curtain call.",
              "换场一点没乱，谢幕时大伙在后台互相击掌。"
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
          "追光精准卡在台词落点上，导演直接给你竖大拇指。"
        ), (
          "One change is a beat late, but the actor covers it on the fly.",
          "有一场切慢了一拍，好在演员临场接住了。"
        ), {
          'tech': 4,
          'social': 3,
          'energy': -11
        }, {}, "tech"),
        ApprovedCampusChoice(
            ("Stay to strike the set and put away props", "留到最后帮大家一起拆台收道具"),
            (
              "The club treats everyone to a hot late supper. You feel much closer afterward.",
              "社团请全员吃了顿热乎夜宵，关系铁了不少。"
            ),
            null,
            {'social': 4, 'money': 25, 'energy': -11},
            {"energy": 60},
            null)
      ]),
  ApprovedCampusEvent(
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
              "剪出来听着干货挺多，不少新生在评论区点赞。"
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
          "现场笑声不断，这期节目成了频道播放最高的一集。"
        ), (
          "You nearly go off topic in your excitement, and they cut another ten minutes.",
          "说得太嗨差点跑题，后期多剪了十分钟。"
        ), {
          'social': 5,
          'energy': -10
        }, {}, "social"),
        ApprovedCampusChoice(
            (
              "Clean up the noise and adjust the tracks afterward",
              "录完顺手帮他们降噪调了下音轨"
            ),
            (
              "The voices come through clearly. The host invites you back for the next episode.",
              "人声一下清亮起来，主播约你下期再来当嘉宾。"
            ),
            null,
            {'tech': 3, 'social': 3, 'energy': 8},
            {"tech": 55},
            null)
      ]),
  ApprovedCampusEvent(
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
              "眼睛舒服多了，回教室效率高了一截。"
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
          "小猫蹭着裤脚翻肚皮，还和同样来撸猫的同学聊了起来。"
        ), (
          "The cat bolts as soon as you reach out, but it’s fun just to watch.",
          "刚伸手猫就扭头跑了，不过看着也挺乐。"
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
              "没看稿子居然顺得特别丝滑，心里稳了。"
            ),
            null,
            {'academic': 3, 'energy': 9},
            {"academic": 55},
            null)
      ]),
  ApprovedCampusEvent(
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
              "吃撑了也逛美了，顺手换了个纪念徽章。"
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
          "气氛直接被带热，台下好多人举着手机一起拍手。"
        ), (
          "You miss a beat, so you grin, wave, and slip off the stage.",
          "踩慢了半拍，索性笑着比了个手势溜下台。"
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
              "室友尝了一口直问是哪个摊位买的。"
            ),
            null,
            {'social': 4, 'energy': 9, 'money': -20},
            {},
            null)
      ]),
  ApprovedCampusEvent(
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
              "借来胶带封好箱口，两人一起稳稳抬回去"
            ),
            (
              "Nothing falls out, and you chat the whole way.",
              "没掉一件东西，一路聊着把活干完了。"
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
          "十来分钟全搬进活动室，大家赶紧递来冰水。"
        ), (
          "Your arms ache going up the stairs, so you take a two-minute break.",
          "上楼梯时胳膊有点酸，歇了两分钟才缓过来。"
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
              "当场查出商家少发了一包，省得活动当天抓瞎。"
            ),
            null,
            {'academic': 3, 'social': 3, 'energy': -10},
            {"tech": 50},
            null)
      ]),
  ApprovedCampusEvent(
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
              "不用费脑子，光顾着互相甩锅笑了半晚上。"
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
          "最后一轮极限翻盘，整桌人都服气。"
        ), (
          "You play too greedily early on, and they team up to knock you out.",
          "前期布局太贪，中盘就被联手针对出局。"
        ), {
          'academic': 3,
          'social': 4,
          'energy': -11
        }, {}, "academic"),
        ApprovedCampusChoice(
            (
              "Order some fried snacks for the table while you play",
              "顺手请大家拼份炸物边吃边玩"
            ),
            (
              "It makes the evening. You agree to play again next week.",
              "气氛直接拉满，散场约好了下周再战。"
            ),
            null,
            {'social': 5, 'energy': 9, 'money': -20},
            {},
            null)
      ]),
  ApprovedCampusEvent(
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
              "微微出汗后冲个热水澡，今晚肯定睡得特别香。"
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
          "破了自己最好配速，跑完和夜跑社同学顺手加了好友。"
        ), (
          "You get a stitch halfway and walk back to the dorm instead.",
          "后半程岔了点气，改快走溜达回宿舍。"
        ), {
          'energy': 10,
          'social': 3
        }, {}, "energy"),
        ApprovedCampusChoice(
            ("Put on music and run two steady laps", "戴上耳机听着歌匀速刷完两圈"),
            (
              "Somewhere on the run, you work out what to do on the day’s assignment.",
              "跑着跑着反而把白天的作业思路理通了。"
            ),
            null,
            {'energy': 12, 'academic': 3},
            {"energy": 65},
            null)
      ]),
  ApprovedCampusEvent(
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
              "看到不少不一样的选题思路，收获挺实在。"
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
          "对面正好也在找跨校搭子，当场拉了个小群。"
        ), (
          "The conversation is friendly, but your schedules don’t line up.",
          "聊得挺客气，但彼此时间表对不上。"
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
              "台下好几位前滩同学散场来要你的资料链接。"
            ),
            null,
            {'tech': 4, 'social': 3, 'energy': -10},
            {"tech": 60},
            null)
      ]),
  ApprovedCampusEvent(
      "outing:xjtluCup",
      ("XJTLU Cup", "西浦杯校际赛"),
      (
        "Both schools are cheering from the stands. The score is tight with ten minutes left, and a teammate wipes their face and tells you to get ready.",
        "看台上两校加油声此起彼伏，下半场还剩十分钟比分咬死，队友擦着汗喊你做好准备。"
      ),
      ("Teammate", "校队队友"),
      "xjtluCup",
      [
        ApprovedCampusChoice(
            (
              "Hand out water, note tactics, and cheer from the sideline",
              "在场边帮着递水记战术、大声加油"
            ),
            (
              "You end up hoarse, but the team keeps its spirits up.",
              "嗓子喊得有点哑，但全队士气一直在线。"
            ),
            null,
            {'energy': 10, 'social': 3},
            {},
            null),
        ApprovedCampusChoice((
          "Sub in and give it everything for the last ten minutes",
          "替补上场拼最后十分钟"
        ), (
          "You intercept on the wing and set up the winning goal. The team crowds around you at the whistle.",
          "边路抢断助攻锁定胜局，终场全队把你围在中间。"
        ), (
          "Out of energy, you misplace a pass, but the keeper saves it.",
          "体力见底传偏了一脚，好在守门员把球扑了出来。"
        ), {
          'social': 5,
          'energy': -12
        }, {}, "energy"),
        ApprovedCampusChoice(
            (
              "Organize a group photo and dinner for both teams after the match",
              "赛后牵头两校队员一起拍合照约饭"
            ),
            (
              "The game was fierce, but off the pitch you get on like friends.",
              "场上拼得凶，场下一下聊成了朋友。"
            ),
            null,
            {'social': 5, 'energy': 9},
            {"social": 60},
            null)
      ]),
  ApprovedCampusEvent(
      "outing:wuhanCherry",
      ("Winter Exchange at Wuhan University", "寒假武大访学"),
      (
        "The winter-break exchange leaves a free afternoon. Even without spring blossoms, Cherry Blossom Avenue is lively, and the trip leader checks the schedule: “Open seminar first, or walk around the old buildings?”",
        "寒假访学留了半天自由时间，樱花大道虽还没到花期，老建筑和冬日晴空依然很出片。带队同学举着手机问：“先去听那场开放讲座，还是先逛校园？”"
      ),
      ("Student trip leader", "带队同学"),
      "wuhanVisit",
      [
        ApprovedCampusChoice(
            (
              "Photograph some older buildings, then try the cafeteria",
              "先逛一圈老建筑拍几张照，再去食堂尝鲜"
            ),
            (
              "The break from the usual rush leaves you feeling restored.",
              "难得从紧绷的周常里跳出来，整个人彻底回血。"
            ),
            null,
            {'energy': 12, 'social': 3},
            {},
            null),
        ApprovedCampusChoice((
          "Slip into a nearby department’s advanced seminar",
          "溜进旁边院系旁听一节高阶研讨课"
        ), (
          "A case from the lecture fills a gap in your paper.",
          "老师讲的案例刚好补上了你论文的盲区。"
        ), (
          "It moves too fast to follow fully, but you take down a few terms to look up later.",
          "进度太快听得一知半解，记了几个关键词回去再查。"
        ), {
          'academic': 4,
          'tech': 3,
          'energy': -11
        }, {}, "academic"),
        ApprovedCampusChoice(
            (
              "Walk with a local student and swap reading lists",
              "和当地接待同学边走边聊，顺便互换了读书清单"
            ),
            (
              "You skip the tourist route and find a courtyard that local students know.",
              "避开了游客主路，逛到了本地学生才知道的小院。"
            ),
            null,
            {'social': 4, 'academic': 3, 'energy': 8},
            {"social": 55},
            null)
      ]),
  ApprovedCampusEvent(
      "acad:majorMixer",
      ("Cross-Major Roundtable", "跨专业沙龙"),
      (
        "Students from different majors fill the table. By the third course they discuss, they realize the problems they’re stuck on might fit together.",
        "圆桌坐了一圈不同专业的同学，聊到第三门课时大家才发现，各自卡壳的问题居然能拼到一块。"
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
              "记下两门下学期想选的跨界课，视野宽了不少。"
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
          "真有两个不同专业的同学举手加入，当场建了文档。"
        ), (
          "The idea is a little too big, so everyone agrees to read up on it first.",
          "想法有点太大，大家聊完决定先各自回去查文献。"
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
              "对面直呼救命，顺手给你介绍了他们系的导师。"
            ),
            null,
            {'tech': 3, 'social': 4, 'crossMajorCourseCount': 1, 'energy': -14},
            {"tech": 60},
            null)
      ]),
  ApprovedCampusEvent(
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
              "把平时散落的新闻和实地观察串成了一条线。"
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
          "老师点头说这个切入点很扎实，建议写成课程论文。"
        ), (
          "You get a definition in the data wrong, and a classmate gently corrects you.",
          "数据口径没记准，被旁边同学温和纠正了一下。"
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
              "聊着聊着顺手敲定了下个月的实地调研小队。"
            ),
            null,
            {'social': 4, 'academic': 3, 'energy': -14},
            {"social": 55},
            null)
      ]),
  ApprovedCampusEvent(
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
              "回去整理完笔记，很多模糊的概念一下通透了。"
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
          "嘉宾笑着说“问到点子上了”，散场还留了邮箱给你。"
        ), (
          "The microphone squeals and nerves make your question more roundabout than planned.",
          "话筒有点啸叫，紧张之下问得比心里想的绕了点。"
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
              "对方直接夸你功课做得细，欢迎以后投实习简历。"
            ),
            null,
            {'tech': 3, 'social': 4, 'energy': -14},
            {"academic": 65},
            null)
      ]),
  ApprovedCampusEvent(
      "acad:algoRelay",
      ("Algorithm Contest", "算法竞赛"),
      (
        "The last test case is red again. With twenty-five minutes left, your teammate rubs their forehead and pushes the keyboard over: “Can you check the boundary conditions?”",
        "最后一组样例又报红了，倒计时只剩二十五分钟，队友揉着眉心把键盘推过来：“换你来看一眼边界条件？”"
      ),
      ("Contest teammate", "竞赛队友"),
      "algoRelay",
      [
        ApprovedCampusChoice(
            (
              "Protect the problems you’ve passed and tidy the comments and submissions",
              "先保住已通过的题，把注释和提交整理好"
            ),
            (
              "You hold your ranking instead of breaking earlier answers while chasing the last one.",
              "稳稳保住排名，没因为贪最后一道把前面弄乱。"
            ),
            null,
            {'tech': 3, 'energy': -12},
            {},
            null),
        ApprovedCampusChoice((
          "Rewrite the transition logic and chase an Accepted verdict in the last twenty-five minutes",
          "盯紧最后二十五分钟重写状态转移死磕 AC"
        ), (
          "With three minutes left, Accepted lights up in green and the team pounds the table cheering.",
          "倒计时三分钟跳出绿色的 Accepted，全队直接拍桌欢呼。"
        ), (
          "One extreme case still times out. You’re disappointed, but the approach finally makes sense.",
          "还差一个极端用例超时，遗憾收场但思路彻底通了。"
        ), {
          'tech': 5,
          'energy': -18
        }, {}, "tech"),
        ApprovedCampusChoice(
            (
              "Spot the array that wasn’t cleared and fix it in five minutes",
              "一眼定位到数组初始化漏清零，五分钟直接秒杀"
            ),
            (
              "You finish twenty minutes early, and a teammate buys you a drink on the spot.",
              "提前二十分钟完赛，队友当场请你喝饮料。"
            ),
            null,
            {'tech': 5, 'social': 3, 'energy': -14},
            {"tech": 70},
            null)
      ]),
  ApprovedCampusEvent(
      "acad:mathModel",
      ("Mathematical Modeling Contest Sprint", "数模竞赛冲刺"),
      (
        "It’s one in the morning. Modeling, code and the paper cover the whiteboard. A yawning teammate asks whether to finish sensitivity analysis or protect the paper layout first.",
        "凌晨一点，建模、代码和论文三摊活堆在白板上，队友打着哈欠问：“今晚先把灵敏度分析跑完，还是先保论文排版？”"
      ),
      ("Modeling teammate", "数模队友"),
      "mathModel",
      [
        ApprovedCampusChoice(
            (
              "Align figure numbers and formatting so the submission is safe",
              "先对齐图表编号和排版，确保交稿不翻车"
            ),
            (
              "The layout looks clean and won’t cost you points on formatting.",
              "版面干净利落，至少不会因为格式丢冤枉分。"
            ),
            null,
            {'academic': 3, 'tech': 3, 'energy': -12},
            {},
            null),
        ApprovedCampusChoice((
          "Stay up to run an extra sensitivity comparison and strengthen the conclusion",
          "通宵补跑一组灵敏度对照，把结论拉满"
        ), (
          "The new chart makes the paper considerably more convincing.",
          "图表一放上去，整篇论文说服力直接升了一档。"
        ), (
          "The parameters diverge halfway through. At three in the morning, you go back to the safer plan.",
          "跑了一半参数发散，凌晨三点赶紧改回稳妥方案。"
        ), {
          'academic': 5,
          'tech': 3,
          'energy': -18
        }, {}, "academic"),
        ApprovedCampusChoice(
            (
              "Divide the work and use a template to lock down graphics and equations in half an hour",
              "分工并行，用模板半小时把图文和公式全锁死"
            ),
            (
              "You finish two hours early and the whole team actually gets a full night’s sleep.",
              "比原计划早两小时收工，全队居然还能睡个整觉。"
            ),
            null,
            {'academic': 4, 'tech': 4, 'energy': -14},
            {"academic": 65},
            null)
      ]),
  ApprovedCampusEvent(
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
              "先切到录好的演示视频稳稳讲解原理"
            ),
            (
              "The audience follows along and nobody notices the hiccup.",
              "观众听得明白，没人察觉刚才的小插曲。"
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
          "真机丝滑跑起来那一刻，围观的同学直接鼓起掌。"
        ), (
          "The restart takes half a minute too long and the moment gets a little awkward.",
          "重启慢了半分钟，气氛稍微有点尴尬。"
        ), {
          'tech': 5,
          'social': 3,
          'energy': -18
        }, {}, "tech"),
        ApprovedCampusChoice(
            (
              "Let visitors try the prototype and collect feedback",
              "邀请围观同学亲手上手试玩，顺手收集改进反馈"
            ),
            (
              "You fill a page with useful ideas and recruit two new members.",
              "一下记了满满一页真实体验建议，还拉到了两个新成员。"
            ),
            null,
            {'tech': 3, 'social': 4, 'energy': -14},
            {"social": 60},
            null)
      ]),
  ApprovedCampusEvent(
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
            ("You have a structure to build on next week.", "骨架搭起来了，下周扩写心里有底。"),
            null,
            {'academic': 3, 'tech': 3, 'energy': -12},
            {},
            null),
        ApprovedCampusChoice((
          "Write first drafts of the introduction and methods in one sitting",
          "一口气把引言和方法两节初稿写完"
        ), (
          "The argument holds together, and your advisor replies, “Much faster than expected.”",
          "逻辑一口气贯通，导师看完回复“比预期快得多”。"
        ), (
          "You run out of energy near the end, and the second half repeats itself and needs serious revision.",
          "写到后面精力见底，后半段有些重复需要大改。"
        ), {
          'academic': 4,
          'tech': 4,
          'energy': -18
        }, {}, "academic"),
        ApprovedCampusChoice(
            ("Align the key citations as you write", "边写边把核心引用一次性对齐"),
            (
              "The first draft is ready for someone to review, saving a great deal of rework.",
              "初稿直接达到可投读的标准，省下大量返工时间。"
            ),
            null,
            {'academic': 4, 'tech': 4, 'energy': -14},
            {"academic": 65},
            null)
      ]),
  ApprovedCampusEvent(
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
              "赶在截止前四十分钟拿到投稿编号，长出一口气。"
            ),
            null,
            {'academic': 3, 'tech': 3, 'energy': -12},
            {},
            null),
        ApprovedCampusChoice((
          "Redraw the last blurry figure as a sharp vector graphic",
          "顺手把最后一张模糊的图重绘成高清矢量图"
        ), (
          "The paper looks much better, and you submit with twenty minutes to spare.",
          "整篇论文质感立马上去了，卡点前二十分钟顺利提交。"
        ), (
          "An export error takes half an hour to fix. You send it right on the deadline, heart racing.",
          "导图报错折腾了半小时，心跳加速压线才交上。"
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
              "零格式瑕疵提前一小时提交，搭档直呼稳健。"
            ),
            null,
            {'academic': 4, 'tech': 4, 'energy': -14},
            {"tech": 70},
            null)
      ]),
  ApprovedCampusEvent(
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
              "回复信写得克制有理，导师确认后第一时间发了回去。"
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
          "新数据稳稳压过对方提到的基线，底气十足。"
        ), (
          "The results only tie, so you make the analysis more careful and detailed.",
          "数据只持平没拉开差距，只好把分析写得更细致些。"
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
              "条理清清楚楚，导师看完说“这轮稳了”。"
            ),
            null,
            {'academic': 4, 'tech': 5, 'energy': -14},
            {"academic": 70},
            null)
      ]),
  ApprovedCampusEvent(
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
              "录用了！你把截屏发进项目群，群里瞬间刷屏。"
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
          "大家聊着聊着顺手定下了下一篇的合作方向。"
        ), (
          "Everyone has class. You move the celebration to the weekend, still thrilled.",
          "大家刚好都有课，改成周末再聚，但心情依然飞起。"
        ), {
          'social': 5,
          'energy': -18,
          'money': -30
        }, {}, "social"),
        ApprovedCampusChoice(
            (
              "Organize the open-source repository and prepare for the conference talk",
              "顺手整理开源代码仓库，准备后续会议报告"
            ),
            (
              "Within two days of putting it on your site, a student elsewhere emails you about reproducing the work.",
              "放上主页没两天就收到外校同学发邮件讨论复现。"
            ),
            null,
            {'academic': 4, 'tech': 6, 'social': 3, 'energy': -14},
            {"tech": 75},
            null)
      ]),
  ApprovedCampusEvent(
      "acad:profCoffee",
      ("Coffee with Your Professor", "和教授喝咖啡"),
      (
        "Between classes you find yourself behind your professor in the coffee line. They smile: “How’s this week’s assignment going? Have five minutes to sit?”",
        "课间在咖啡台刚好排在任课教授后面，老师端着杯子笑问：“这周作业还顺手吗？有空坐五分钟聊聊？”"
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
              "老师三句话点透了本质，比自己啃两小时书管用。"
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
          "老师很感兴趣，主动问你下学期愿不愿意进组看看。"
        ), (
          "You rush through it, and they smile and remind you to review the basic definitions first.",
          "说得有点急，老师笑着提醒你先把基础定义再看一遍。"
        ), {
          'academic': 4,
          'social': 4,
          'energy': -18
        }, {}, "academic"),
        ApprovedCampusChoice(
            ("Ask about future courses and further study", "顺便请教后续选课与深造规划"),
            (
              "Your professor gives you concrete advice and says to ask anytime you need a reference.",
              "老师给了一串非常具体的建议，还说需要推荐信随时找他。"
            ),
            null,
            {'academic': 3, 'tech': 3, 'social': 4, 'energy': -14},
            {"academic": 65},
            null)
      ]),
  ApprovedCampusEvent(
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
              "免费吃了顿午饭，还听到了不少选课避坑经验。"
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
          "大家一下聊开了，散场时好两位学长主动加了你微信。"
        ), (
          "Nerves make you talk too fast, but the professor kindly helps you get back on track.",
          "紧张之下语速太快，好在老师温和地帮你圆了场。"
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
              "老师记下了你的名字，让你下周把简历发到邮箱。"
            ),
            null,
            {'tech': 4, 'social': 4, 'energy': 6},
            {"tech": 65},
            null)
      ]),
  ApprovedCampusEvent(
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
              '刚出炉的饼边焦香酥脆，吃完整个人都踏实了。'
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
          '越聊越起劲，一盘披萨分完还顺手约了下次去处。'
        ), (
          'You talk so long the last slice goes cold, but everyone still has a good time.',
          '聊太嗨最后一块凉掉了，不过大家依然吃得很开心。'
        ), {
          'money': -28,
          'social': 5,
          'energy': 9
        }, {}, 'social'),
        ApprovedCampusChoice(
            ('Order a snack platter for the table', '顺手多加一份小食拼盘请大家分着吃'),
            (
              'Everyone perks up. Your friend insists on paying next time.',
              '全桌气氛直接拉满，饭搭子直说下回换他买单。'
            ),
            null,
            {'money': -40, 'social': 5, 'energy': 10},
            {'social': 55},
            null),
      ]),
  ApprovedCampusEvent(
      'outing:goobneChicken',
      ('Roast Chicken After the Midterm', '烤鸡约饭'),
      (
        'Right after a tough midterm, you all head to a roast chicken place. Honey-glazed chicken and iced drinks are already on the table.',
        '期中刚考完一门硬课，几个人一拍即合杀到烤鸡店，桌上一盘蜂蜜烤鸡配冰饮刚摆齐。'
      ),
      ('Meal buddy', '饭搭子'),
      'goobneChicken',
      [
        ApprovedCampusChoice(
            ('Put on the disposable gloves and dig in', '戴上一次性手套专心干饭回血'),
            (
              'That first bite of hot roast chicken after an exam does more for you than any supplement.',
              '考完试的第一口热烤鸡，比啥补品都管用。'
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
          '听完大家的思路，顺手把一个易错点彻底搞明白了。'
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
              '吹着晚风溜达回宿舍，这周的压力清零了一半。'
            ),
            null,
            {'money': -28, 'energy': 11, 'social': 4},
            {'energy': 60},
            null),
      ]),
  ApprovedCampusEvent(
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
              '水里游完二十分钟，僵硬的肩颈一下松快了。'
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
          '游完神清气爽，晚上写东西专注度高了一截。'
        ), (
          'Your arms ache for the last two hundred meters. You climb out and sit for ten minutes before showering.',
          '最后两百米胳膊发酸，爬上岸歇了十分钟才去冲澡。'
        ), {
          'energy': 11,
          'academic': 3
        }, {}, 'energy'),
        ApprovedCampusChoice(
            (
              'Team up with the swimmer in the next lane for a relay set',
              '顺手和隔壁泳道的同学约着游了组接力'
            ),
            (
              'You pace each other and swim faster than usual, then head back to the dorm together.',
              '互相带着配速游得比平时快不少，游完顺路一起回了宿舍。'
            ),
            null,
            {'energy': 12, 'social': 4},
            {'energy': 65},
            null),
      ]),
  ApprovedCampusEvent(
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
              '弹完十分钟，脑子里乱糟糟的杂念一下静了下来。'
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
          '连错三遍的小节居然一次过了，心里暗爽。'
        ), (
          'You still miss two notes, so you laugh, close the lid and call it a break.',
          '还是弹错两个音，索性合上琴盖笑着歇了。'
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
              '配合居然意外默契，约好下次社团演出一起上台。'
            ),
            null,
            {'energy': 11, 'social': 5},
            {'social': 55},
            null),
      ]),
  ApprovedCampusEvent(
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
              '油门踩到底漂移两圈，积攒一周的郁闷全甩没了。'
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
          '手感爆棚一路稳稳打完，旁边围观的路人都在鼓掌。'
        ), (
          'You slip in the last ten seconds and break the combo. You and your roommate laugh in frustration.',
          '最后十秒手一滑断了连击，和室友一起扼腕大笑。'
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
              '互相掩护一路推到关底，拿了张高分榜单合影。'
            ),
            null,
            {'money': -20, 'energy': 11, 'social': 5},
            {'social': 55},
            null),
      ]),
  ApprovedCampusEvent(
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
              '虽然被拐角道具吓了一跳，但出来后大家笑成一团。'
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
          '全程稳如老狗，朋友直夸你胆子真大。'
        ), (
          'A student behind the curtain nails the jump scare. You leap half a foot off the ground.',
          '被躲在帘后的同学精准跳脸，吓得原地蹦起半尺高。'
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
              '藏在角落成功吓到两个朋友，成了这周最好笑的梗。'
            ),
            null,
            {'social': 5, 'energy': 9},
            {'social': 60},
            null),
      ]),
  ..._photoAcademicEvents,
  _baySpringFireworks,
];
