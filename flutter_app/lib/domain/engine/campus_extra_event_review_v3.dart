part of 'campus_extra_events.dart';

// Final review v3: retain the Markdown source wording, with only markup removed.
const _finalReviewV3 = <String, _ReviewedEvent>{
  "ev_midnight_dm": _ReviewedEvent(
    ("Late-Night DM", "半夜私信"),
    (
      "Your big course project just scored well when a classmate messages late at night. They loved your prototype and want to help polish version two. Meanwhile, a TA has just sent detailed comments on an assignment for another class.",
      "课程大项目刚拿到高分，深夜手机突然弹出隔壁同学的私信，说试跑了你的原型觉得很惊艳，想拉你一起打磨第二版；同一时间，助教也刚批完你另一门课的作业，留了一串细碎的修改建议。"
    ),
    CampusEventPool.opportunity,
    [
      _ReviewedChoice(
        ("Stay up and work through every TA comment", "干脆不睡了，照着助教批注死磕到满分"),
        {"academic": 3, "energy": -2},
      ),
      _ReviewedChoice(
        (
          "Fix the prototype bug tonight and agree to collaborate on version two",
          "连夜修完原型 bug，认真回复对方约第二版"
        ),
        {"tech": 2, "social": 2, "energy": -2},
      ),
      _ReviewedChoice(
        (
          "Reply “I’ll take a look tomorrow,” shut the laptop, and sleep",
          "回一句“明早细看”，合上电脑先睡"
        ),
        {"energy": 6},
      ),
      _ReviewedChoice(
        (
          "Clear the comments and fix the prototype in half an hour",
          "半小时高效清完批注顺手修掉原型 bug，两边一起稳稳拿下"
        ),
        {"academic": 3, "tech": 3, "social": 2},
      ),
    ],
  ),
  "ev_dayuwan_new_spot": _ReviewedEvent(
    ("A New Spot in Dayu Bay", "大渔湾上新"),
    (
      "Your friends book a big table at a new Dayu Bay restaurant and agree to split dinner. The mains have just arrived when someone suggests trying the new dessert shop by the lake. Back in your dorm, tonight’s assignment is still open on your laptop.",
      "周末大家在大渔湾新开的餐厅订了大桌，出发前群里说好晚饭 AA。主菜刚上齐，气氛正热，有人提议吃完去湖边新开的糖水铺再坐会儿；可你宿舍电脑上还开着今晚要收尾的作业。"
    ),
    CampusEventPool.opportunity,
    [
      _ReviewedChoice(
        (
          "Go for dessert after dinner while everyone’s together",
          "难得聚齐，吃完晚饭顺路去湖边糖水铺再坐会儿"
        ),
        {"social": 4, "energy": -3, "money": -120},
      ),
      _ReviewedChoice(
        (
          "Split dinner and take a brief walk by the lake before heading back",
          "正常 AA 吃好晚饭，饭后沿湖散步聊会儿就回"
        ),
        {"social": 2, "energy": 4, "money": -85},
      ),
      _ReviewedChoice(
        (
          "Say goodbye after the main course and finish the assignment on campus",
          "吃完主菜先打个招呼撤退，回校把作业收个尾"
        ),
        {"academic": 2, "social": 1, "energy": -2, "money": -75},
      ),
    ],
  ),
  "ev_silent_group_chat": _ReviewedEvent(
    ("Why Is the Club Chat So Quiet?", "社团群怎么没人回消息"),
    (
      "The event’s wrapping up. The student in charge asks the club chat for thirty minutes of help moving equipment at seven. Nearly twenty minutes go by without a reply.",
      "活动快结束了，负责撤场的同学在社团群里问了一句：“今晚七点有空来搭把手搬器材的吗？半小时就好。”等了快二十分钟，群里一直静悄悄的，谁也没回。"
    ),
    CampusEventPool.opportunity,
    [
      _ReviewedChoice(
        (
          "Message someone you know and help take down the event together",
          "私信拉上朋友一块去搭把手，顺便收完摊唠会儿嗑"
        ),
        {"social": 3, "energy": -2},
      ),
      _ReviewedChoice(
        (
          "Sigh, reply “I’ll do it,” and take care of it yourself",
          "叹口气直接回“我来”，自己一个人把收尾全揽了"
        ),
        {"tech": 1, "energy": -3},
      ),
      _ReviewedChoice(
        ("Mute the group and focus on your own work", "默默把群折叠掉，先专心忙自己的事"),
        {"energy": 4},
      ),
    ],
  ),
  "showcase_topic_clash": _ReviewedEvent(
    ("Same Presentation Topic?", "Pre 怎么撞题材了"),
    (
      "Your team is preparing a midterm presentation. The professor posts the topic list, and another group has almost the same dataset and angle. They’re presenting first, too.",
      "你和组员正在准备期中阶段展示。翻开教授刚发到群里的选题汇总表，突然发现隔壁组选了几乎一模一样的数据集，连切入角度都撞了一大半，而且汇报顺序还排在你们前面。"
    ),
    CampusEventPool.opportunity,
    [
      _ReviewedChoice(
        (
          "Keep the dataset but narrow the analysis to more specific comparison groups",
          "保留主数据，连夜把分析视角往更细的对照组收窄，错开正面对比"
        ),
        {"academic": 2, "tech": 2, "energy": -2},
      ),
      _ReviewedChoice(
        (
          "Propose a two-part presentation with cross-references",
          "课后直接找对方聊，提议两份展示互相引用、拼成上下半场"
        ),
        {"academic": 3, "tech": 4, "social": 4},
        risk: "tech",
      ),
      _ReviewedChoice(
        (
          "Go to office hours and ask to switch to a smaller topic",
          "趁还来得及，约教授 Office Hour 快速换个轻巧的新选题"
        ),
        {"academic": 1, "energy": 4},
      ),
    ],
  ),
  "esports_scrim_invite": _ReviewedEvent(
    ("A Trial Match with Your Roommate", "室友拉你打试训"),
    (
      "Your roommate’s ranked team is short a starter, and this weekend’s online cup is a chance to try out. The captain says three rounds pay an appearance fee, with a shot at the semi-pro practice group. You have a core class early the next day.",
      "室友常一起排位的车队临时缺一名主力，周末线上杯赛正好拿来试训。队长发来语音说打满三轮有出场费，发挥好还能拉你进半职业训练群；可你第二天一早还有门不能翘的核心课。"
    ),
    CampusEventPool.opportunity,
    [
      _ReviewedChoice(
        (
          "Play one round for fun and keep your morning free",
          "只客串打一把纯当娱乐，不耽误明早起"
        ),
        {"social": 2, "energy": 6},
      ),
      _ReviewedChoice(
        (
          "Ask for time off and play all three rounds of the trial",
          "咬牙请假去打完整三轮线上杯赛试训"
        ),
        {"tech": 2, "money": 180},
        risk: "tech",
      ),
      _ReviewedChoice(
        (
          "Thank your roommate and finish your work tonight",
          "谢过室友好意，今晚先把作业清干净"
        ),
        {"academic": 2, "energy": 4},
      ),
    ],
  ),
  "dayuwan_sunset_bike": _ReviewedEvent(
    ("A Ride to Dayu Bay", "大渔湾骑行"),
    (
      "The sky clears after class and the west turns orange. You rent bikes and head to Dayu Bay on a whim. Halfway down the boardwalk, the battery indicator starts flashing with just two bars left.",
      "下午下课天色突然放晴，西边烧起一大片好看的晚霞，你们临时兴起扫车去大渔湾兜风。刚骑到木栈道一半，车把上的电量灯突然开始一闪一闪，只剩最后两格。"
    ),
    CampusEventPool.opportunity,
    [
      _ReviewedChoice(
        (
          "Stop by the bridge steps and watch the last ten minutes of sunset",
          "就近停在桥头石阶，安安静静看完最后十分钟晚霞"
        ),
        {"social": 2, "energy": 6},
      ),
      _ReviewedChoice(
        (
          "Race north for a panorama and count on the tailwind to get you back",
          "干脆冲去最北头拍全景，赌顺风能一路滑回校门"
        ),
        {"social": 4, "energy": 4},
        risk: "energy",
      ),
      _ReviewedChoice(
        (
          "Turn around for two hot drinks and stroll back",
          "稳妥掉头去便利店买两瓶热饮，慢慢散步走回去"
        ),
        {"social": 1, "energy": 7, "money": -18},
      ),
    ],
  ),
  "gym_badminton_deuce": _ReviewedEvent(
    ("Badminton Match Point", "羽毛球赛点"),
    (
      "There are five minutes left on the Sports Complex indoor court you fought to book. Two experienced opponents have tied it at 20. Your racket grips are slick with sweat, and even the next court stops to watch.",
      "体育馆好不容易抢到的室内羽毛球场还剩最后五分钟，对面两个老手硬把比分咬成 20 平。球拍拍柄都汗湿了，连隔壁场的同学都停下来围观这颗赛点球。"
    ),
    CampusEventPool.opportunity,
    [
      _ReviewedChoice(
        (
          "Stay patient and hit high clears until they make a mistake",
          "稳住心态拉高远球磨耐心，等对面先失误"
        ),
        {"social": 2, "energy": -2},
      ),
      _ReviewedChoice(
        (
          "Pounce on a high serve at the net and go for a winner",
          "抓对面发球偏高的瞬间，网前扑杀赌一拍定胜负"
        ),
        {"social": 5, "energy": -2},
        risk: "energy",
      ),
      _ReviewedChoice(
        ("Call it on time and stretch with everyone", "到点痛快收拍，跟大伙一块认真拉伸十分钟"),
        {"social": 1, "energy": 6},
      ),
    ],
  ),
  "campus_livehouse_encore": _ReviewedEvent(
    ("Soundcheck Trouble", "试音突发状况"),
    (
      "Twenty minutes before the campus band and comedy night, the lead singer’s mic stand slips and the mic drops. At the sound desk, Xiao Wang spots you in the front row and waves you over.",
      "校园乐队和脱口秀拼盘夜开场前二十分钟，主唱麦架螺丝突然滑丝，话筒直往下掉。后台手忙脚乱，控台的小王一眼看见前排的你，赶紧招手让你搭把手。"
    ),
    CampusEventPool.opportunity,
    [
      _ReviewedChoice(
        ("Get a spare stand and tape down the cables", "飞奔去器材室搬备用麦架，顺手帮忙把地胶贴牢"),
        {"social": 3, "energy": -2},
      ),
      _ReviewedChoice(
        (
          "Take a handheld mic and do three minutes of warm-up comedy",
          "趁换线空档接过手麦上台串三分钟暖场段子救场"
        ),
        {"social": 6, "energy": -2},
        risk: "social",
      ),
      _ReviewedChoice(
        (
          "Get the student worker on duty, then go back to your seat",
          "帮忙喊来值班的 Student Worker，自己退回座位安心听歌"
        ),
        {"energy": 6},
      ),
    ],
  ),
  "senior_group_meeting_invite": _ReviewedEvent(
    ("Sitting In on a Lab Meeting", "旁听隔壁组会"),
    (
      "An upperclassman you’ve worked with messages that the group next door is doing related work. They’re meeting this afternoon, and their advisor is easy to talk to. Want to sit in?",
      "之前合作过的一位学长下午发来消息：“我看你最近做的方向跟隔壁组挺近的，今天下午他们开组会，导师人也挺随和，要不要一起去旁听看看？”"
    ),
    CampusEventPool.opportunity,
    [
      _ReviewedChoice(
        (
          "Bring a notebook, listen from the back, and ask for an introduction afterward",
          "带好笔记本坐后排安静听，散会请学长顺手引荐一下"
        ),
        {"academic": 2, "tech": 2, "social": 2},
      ),
      _ReviewedChoice(
        (
          "Work up the nerve to ask about the strange curve in the talk",
          "问答环节鼓起勇气举手，针对报告里的异常曲线提个问题"
        ),
        {"academic": 3, "tech": 5, "social": 4},
        risk: "tech",
      ),
      _ReviewedChoice(
        (
          "Thank them and ask for the annotated paper to read on your own",
          "谢过好意，先要来带批注的参考文献 PDF 自己慢慢看"
        ),
        {"academic": 1, "energy": 5},
      ),
    ],
  ),
  "kunshan_parent_tutoring": _ReviewedEvent(
    ("A Tutoring Tryout", "家教试讲"),
    (
      "An older student recommends you to the parent of a local high schooler. They offer a good hourly rate for a two-hour weekend trial, but want you to explain a tough contest problem on the spot.",
      "认识的学姐把你推荐给了一位昆山本地的高中家长。对方很快私聊过来，想约周末两小时一对一试讲，时薪开得不低，但要求现场拆解一道竞赛压轴题。"
    ),
    CampusEventPool.opportunity,
    [
      _ReviewedChoice(
        (
          "Quote a lower, standard rate for a lesson you know you can deliver",
          "实话实说按常规提分方案接单，报价略低但稳稳拿捏"
        ),
        {"academic": 1, "energy": -2, "money": 180},
      ),
      _ReviewedChoice(
        (
          "Spend the evening cracking the hardest problem and quote your advanced rate",
          "花一晚啃透压轴题备好讲义，按高阶报价冲这一单"
        ),
        {"academic": 2, "social": 3, "money": 340},
        risk: "academic",
      ),
      _ReviewedChoice(
        (
          "Pass the job to another student who needs the money more",
          "把单子转推给身边更缺钱的同学，顺手攒个人情"
        ),
        {"social": 3, "energy": 5},
      ),
    ],
  ),
  "offcampus_shoot_referral": _ReviewedEvent(
    ("A Rush Photo Job", "商拍急单"),
    (
      "Your campus event photos have earned you a good reputation. An independent café by Dayu Bay opens Saturday, and its photographer has a fever. The café will pay well for edited photos within 48 hours.",
      "你在校内拍活动攒了不错的口碑，朋友突然推来一单商拍急单：大渔湾边新开的独立咖啡馆周六开业，原定摄影师临时发烧，愿出不错的商拍费，要求 48 小时内交精修。"
    ),
    CampusEventPool.opportunity,
    [
      _ReviewedChoice(
        (
          "Take the basic opening package and deliver 25 cleanly edited photos",
          "接基础开业纪实包，按时交出 25 张干净调色成片"
        ),
        {"tech": 2, "energy": -3, "money": 240},
      ),
      _ReviewedChoice(
        (
          "Pitch an opening-day short video and go for the full budget",
          "顺势提案加拍一组开业短视频，直接冲全套预算"
        ),
        {"tech": 4, "social": 3, "money": 420},
        risk: "tech",
      ),
      _ReviewedChoice(
        (
          "Pass the job to someone else on Xiao Chen’s team",
          "周末作业太紧，把机会转给小陈团队里另一位搭档"
        ),
        {"social": 1, "energy": 6},
      ),
    ],
  ),
  "shanghai_weekend_last_train": _ReviewedEvent(
    ("The Last Train", "末班高铁"),
    (
      "A Saturday exhibition trip to Shanghai runs into the evening. The last high-speed train to Kunshan South leaves in 24 minutes. At the metro exit, the toast shop you’ve been eyeing all afternoon pulls its last tray out of the oven.",
      "周六临时去上海看展，逛到天黑才惊觉回昆山南的末班高铁只剩二十四分钟发车。刚冲出地铁口，排了一下午的网红吐司店刚好端出最后一盘热吐司。"
    ),
    CampusEventPool.opportunity,
    [
      _ReviewedChoice(
        (
          "Skip the toast, run into the station, and buy hot milk tea on the platform",
          "忍痛路过直接奔进站口，在站台买瓶热奶茶安慰自己"
        ),
        {"social": 2, "energy": 6, "money": -35},
      ),
      _ReviewedChoice(
        (
          "Buy the toast in a snap and run for the ticket gate",
          "冲过去秒付拎走热吐司，一路小跑赶检票口"
        ),
        {"social": 4, "energy": 5, "money": -48},
        risk: "energy",
      ),
      _ReviewedChoice(
        (
          "Switch to a slower train, enjoy the toast, and head back afterward",
          "干脆改签下一班慢车，慢悠悠吃完热吐司再回校"
        ),
        {"energy": 8, "money": -45},
      ),
    ],
  ),
  "crisis_rainy_door": _ReviewedEvent(
    ("The Door Slams", "摔门而去"),
    (
      "After several late nights, you and your partner finally blow up over the main idea on the eve of the presentation. Eyes red, they shut the laptop, say “Fine, do it all your way,” and slam the Library discussion room door. You present first thing tomorrow.",
      "连着熬了几个晚上，展示前夜你和搭档因为核心思路彻底吵翻。对方红着眼合上电脑，丢下一句“行，那就全按你的来”，起身摔门离开了 Library 讨论室，而明天一早就要在 AB 上台。"
    ),
    CampusEventPool.pressure,
    [
      _ReviewedChoice(
        (
          "Run after them and talk through the sticking point together",
          "赶紧追出去叫住对方，把卡死的方案当场拆开好好重谈"
        ),
        {"social": 3, "energy": -3},
        risk: "social",
      ),
      _ReviewedChoice(
        (
          "Stay and finish your part, then talk in the morning",
          "留在原地先把自己的部分改完，双方冷静一晚明早再说"
        ),
        {"academic": 1, "social": -3},
      ),
    ],
  ),
  "crisis_midnight_call": _ReviewedEvent(
    ("A Call at Midnight", "半夜来电"),
    (
      "It’s midnight, twenty minutes until an assignment is due, and the last test still fails. Your companion calls. Their voice trembles as they ask whether now is a good time to talk.",
      "深夜十二点，你正卡在作业死线前最后二十分钟，代码还差最后一组测试没跑通。手机突然响起语音来电，同伴声音发颤带着哭腔，小声问你现在方不方便说会儿话。"
    ),
    CampusEventPool.pressure,
    [
      _ReviewedChoice(
        (
          "Take the call and sit with them through the next half hour",
          "先接电话，安静陪着对方把最难熬的半小时撑过去"
        ),
        {"academic": -2, "social": 4, "energy": -2},
        risk: "energy",
      ),
      _ReviewedChoice(
        (
          "Decline the call and text that you’ll call back after the deadline",
          "咬牙按掉电话，飞快回一句“我赶完死线马上打给你”"
        ),
        {"academic": 2, "social": -3},
      ),
    ],
  ),
  "ev_outlier": _ReviewedEvent(
    ("Outliers", "离群值"),
    (
      "Late at night, the main curve finally comes out right, except for several glaring outliers at its far end. You’re supposed to present these results at tomorrow morning’s lab meeting.",
      "深夜实验主曲线好不容易跑顺了，结果图最右边却扎眼地冒出几个怎么也解释不通的离群值，而明早组会就要汇报这组结果。"
    ),
    CampusEventPool.pressure,
    [
      _ReviewedChoice(
        (
          "Mark the outliers in red and bring them up honestly at the meeting",
          "干脆红框标出来，明天组会照实跟大家讨论"
        ),
        {"academic": 2, "tech": 1},
      ),
      _ReviewedChoice(
        (
          "Make another coffee and trace the outliers to their source",
          "再泡杯咖啡顺着离群值查清根因"
        ),
        {"tech": 4, "energy": -2},
        risk: "tech",
      ),
      _ReviewedChoice(
        ("Give in and delete those points from the plot", "心一横顺手把这几个离群值从图里删掉"),
        {"academic": 2},
        risk: "academic",
      ),
      _ReviewedChoice(
        (
          "Use a diagnostic script to find the sampling bias and make it the main result",
          "写个诊断脚本定位采样偏差，反手把离群值做成组会最大亮点"
        ),
        {"academic": 2, "tech": 4},
      ),
    ],
  ),
  "ev_presentation_2am": _ReviewedEvent(
    ("Up Late Fixing the Presentation", "熬夜赶 Pre"),
    (
      "You present first thing tomorrow. Doing a final pass in your dorm at 2 a.m., you realize a teammate’s core slides have broken charts and missing logic—and they’ve already gone offline.",
      "明早第一节就要上台做小组 Pre，凌晨两点你在宿舍通读共享文档，才发现队友那几页图表全错位、逻辑也接不上，发微信过去人已经离线睡了。"
    ),
    CampusEventPool.pressure,
    [
      _ReviewedChoice(
        (
          "Leave detailed comments and meet half an hour early to fix the slides together",
          "在每页留好详细批注，明早课前拉人提前半小时一起改"
        ),
        {"academic": 1, "social": 1},
      ),
      _ReviewedChoice(
        (
          "Rewrite the slides overnight yourself and lock editing",
          "懒得等了，清干净自己通宵重写并顺手锁了编辑权限"
        ),
        {"academic": 3, "social": -2},
      ),
      _ReviewedChoice(
        (
          "Post screenshots of the task split and edit history in the class group",
          "气不过，直接把分工记录和修改历史截进课程大群"
        ),
        {"tech": 1, "social": -3},
      ),
      _ReviewedChoice(
        (
          "Restructure the talk in ten minutes and add speaker notes for the whole team",
          "十分钟重排逻辑骨架并补齐演讲提示，明早带全组稳稳拿捏"
        ),
        {"academic": 4, "social": 3},
      ),
    ],
  ),
  "ev_825_morning": _ReviewedEvent(
    ("Late for the 8 A.M.!", "早八要迟到了！"),
    (
      "You must have dismissed the alarm in your sleep. It’s 8:25, the quiz started five minutes ago, and there’s another assignment due this afternoon.",
      "闹钟不知道什么时候被手滑按掉了，猛地睁眼一看手机已经 8:25，早八小测已经开考五分钟，而且下午还有一份作业截止。"
    ),
    CampusEventPool.pressure,
    [
      _ReviewedChoice(
        (
          "Skip the quiz, work on the assignment, and ask a friend for the recording and notes",
          "果断弃考先抓起电脑赶下午作业，找搭子借录屏和笔记"
        ),
        {"academic": -1, "energy": -2},
      ),
      _ReviewedChoice(
        (
          "Email the instructor and say a sudden stomach bug kept you away",
          "硬着头皮给老师发邮件说突发肠胃炎请病假"
        ),
        {"academic": 1, "energy": 4},
        risk: "academic",
      ),
      _ReviewedChoice(
        (
          "Silence the phone, draw the bed curtain, and go back to sleep",
          "彻底摆烂，手机静音拉严床帘接着补觉"
        ),
        {"academic": -3, "energy": 8},
      ),
      _ReviewedChoice(
        (
          "Sprint to class and rely on what you know to handle both deadlines",
          "弹射起步冲刺进教室，凭平时底子当场稳切小测和下午作业"
        ),
        {"academic": 3},
      ),
    ],
  ),
  "ev_thursday_clash": _ReviewedEvent(
    ("Thursday’s Scheduling Clash", "周四的突发撞车"),
    (
      "On Monday you made Thursday dinner plans. On Thursday afternoon, a course group calls an impromptu meeting and pushes every fiddly wrap-up task onto tonight.",
      "早在周一就和同伴约好了周四晚上一起去吃顿好的，结果周四下午课程小组突然在群里喊着临时加会，还把最琐碎的收尾活全摊到了今晚。"
    ),
    CampusEventPool.pressure,
    [
      _ReviewedChoice(
        (
          "Take the meeting and the extra work, and put dinner off again",
          "加会和杂活全咬牙接下，把约好的晚饭一推再推"
        ),
        {"academic": 2, "energy": -3},
      ),
      _ReviewedChoice(
        (
          "Decline the extra work and run down to dinner, even twenty minutes late",
          "干脆推掉多余杂活，哪怕迟到二十分钟也冲下楼赴约"
        ),
        {"social": 3},
      ),
      _ReviewedChoice(
        (
          "Finish the meeting fast, apologize, and make plans to make it up over dinner",
          "先速战速决开完会，发消息跟对方认真道个歉，约好之后再补一顿"
        ),
        {"social": 3},
      ),
    ],
  ),
  "ev_canteen_gpa_anxiety": _ReviewedEvent(
    ("Are They Talking About GPA?", "好像有人在聊绩点啊..."),
    (
      "Over dinner at CCTW, people at the next table start comparing grading curves in their toughest classes, then move on to summer research emails and internships. One person has a second interview; others are still refreshing their inbox. You slow down mid-bite.",
      "在 CCTW 食堂吃晚饭吃到一半，邻桌几个人先聊起这学期几门硬课的给分曲线，聊着聊着又开始对各自的暑研套磁回信和实习进度。有人已经约上二面，有人还在刷邮箱，听得你手里的筷子都慢了下来。"
    ),
    CampusEventPool.pressure,
    [
      _ReviewedChoice(
        (
          "Head straight to the study room for another round of review",
          "听得心里发紧，吃完饭立刻回自习室多加一轮复习"
        ),
        {"academic": 2, "energy": -2},
      ),
      _ReviewedChoice(
        (
          "Put on headphones back at the dorm and zone out to a few light videos",
          "懒得跟着卷，回寝室戴上耳机刷会儿轻松视频彻底放空"
        ),
        {"energy": 6},
        stream: "listened",
      ),
      _ReviewedChoice(
        (
          "Cut in with a smile: “Let’s eat before it gets cold.”",
          "笑着冲同桌插一句“先干饭，菜都要凉了”"
        ),
        {"social": 2, "energy": 3},
      ),
    ],
  ),
  "anonymous_treehole": _ReviewedEvent(
    ("Wait, Someone Posted About Me?", "怎么我被挂了"),
    (
      "You’ve just sat down for lunch at the canteen when your phone buzzes. A friend forwards a Xiaohongshu post mocking the slide you stumbled over at last week’s club showcase—twenty comments and counting.",
      "中午刚端盘子在食堂坐下，手机连震几下。朋友转来一条小红书，有人拍了你上周社团展示卡壳的那半张 PPT 挂出来吐槽，底下已经盖了二十多层楼。"
    ),
    CampusEventPool.pressure,
    [
      _ReviewedChoice(
        (
          "Share the corrected material in the club chat and privately ask the poster to take it down",
          "不在评论区对线，私下把修正版资料发到社团群并联系发帖人删帖"
        ),
        {"academic": 1, "social": -1, "energy": -2},
      ),
      _ReviewedChoice(
        (
          "Make a joke at your own expense in the comments and link the full material",
          "直接去评论区大方自嘲玩梗化解尴尬，顺手贴出完整版资料"
        ),
        {"tech": 2, "social": 5},
        risk: "social",
      ),
      _ReviewedChoice(
        (
          "Thank your friend, scroll past, and vent over hot soup for ten minutes",
          "谢过朋友提醒后直接划走不内耗，端着热汤痛快吐槽十分钟"
        ),
        {"social": 1, "energy": 6},
      ),
    ],
  ),
  "two_crushes_table": _ReviewedEvent(
    ("An Honest Talk Over Dinner", "饭桌上的真心话"),
    (
      "Dinner was meant to be low-key. As the dishes arrive, your closest companion sets down their chopsticks and says, “You’ve been tense for weeks and keep turning down dinner. Did I do something wrong?” The table falls quiet.",
      "原本约好轻松吃顿晚饭，菜刚上齐没聊几句，你最熟的那位同伴突然放下筷子，很认真地问你：“感觉你这几周一直绷着，连平时约饭也总推掉，是不是我哪儿惹你不开心了？”饭桌一下子安静下来。"
    ),
    CampusEventPool.pressure,
    [
      _ReviewedChoice(
        (
          "Explain how much coursework has been weighing on you and reassure them",
          "实话实说最近课业压得喘不过气，认真安抚对方别多想"
        ),
        {"social": 3, "energy": -1},
      ),
      _ReviewedChoice(
        (
          "Tell them what you’ve been holding back and talk it all through",
          "顺势把这几周攒着的焦虑和心里话一次倒出来，两人彻底聊开"
        ),
        {"social": 5, "energy": 4},
        risk: "social",
      ),
      _ReviewedChoice(
        (
          "Laugh it off and say you’ve just been lazy",
          "笑着打哈哈说“想太多啦我就是犯懒”，把话题糊弄过去"
        ),
        {"social": -2, "energy": 2},
      ),
    ],
  ),
  "concert_ticket_scam": _ReviewedEvent(
    ("An Overpriced Resale Ticket", "溢价转票"),
    (
      "A stranger offers a front-row ticket for a concert you missed out on, at twice the original price. They want a transfer outside the ticket platform within five minutes. Their profile does look like a real fan’s.",
      "开票没抢到的心仪演唱会突然有人私信转前排票，价格直接翻倍，还催你五分钟内脱离平台直接转账。对方头像和主页看着确实挺像老粉的。"
    ),
    CampusEventPool.pressure,
    [
      _ReviewedChoice(
        (
          "Wait for returns on the official ticket platform",
          "稳住不冲动，老实回官方平台蹲退票回流"
        ),
        {"energy": 6},
      ),
      _ReviewedChoice(
        (
          "Take the chance and transfer the money for the front-row ticket",
          "太想看现场了，心一横先垫钱秒转二手前排"
        ),
        {"social": 5, "energy": 8, "money": -420},
        risk: "social",
      ),
      _ReviewedChoice(
        (
          "Save the money, get delivery, and watch the recording in your dorm",
          "省下这笔钱，周末窝在寝室点份外卖看高清录屏"
        ),
        {"energy": 8, "money": -25},
      ),
    ],
  ),
  "ai_bluff_report": _ReviewedEvent(
    ("What Goes in the Lab Report?", "实验报告到底怎么写？"),
    (
      "Three runs gave no statistically significant result. With forty minutes left, AI writes a very confident conclusion and adds three convincing citations you haven’t checked.",
      "实验报告的统计结果跑了三遍都不显著，离截止只剩四十分钟。AI 却替你洋洋洒洒写出一段斩钉截铁的结论，还附了三篇看着很像真的文献引用，你一篇都没来得及点开查。"
    ),
    CampusEventPool.pressure,
    [
      _ReviewedChoice(
        (
          "Report the null result honestly and include the real procedure",
          "老实写明未得出显著结论，把真实实验过程完整附上去"
        ),
        {"academic": 2, "tech": 1},
      ),
      _ReviewedChoice(
        (
          "Polish the draft and submit it without checking the references",
          "赌一把来不及查了，直接润色完交上去"
        ),
        {"academic": 4},
        risk: "tech",
        miss: {"academic": -3},
      ),
      _ReviewedChoice(
        (
          "Ask for a half-day extension and verify the citations and data yourself",
          "发邮件诚恳申请迟交半天，自己把引用和数据彻底重核"
        ),
        {"academic": 2, "energy": 4},
      ),
    ],
  ),
  "course_reg_freeze": _ReviewedEvent(
    ("The Spinning Enrollment Screen", "转圈圈的选课界面"),
    (
      "The countdown hits zero and you press confirm. Your browser starts spinning. Across the room your roommate yells “I got in!” but the core class you’ve watched all week has two seats left.",
      "抢课倒计时归零，你屏住呼吸按下确认键，浏览器标签页却开始无声转圈。对面室友已经欢呼“选课成功”，你盯了一周的心仪核心课只剩最后 2 个名额。"
    ),
    CampusEventPool.pressure,
    [
      _ReviewedChoice(
        (
          "Submit your backup schedule to secure the credits",
          "不赌运气了，立刻切到 Plan B 课表提交先保学分"
        ),
        {"academic": 2, "energy": -1},
      ),
      _ReviewedChoice(
        (
          "Keep the page open and try a phone hotspot for those last two seats",
          "死守当前页面不刷新，同时开手机热点双线硬刷最后 2 个名额"
        ),
        {"academic": 4, "energy": -2},
        risk: "academic",
      ),
      _ReviewedChoice(
        (
          "Join the waitlist and write the professor a polite enrollment request",
          "先排进候补名单，给教授写封有礼貌的加课申请邮件"
        ),
        {"academic": 1, "energy": 4},
      ),
    ],
  ),
  "sem_grid_drop": _ReviewedEvent(
    ("The Sample Mount Won’t Budge", "卡住的样品台"),
    (
      "With twenty-five minutes left on the electron microscope, the sample holder sticks. The next group is already on the bench outside with their sample cases.",
      "电镜室机时只剩最后二十五分钟，样品台夹具突然发涩拧不动，门外长椅上已经坐着抱样品盒等接班的下一组同学。"
    ),
    CampusEventPool.pressure,
    [
      _ReviewedChoice(
        (
          "Stop, take a photo for the record, and call the lab technician",
          "立刻停手拍照留底，马上联系实验室技术员处理"
        ),
        {"tech": 2, "energy": -1},
      ),
      _ReviewedChoice(
        (
          "Follow the manual to ease the pressure and get the last set of images before handover",
          "对照操作手册微调泄压，抢在换班前拍完最后一组关键图"
        ),
        {"academic": 2, "tech": 5, "energy": -2},
        risk: "tech",
      ),
      _ReviewedChoice(
        (
          "Give the next group five extra minutes and ask how they mount these samples",
          "提前五分钟让出机时，顺便请教下一组怎么固定这类样品"
        ),
        {"tech": 1, "social": 2, "energy": 4},
      ),
    ],
  ),
  "locker_wrong_meal_code": _ReviewedEvent(
    ("That’s Not My Takeout!", "外卖柜里的外卖不是我的！"),
    (
      "At seven there’s a line at the takeout lockers. Your pickup code opens a cubby, but back in your dorm you find extra-spicy malatang instead of tomato beef. Did the shop pack it wrong, or did somebody grab the wrong order?",
      "晚上七点外卖柜前排长队，你凭取餐尾号拉开格口拎回寝室。撕开封口贴瞬间愣住了，里面是一碗红油扑鼻的特辣冒菜，根本不是你点的番茄肥牛，也不知道是商家装错了还是被哪位同学拿串了。"
    ),
    CampusEventPool.pressure,
    [
      _ReviewedChoice(
        (
          "Post a photo in the campus delivery chat and see if someone swapped orders",
          "立刻拍照发去校园外卖群，问问有没有人拿错了自己的单"
        ),
        {"social": 2, "energy": -1},
      ),
      _ReviewedChoice(
        (
          "Report the mix-up to Meituan and try a few bites with cold milk",
          "先联系美团客服反馈错单申请理赔，顺便配着冰奶凑合吃两口"
        ),
        {"energy": 4, "money": 25},
        risk: "energy",
      ),
      _ReviewedChoice(
        (
          "Put the order back and get clear-broth noodles at the canteen",
          "把外卖放回格口，自己去食堂吃碗清汤面"
        ),
        {"energy": 5, "money": -15},
      ),
    ],
  ),
  "laundry_rain_tumble": _ReviewedEvent(
    ("The Shirt Won’t Dry in Time", "衬衫来不及烘干"),
    (
      "The storm has just passed and the dorm dryers are booked until midnight. Your nine o’clock presentation is tomorrow, and the only white shirt that fits is too damp to dry on the balcony.",
      "暴雨刚停，宿舍楼下烘干机全排满到了半夜。明早九点就要上台做正式展示，你唯一那件合身的白衬衫拎出来还潮乎乎的，挂在阳台压根干不透。"
    ),
    CampusEventPool.pressure,
    [
      _ReviewedChoice(
        (
          "Wait for a dryer and rehearse the presentation in line",
          "咬牙排队占上烘干机，趁等机子的功夫把展示稿背两遍"
        ),
        {"academic": 1, "tech": 1, "energy": -2, "money": -8},
      ),
      _ReviewedChoice(
        (
          "Borrow a strong hair dryer from your roommate and get to sleep sooner",
          "找室友借大功率吹风机土法急救，省下等位时间早点睡"
        ),
        {"social": 1, "energy": 5},
        risk: "energy",
      ),
      _ReviewedChoice(
        (
          "Wear a clean, plain sweatshirt and give the talk anyway",
          "算了不折腾了，换件干爽利落的纯色卫衣上台，照样稳稳讲完"
        ),
        {"energy": 6},
      ),
    ],
  ),
  "crisis_autumn_crossroad": _ReviewedEvent(
    ("One Thing After Another", "一波未平，一波又起"),
    (
      "The midterm project is in, but your three-person group chat has frozen over because of how the work was split. Both friends complain to you privately that the other didn’t pull their weight. Neither will speak in the group.",
      "期中大作业刚交完，原本关系很好的三人小群却因为对刚才的分工很不满意彻底僵住。你夹在两个好朋友中间，两边各自私聊吐槽对方偷懒，谁都不肯先在群里开口，气氛冷到了冰点。"
    ),
    CampusEventPool.turnaround,
    [
      _ReviewedChoice(
        (
          "Hear both of them out and get them together for a short, low-key chat",
          "不偏帮任何一边，分别听完两边委屈后约个轻松短局当面把话说开"
        ),
        {"social": 3, "energy": -2},
        risk: "social",
      ),
      _ReviewedChoice(
        (
          "Tell them to cool off and mute the group for now",
          "夹在中间实在心累，回一句“都先消消气”就把群暂时静音了"
        ),
        {"social": -2, "energy": 4},
      ),
    ],
  ),
  "canteen_microwave_rewind": _ReviewedEvent(
    ("The Canteen Microwave’s Chime", "食堂微波炉的“叮”"),
    (
      "At 10:30 p.m. the third-floor canteen is empty except for the dim digits on a microwave in the corner. You put in the dinner you missed and spin the turntable a few times, thinking of “Counterclockwise Clock.” It counts down three seconds and chimes.",
      "晚上十点半，三楼食堂空荡荡的，只剩角落那台微波炉亮着闪着微光的数字。你把打包没来得及吃的晚饭塞进去，看着倒计时忍不住把转盘狠狠转了几圈，心里默念着“反方向的钟”，惊讶地看着转盘转过最后三秒，“叮”的一声响了。"
    ),
    CampusEventPool.turnaround,
    [
      _ReviewedChoice(
        (
          "Take dinner into the hallway where the date seems to have jumped back, and use the chance to make things right",
          "端起热饭推开三楼食堂的门，走廊上的日期仿佛真的往回拨了几天，趁这次重来把遗憾补上"
        ),
        {"energy": 4},
      ),
      _ReviewedChoice(
        (
          "Laugh at what staying up late is doing to you and take dinner back to the dorm",
          "笑自己熬夜魔怔了，拎起热好的饭照常回寝室"
        ),
        {"energy": 6},
      ),
    ],
  ),
  "ev_ai_neuro_quip": _ReviewedEvent(
    ("AI Said the Quiet Part Out Loud", "AI 突然回了一句大实话"),
    (
      "Late at night, you ask AI to polish your bumpy English essay. It fixes the grammar and adds: “Your main argument is clear. You were obviously tired writing the second half. Want to take ten minutes before you finish?”",
      "深夜赶英文论文时，你把写得磕磕绊绊的草稿丢给 AI 帮忙润色。没想到它改完语法后，在最后多回了一句：“这段的核心论点其实已经很清楚了，就是后半截明显写困了，要不要先歇十分钟再定稿？”"
    ),
    CampusEventPool.turnaround,
    [
      _ReviewedChoice(
        (
          "Take the hint and work through the second half’s reasoning yourself",
          "被说中心事，顺着它的建议把后半截逻辑自己重新顺一遍"
        ),
        {"academic": 1, "tech": 3},
      ),
      _ReviewedChoice(
        (
          "Save yourself some effort and have it expand the conclusion from your outline",
          "干脆省点力，让它照着提纲把结尾段直接扩写完"
        ),
        {"academic": 2},
      ),
      _ReviewedChoice(
        (
          "Close the page, go to bed, and finish with a clear head tomorrow",
          "听劝关掉网页洗洗睡，明早脑子清醒了再收尾"
        ),
        {"energy": 7},
      ),
    ],
  ),
  "ev_sleepless_friday": _ReviewedEvent(
    ("Sleepless on Friday", "睡不着的周五晚上"),
    (
      "It’s late Friday and you can’t sleep. Your condenser mic sits unused when a notification pops up: the short train ticket you waitlisted from Kunshan South for tomorrow morning came through.",
      "周五深夜翻来覆去睡不着，桌角摆着闲置的电容麦，手机偏偏在这时候弹出一条提醒，你前几天随手候补的明早昆山南站短途车票居然兑现成功了。"
    ),
    CampusEventPool.turnaround,
    [
      _ReviewedChoice(
        (
          "Plug in the mic and start a late-night study chat until you feel sleepy",
          "把麦插上，干脆开个深夜伴学杂谈小播聊到犯困"
        ),
        {"social": 2, "energy": -1},
        stream: "started",
      ),
      _ReviewedChoice(
        (
          "Pay for the ticket on a whim and take your backpack to Kunshan South tomorrow",
          "冲动一回直接付款，明早背上双肩包去昆山南站散心"
        ),
        {"energy": 8, "money": -120},
      ),
      _ReviewedChoice(
        (
          "Refund the ticket and fall asleep to a stranger’s livestream",
          "退掉车票，挂个陌生人的深夜直播当白噪音安心入睡"
        ),
        {"energy": 7},
        stream: "listened",
      ),
    ],
  ),
  "ev_album_full": _ReviewedEvent(
    ("Photo Storage Full", "相册空间不足"),
    (
      "Your phone flashes a red storage warning. Your album is full of blurry lecture slides, Dayu Bay sunsets, campus cats, timetable screenshots, and hundreds of carefully edited photos and street scenes.",
      "手机突然弹出存储见底的红字提醒。点开相册翻了翻，里面塞满这几周攒的图：拍糊的课堂 PPT、大渔湾晚霞、校猫、课表截图，还有几百张自己精心调色的出片和外地街景。"
    ),
    CampusEventPool.turnaround,
    [
      _ReviewedChoice(
        (
          "Keep your edited photos and post a few favorites",
          "越翻越上头，几百张出片一张都舍不得删，还顺手挑了几张发动态"
        ),
        {"social": 2, "energy": 3},
      ),
      _ReviewedChoice(
        (
          "Delete only duplicate error screenshots, and keep the slides, cats, and sunsets",
          "只清掉重复的报错截图，拍糊的 PPT、校猫和晚霞全都留着"
        ),
        {"energy": 6},
      ),
      _ReviewedChoice(
        (
          "Notice you shoot more places away from campus and look for next week’s tickets",
          "翻着翻着发现外地定位比教学楼还多，顺手又搜起下周车票"
        ),
        {"social": 1, "energy": 5},
      ),
    ],
  ),
  "encrypted_usb": _ReviewedEvent(
    ("An Upperclassman’s Old Flash Drive", "学长遗落的旧 U 盘"),
    (
      "Flipping through the reference books a graduated senior gave you back in your dorm, an old labeled USB drive slips out. You message him to ask about mailing it back, and he replies: “Keep it—there are some old notes on there if you want to look.”",
      "在宿舍翻毕业学长转送的参考书，夹层滑出一个贴着旧标签的 U 盘。你发微信问要不要寄回，他很随意地说：“哦哦没事，不用寄了，里面好像还有点以前的笔记，你可以看看。”"
    ),
    CampusEventPool.turnaround,
    [
      _ReviewedChoice(
        (
          "Read the shared course notes and file what’s useful",
          "翻出几份公共课笔记认真参考，顺手整理进自己的文件夹"
        ),
        {"academic": 2, "social": 1},
      ),
      _ReviewedChoice(
        (
          "Open their study plan and try following it for a week",
          "好奇点开里面附带的复习节奏和日程表，试着照着跑一周看看"
        ),
        {"academic": 3, "tech": 3},
        risk: "academic",
      ),
      _ReviewedChoice(
        (
          "Thank them, file away the drive, and keep your own pace",
          "道谢后把 U 盘收进抽屉，还是按自己舒服的步调慢慢来"
        ),
        {"energy": 6},
      ),
    ],
  ),
  "library_rain_walk": _ReviewedEvent(
    ("Rain After Closing", "闭馆后的雨夜"),
    (
      "The Library closes at eleven and the lights go out row by row. You open your umbrella outside and find the last student from your floor stuck under the awning without one on the way back to Residence Halls A–H.",
      "十一点闭馆铃刚落，Library 大厅的灯光随着定时开关一排排自动熄灭。你撑伞走出大门，发现外头不知什么时候下起了细雨，同层最后离开的那个同学也正站在屋檐下发愁没带伞，一时没法走回 A–H 栋宿舍。"
    ),
    CampusEventPool.turnaround,
    [
      _ReviewedChoice(
        (
          "Offer to share your umbrella as far as the dorm turnoff",
          "顺口问对方要不要拼一把伞，一起走到宿舍区路口"
        ),
        {"social": 3, "energy": 4},
      ),
      _ReviewedChoice(
        (
          "Nod, walk on under your umbrella, and put on your usual late-night stream",
          "礼貌点个头自己撑伞离开，顺手点开常听的深夜直播边听边走"
        ),
        {"social": 2, "energy": 7},
        risk: "social",
      ),
      _ReviewedChoice(
        (
          "Play a favorite song and hurry back for a hot shower",
          "自己戴上耳机放一首喜欢的歌，听着雨声快步回寝洗个热水澡"
        ),
        {"energy": 8},
      ),
    ],
  ),
  "familymart_oden_midnight": _ReviewedEvent(
    ("The Last Two Pieces of Oden Radish", "关东煮最后两块白萝卜"),
    (
      "At nine o’clock you step out of the study room into FamilyMart for the last two pieces of simmered radish in the oden pot. Someone you know taps your shoulder with a grin: “I was eyeing those too.”",
      "晚上九点从自习室出来逛进全家，刚想让店员夹锅里最后两块炖透的白萝卜，肩膀被人轻轻拍了一下，朋友凑过来笑：“巧了，我也盯着这两块呢。”"
    ),
    CampusEventPool.turnaround,
    [
      _ReviewedChoice(
        (
          "Order another bowl, take one piece each, and share konjac, fish balls, kelp knots, and tempura",
          "干脆多点一碗，一人一块萝卜，再狂加魔芋丝、鱼丸、海带结和甜不辣一起分"
        ),
        {"social": 3, "energy": 7, "money": -22},
      ),
      _ReviewedChoice(
        (
          "Give them both pieces, choose fish balls and kelp, and make breakfast plans",
          "把两块萝卜大方让给对方，自己多夹几串丸子和海带，顺口约好明早一起吃早饭"
        ),
        {"social": 4, "energy": 6, "money": -16},
        risk: "social",
      ),
      _ReviewedChoice(
        (
          "Leave the radish to them and take a rice ball and some konjac back to the dorm",
          "把萝卜留给对方，自己挑个饭团加串魔芋丝带回寝室慢慢吃"
        ),
        {"energy": 6, "money": -12},
      ),
    ],
  ),
  "dorm_mahjong_after_midterm": _ReviewedEvent(
    ("One Seat Short in the Common Room", "活动室三缺一"),
    (
      "After a tough midterm, you head downstairs in your residence hall to take out the trash and hear mahjong tiles clacking in the common room. Your roommate leans out: “We’re one short! Want to play a couple of rounds?”",
      "刚考完一门硬核期中下楼倒垃圾，路过宿舍楼公共活动室听见里面哗啦啦打麻将的声音。室友探出头冲你笑：“正好三缺一，来不来搓两把放松一下？”"
    ),
    CampusEventPool.turnaround,
    [
      _ReviewedChoice(
        (
          "Play two rounds and have the loser buy vending-machine soda for everyone",
          "痛快坐下搓两圈就撤，输家请大家喝贩卖机苏打水"
        ),
        {"social": 3, "energy": 6, "money": -6},
      ),
      _ReviewedChoice(
        (
          "Go for a big one-suit hand while your luck holds",
          "手感来了，全程死憋大牌冲一把清一色"
        ),
        {"social": 5, "energy": 7},
        risk: "social",
      ),
      _ReviewedChoice(
        (
          "Watch a couple of rounds from the door and go upstairs for a nap",
          "站门口看两把热闹，拍拍屁股上楼补觉去"
        ),
        {"energy": 7},
      ),
    ],
  ),
  "lib_security_eleven_pm": _ReviewedEvent(
    ("Closing Time, but I’m Not Ready to Go", "闭馆了，但还不想走"),
    (
      "It’s past eleven and the Library is quiet except for the air conditioner. A guard gently asks you not to stay too late, just as you have an idea for the last two steps of your proof.",
      "过了十一点，Library 安静得只剩空调低鸣，保安路过书架时轻声提醒了一句：“同学，注意一下时间哦，别熬太晚。”偏偏你草稿纸上那道证明刚好卡在最后两步灵感乍现。"
    ),
    CampusEventPool.turnaround,
    [
      _ReviewedChoice(
        (
          "Close the laptop, photograph the draft, and listen to late-night radio back at the dorm",
          "合上电脑先回寝，戴上耳机听会儿深夜电台，拍下草稿纸明早再推"
        ),
        {"academic": 1, "energy": 6},
        stream: "listened",
      ),
      _ReviewedChoice(
        (
          "Stay at the desk and write out the inequality while it’s fresh",
          "干脆留在原位不走了，趁热打铁把刚闪过的不等式彻底写完"
        ),
        {"academic": 4, "tech": 1, "energy": -2},
        risk: "academic",
      ),
      _ReviewedChoice(
        (
          "Walk back with a student from your floor and talk through the stuck point",
          "和同层准备离开的同学结伴走回寝，边走边把卡点口头理一遍"
        ),
        {"academic": 1, "social": 2, "energy": 4},
      ),
    ],
  ),
  "roommate_late_lamp": _ReviewedEvent(
    ("The Little Lamp in the Dorm", "两人寝的一盏小台灯"),
    (
      "It’s half past midnight. You switch off the overhead light, but your roommate is coding under a warm desk lamp on its lowest setting, with a thick towel under the keyboard to keep it quiet.",
      "凌晨十二点半，你关了顶灯准备睡觉，室友还在书桌前开着最暗那档暖光台灯敲代码，怕吵到你特意在键盘底下垫了块厚毛巾。"
    ),
    CampusEventPool.turnaround,
    [
      _ReviewedChoice(
        (
          "Put on your usual late-night radio, say goodnight, and raise the thermostat a degree",
          "戴上耳机挂着常听的深夜电台道声晚安，顺手把空调调高一度"
        ),
        {"social": 1, "energy": 6},
        stream: "listened",
      ),
      _ReviewedChoice(
        (
          "Make two hot cocoas and look at the bug together for ten minutes",
          "泡两杯热可可，坐过去陪着一起看十分钟卡住的 bug"
        ),
        {"tech": 2, "social": 4, "energy": 3},
        risk: "tech",
      ),
      _ReviewedChoice(
        (
          "Toss your roommate a spare steam eye mask and settle into bed",
          "把桌角没拆封的蒸汽眼罩丢给对方一片，翻身安心睡去"
        ),
        {"social": 2, "energy": 7},
      ),
    ],
  ),
  "piano_room_open_slot": _ReviewedEvent(
    ("An Empty Practice Room", "琴房趁虚而入"),
    (
      "The second-floor piano room door is ajar. The last student seems to have left early, leaving four handwritten bars on the music stand and a few unscheduled minutes for you.",
      "路过二楼琴房时发现门虚掩着，上一位预约的同学好像提前走了，谱架上还留着一张只写了四小节的手抄旋律，刚好能让你提前溜进去占个便宜。"
    ),
    CampusEventPool.opportunity,
    [
      _ReviewedChoice(
        (
          "Sit and play the four bars slowly until they feel right",
          "坐下来照着把这四小节慢慢弹顺"
        ),
        {"social": 2},
      ),
      _ReviewedChoice(
        ("Improvise an ending to the fragment", "手痒顺手给它即兴续个结尾"),
        {"social": 4},
        risk: "energy",
      ),
      _ReviewedChoice(
        (
          "Sit and daydream for a moment, then leave the room for the next person",
          "纯坐着发会儿呆，把琴房留给下一位"
        ),
        {"energy": 5},
      ),
    ],
  ),
  "print_corner_reverse": _ReviewedEvent(
    ("Double-Sided, Upside Down", "双面打印全打反了"),
    (
      "Your AB literature seminar needs a hard copy. Ten minutes before class you run to the Library ePrint corner and send in the twenty pages you stayed up formatting. The first sheet comes out upside down on the back, and the printer keeps going.",
      "AB 的文学课要求交纸质版，你熬夜精心排好版的二十页论文离上课只剩十分钟才冲到 Library 打印区刷卡去打，结果打印机刚吐出第一张就正反上下全颠倒了，后面还在咔咔往外喷。"
    ),
    CampusEventPool.opportunity,
    [
      _ReviewedChoice(
        (
          "Pause the job and test one page before reprinting",
          "赶紧按暂停，先单打一页试准方向再重打"
        ),
        {"academic": 2},
      ),
      _ReviewedChoice(
        (
          "Change the binding flip on the spot to save the stack",
          "手速拉满，当场调好装订翻转救回整叠作业"
        ),
        {"academic": 4},
        risk: "academic",
      ),
      _ReviewedChoice(
        (
          "Email the instructor the digital copy and explain what happened",
          "来不及重打了，赶紧给老师发电子版说明情况"
        ),
        {"energy": 4},
      ),
    ],
  ),
  "canteen_last_dumplings": _ReviewedEvent(
    ("The Last Serving at the Canteen", "自选窗口的最后一份"),
    (
      "At closing time in CCTW there’s one serving left of the most popular meat dish. The server lifts her spoon just as a familiar face runs in out of breath.",
      "晚饭快收摊了，CCTW 食堂自选窗口里大家抢着打的那道招牌肉菜只剩最后一份，阿姨刚抬起勺子，身后就气喘吁吁跑进来一个熟面孔。"
    ),
    CampusEventPool.opportunity,
    [
      _ReviewedChoice(
        ("Split the last serving and get extra sides", "跟对方商量拼一盘，多打点配菜一人一半"),
        {"social": 2, "energy": 2},
      ),
      _ReviewedChoice(
        (
          "Ask the server if the kitchen can bring out another batch",
          "嘴甜问问阿姨后厨还能不能再端出一盘"
        ),
        {"social": 4, "energy": 2},
        risk: "social",
      ),
      _ReviewedChoice(
        (
          "Let them have it and go to another floor for hot noodle soup",
          "把这份让给对方，自己转身去别的楼层换碗热汤面"
        ),
        {"social": 1, "energy": 5},
      ),
    ],
  ),
  "bike_bell_repair_shift": _ReviewedEvent(
    ("A Bike Repair on the Way", "半路修单车"),
    (
      "You’re out on your own bike when the chain jams and the bell gives out. You push it into the shade by the road and puzzle through your toolkit.",
      "骑着自己的车出门兜风，半路车链子突然卡壳、车铃也彻底罢工。你把车推到路边树荫下，对着工具包研究了半天。"
    ),
    CampusEventPool.opportunity,
    [
      _ReviewedChoice(
        (
          "Roll up your sleeves and fix the chain and bell",
          "卷起袖子自己动手，把链子和铃铛彻底修顺"
        ),
        {"tech": 3},
      ),
      _ReviewedChoice(
        ("Tune the brake cable while you’re at it", "顺手把刹车线也重新调校紧实，骑起来比新车还顺滑"),
        {"tech": 4, "energy": 3},
        risk: "tech",
      ),
      _ReviewedChoice(
        (
          "Lock the bike here, walk back, and take it to the shop this weekend",
          "算了先锁路边走回去，周末再推去车行花小钱搞定"
        ),
        {"energy": 5, "money": -15},
      ),
    ],
  ),
  "behavior_subject": _ReviewedEvent(
    ("Behavioral Science Trial", "行为科学测试"),
    (
      "In behavioral lab, Xiao Lin gets impossibly fast reaction times. You both stare at the screen, suspect the program’s timing, and sit down to run another calibration.",
      "行为实验课上，小林测出来的反应时数值快得完全不合常理，俩人盯着屏幕面面相觑，怀疑是程序延迟设错了，他赶紧拉你坐下来重跑一轮校准。"
    ),
    CampusEventPool.opportunity,
    [
      _ReviewedChoice(
        (
          "Re-run the baseline calibration and track down the cause",
          "老老实实重跑一遍基线校准找原因"
        ),
        {"tech": 2},
      ),
      _ReviewedChoice(
        (
          "Add a cross-check with your partner to trace the bias",
          "拉着搭档加测一组交叉对照彻查偏差"
        ),
        {"tech": 3, "social": 1},
        risk: "tech",
      ),
      _ReviewedChoice(
        ("Mark the outliers for later and call it a day", "把异常数据标红记下来，今天先撤"),
        {"energy": 4},
      ),
    ],
  ),
  "model_un_debate": _ReviewedEvent(
    ("A Last-Minute Model UN Amendment", "模联突降修正案"),
    (
      "With ten minutes to the vote, an unexpected amendment lands in the Model UN chat. Placards shoot up around the room.",
      "模拟联合国辩论离投票只剩十分钟，群里突然空降一份谁都没预料到的临时修正案，满场代表齐刷刷举牌要求发言。"
    ),
    CampusEventPool.opportunity,
    [
      _ReviewedChoice(
        (
          "Scan the clauses and defend your group’s core position",
          "飞快翻条款，稳稳守住己方核心立场"
        ),
        {"academic": 2, "social": 1},
      ),
      _ReviewedChoice(
        (
          "Work the room and put together a temporary coalition",
          "起身满场串门，五分钟拉起临时联盟"
        ),
        {"social": 4},
        risk: "social",
      ),
      _ReviewedChoice(
        (
          "Skip the fight for the microphone and submit a written position",
          "不抢麦了，利落交一份书面立场声明"
        ),
        {"energy": 5},
      ),
    ],
  ),
  "dayuwan_water_sample": _ReviewedEvent(
    ("Water Sampling", "水样采集"),
    (
      "You’re at Dayu Bay collecting extra samples at dusk. The wind is fierce, and as Xiao Li checks bottles with you, a crosswind nearly swaps two labels.",
      "傍晚去大渔湾补采水样，湖边风大得差点把人吹跑，小李拉着你核对采样瓶，一阵横风吹过两张标签差点贴串了。"
    ),
    CampusEventPool.opportunity,
    [
      _ReviewedChoice(
        (
          "Check every bottle against its number despite the wind",
          "顶着风按编号一瓶瓶核对清楚"
        ),
        {"tech": 2},
      ),
      _ReviewedChoice(
        (
          "Pack up and write down the possible error indoors",
          "先收队回屋，在记录本上把误差备注好"
        ),
        {"academic": 1, "energy": 4},
      ),
    ],
  ),
  "interactive_installation": _ReviewedEvent(
    ("The Installation Goes on Strike", "罢工的展厅装置"),
    (
      "A line has formed before the show opens. Xiao Lin’s interactive exhibit now responds only at the far left, and they call you over in a panic.",
      "作品展开幕前展厅外头已经排起长队，小林的交互装置却突然闹脾气，只在最左边那块死角才有反应，急得直喊你搭把手。"
    ),
    CampusEventPool.opportunity,
    [
      _ReviewedChoice(
        (
          "Recalibrate the sensors while welcoming the first visitors",
          "蹲下来重调感应区，边修边招呼第一批观众"
        ),
        {"tech": 2, "social": 1},
      ),
      _ReviewedChoice(
        (
          "Switch to one visitor at a time to keep the show running",
          "先切单人体验模式限流，保住现场不崩"
        ),
        {"social": 1, "energy": 4},
      ),
    ],
  ),
  "parametric_model_fail": _ReviewedEvent(
    ("The 3D Model Broke", "建模模型出 bug 了"),
    (
      "Right before the deadline, one last Boolean operation wrecks the topology of the model you spent two nights on. The mesh flies apart into a mess of faces.",
      "3D 建模课临交作业前做最后一次布尔运算，刚点下确认，熬了两晚建好的精细模型突然拓扑崩溃，整张网格当场炸成一团乱面片。"
    ),
    CampusEventPool.opportunity,
    [
      _ReviewedChoice(
        (
          "Restore the last good backup and clean up the topology",
          "火速回退到上一个没崩的工程备份重新理顺拓扑"
        ),
        {"tech": 3},
      ),
      _ReviewedChoice(
        (
          "Use your earlier renders to get through today’s presentation",
          "先导出一版之前渲染好的多角度静帧顶上今天的展示"
        ),
        {"energy": 5},
      ),
    ],
  ),
  "health_community_survey": _ReviewedEvent(
    ("They’re Not Sure About Signing", "受访者不太想签同意书"),
    (
      "You hand out consent forms for a community health survey. Several residents look worried by the privacy language. One waves it off: “Signing sounds a bit intimidating. I think I’ll pass.”",
      "做社区健康调研时，递过去知情同意书后，好几位居民看着上面的隐私条款面露忧虑，摆摆手说“签字怪吓人的，这问卷还是算了吧”。"
    ),
    CampusEventPool.opportunity,
    [
      _ReviewedChoice(
        (
          "Sit down and explain in plain language that you collect no names or phone numbers",
          "耐心坐下来用大白话讲清完全匿名、绝不留姓名电话"
        ),
        {"academic": 1, "tech": 2, "social": 1},
      ),
      _ReviewedChoice(
        (
          "Ask the supervising instructor to help explain how the data will be used",
          "请带队老师一起出面解释数据用途，打消大家顾虑"
        ),
        {"tech": 3, "social": 3},
        risk: "social",
      ),
      _ReviewedChoice(
        (
          "Respect their decision, thank them, and approach someone else",
          "充分尊重对方意愿不强求，礼貌道谢后再找下一位"
        ),
        {"energy": 5},
      ),
    ],
  ),
  "archive_manuscript": _ReviewedEvent(
    ("A Missing Book in the Archives", "图书馆档案室少了那一册"),
    (
      "The library catalog says the source is on shelf three. You check three times, but the book simply isn’t there.",
      "去图书馆档案室查资料，目录明明白白写着那份文献就在第三个架子上，可你走到架子前翻来覆去找了三遍，竟然压根没有。"
    ),
    CampusEventPool.opportunity,
    [
      _ReviewedChoice(
        (
          "Trace the volume through the circulation records",
          "顺着借阅登记记录一路反查这册文献去哪儿了"
        ),
        {"academic": 2, "tech": 1},
      ),
      _ReviewedChoice(
        (
          "File a request and sort out the rest of your notes",
          "填张馆内调阅申请先撤，顺手整理好其他笔记"
        ),
        {"academic": 1, "energy": 4},
      ),
    ],
  ),
  "china_oral_history": _ReviewedEvent(
    ("Old Street Names in Old Photos", "老照片里的旧街名"),
    (
      "You take old photos on a community oral-history visit. The map uses new street names, but the older resident remembers only the ones from decades ago. None of them seem to match.",
      "拿着老照片去做社区口述访谈，现在地图上早就换了新路名，受访老人却只认得几十年前的老叫法，聊着聊着全对不上号。"
    ),
    CampusEventPool.opportunity,
    [
      _ReviewedChoice(
        (
          "Write the old and new names side by side on the backs of the photos",
          "在照片背面把新旧地名并排标明白"
        ),
        {"academic": 2, "social": 1},
      ),
      _ReviewedChoice(
        (
          "Come back with an upperclassman and an old map for a longer interview",
          "喊学长带着老地图再来一趟深度复访"
        ),
        {"academic": 3, "social": 2},
        risk: "tech",
      ),
      _ReviewedChoice(
        (
          "Record the original names as spoken and verify them later",
          "先把老叫法原样录下来，回头慢慢核对"
        ),
        {"social": 1, "energy": 4},
      ),
    ],
  ),
  "ppe_policy_clinic": _ReviewedEvent(
    ("A Lively Policy Debate", "激情四溢的政策讨论"),
    (
      "Half an hour into the seminar nobody has budged. Breaking the discussion into efficiency, fairness, and rights on the whiteboard finally gives everyone something to work with.",
      "研讨课争论了半小时谁也说服不了谁，把效率、公平和权利三大块拍上白板拆开后，整场讨论终于找到了 落脚点。"
    ),
    CampusEventPool.opportunity,
    [
      _ReviewedChoice(
        (
          "Respond point by point across the three parts of the whiteboard",
          "顺着三块白板一条条拆开回应"
        ),
        {"academic": 2, "social": 1},
      ),
      _ReviewedChoice(
        (
          "Ask the instructor to play a policymaker and challenge your proposal",
          "请老师客串决策者连环追问，硬刚一轮答辩"
        ),
        {"academic": 3, "social": 3},
        risk: "academic",
      ),
      _ReviewedChoice(
        (
          "Take down the key feedback and rewrite just the most important slide",
          "记下核心反馈，回去只大改最关键那一页"
        ),
        {"academic": 1, "energy": 4},
      ),
    ],
  ),
  "environment_sensor_drift": _ReviewedEvent(
    ("Sensors Gone Wrong After Rain", "雨后失灵的传感器"),
    (
      "After a downpour in Kunshan, the outdoor sensors are all reading high. You retest along the lake and find several instruments in the grass whose readings drifted after getting wet.",
      "昆山刚下完一场大雨，户外环境传感器的读数全线偏高，你沿着湖边一路复测，终于在草丛边揪出了进水漂移的那几台。"
    ),
    CampusEventPool.opportunity,
    [
      _ReviewedChoice(
        (
          "Use the standard solution to recalibrate each unit",
          "提着标准液一台台重新校准到位"
        ),
        {"tech": 2},
      ),
      _ReviewedChoice(
        (
          "Hold the release and flag the anomalous charts",
          "先暂停发数据，给图表打上异常提醒标记"
        ),
        {"academic": 1, "energy": 4},
      ),
    ],
  ),
  "health_question_translation": _ReviewedEvent(
    ("Fine-Tuning a Bilingual Survey", "精翻双语问卷"),
    (
      "The same question comes across slightly differently in Chinese and English. In the pilot, the two versions get entirely different answers.",
      "同一道调研问题，中文版和英文版读起来微妙地差了一层语气，试测下来两边受访者给出的答案居然完全不同。"
    ),
    CampusEventPool.opportunity,
    [
      _ReviewedChoice(
        (
          "Ask respondents what each version sounds like to them",
          "请受访者分别聊聊两种问法听着啥感觉"
        ),
        {"academic": 2, "social": 1},
      ),
      _ReviewedChoice(
        (
          "Have the instructor and classmates do a quick back-translation",
          "拉老师和同学现场做一轮双语回译把关"
        ),
        {"academic": 3, "social": 2},
        risk: "tech",
      ),
      _ReviewedChoice(
        (
          "Set that question aside and keep the original responses",
          "先搁置这题，保留原始回答不硬凑"
        ),
        {"energy": 4},
      ),
    ],
  ),
  "china_place_name_bridge": _ReviewedEvent(
    ("Old Place Names the Map Can’t Find", "导航找不到的老地名"),
    (
      "On a local field trip, the names on an old map don’t match your phone. A friendly resident stops and talks you through how the area changed over several decades.",
      "做本地田野调研时，老地图上的地名和现在手机导航完全对不上，幸好路过的社区阿姨热心聊了半天，帮你串起了中间几十年的变迁。"
    ),
    CampusEventPool.opportunity,
    [
      _ReviewedChoice(
        ("Make a quick reference sheet for old and new names", "顺手整理一张新旧地名速查表"),
        {"academic": 2, "tech": 1},
      ),
      _ReviewedChoice(
        (
          "Check local records and old maps with an upperclassman",
          "找学长翻地方志和旧地图逐条对证"
        ),
        {"academic": 3, "social": 2},
        risk: "tech",
      ),
      _ReviewedChoice(
        (
          "Circle the uncertain names for later verification",
          "先把拿不准的地名圈出来留待核查"
        ),
        {"energy": 4},
      ),
    ],
  ),
  "roommate_game_queue": _ReviewedEvent(
    ("One Short in the Ranked Queue", "室友开黑四缺一"),
    (
      "After dinner your roommate hops into voice chat, leans over, and grins: “We’re one short for ranked. Quick match?”",
      "晚饭后室友已经把语音连好，探出头冲你挤眉弄眼：“就差你一个开排位了，速来一把？”"
    ),
    CampusEventPool.opportunity,
    [
      _ReviewedChoice(
        ("Set a one-match limit before you queue", "立好 flag：说好只打一把就下线"),
        {"social": 1, "energy": 6},
      ),
      _ReviewedChoice(
        ("Sit this one out and coach from a chair", "摆摆手不上了，搬个凳子在旁边当军师"),
        {"social": 1, "energy": 5},
      ),
    ],
  ),
  "lawn_badminton_match": _ReviewedEvent(
    ("A Last-Minute Badminton Court", "捡漏晚间羽毛球场"),
    (
      "Someone drops a prime evening badminton booking in the sports chat. They need a player who can grab a racket and get there in five minutes.",
      "运动群里刚有人临时退了一块晚间黄金时段室内羽毛球场，正好缺个能五分钟拎拍赶到的人。"
    ),
    CampusEventPool.opportunity,
    [
      _ReviewedChoice(
        (
          "Reply “I’m in,” grab your racket and water, and go",
          "秒回“我来”，抓起球拍和水壶就冲"
        ),
        {"social": 1, "energy": 6},
      ),
      _ReviewedChoice(
        (
          "Take your roommate and try playing for two hours",
          "顺手拽上室友组队，挑战连打两小时"
        ),
        {"social": 3, "energy": 8},
        risk: "social",
      ),
      _ReviewedChoice(
        (
          "Give the spot to someone closer and rest your legs",
          "今天腿有点酸，把坑让给住得近的同学"
        ),
        {"energy": 5},
      ),
    ],
  ),
  "peer_tutoring": _ReviewedEvent(
    ("Tutoring Three Subjects at Once", "家教被塞满三科错题"),
    (
      "Your weekend tutoring session was supposed to be an hour of math. The parent sets down three thick error notebooks for Chinese, math, and English.",
      "周末兼职家教原本约好只讲一小时数学，坐下后家长顺手把语数英三大本错题本全推了过来。"
    ),
    CampusEventPool.opportunity,
    [
      _ReviewedChoice(
        (
          "Pick the subject that most needs attention and explain it properly",
          "挑最要命的那一科讲透，保证听懂"
        ),
        {"academic": 1, "money": 80},
      ),
      _ReviewedChoice(
        (
          "Offer longer, separate lessons by subject at a higher rate",
          "干脆跟家长谈成长期分科辅导，顺势加时提价"
        ),
        {"social": 2, "money": 160},
        risk: "money",
      ),
      _ReviewedChoice(
        (
          "Make a study outline, mark key points, and finish on time",
          "列张复习提纲划完重点，准点收工不加班"
        ),
        {"energy": 4, "money": 60},
      ),
    ],
  ),
  "club_trailer_edit": _ReviewedEvent(
    ("The Trailer, Final Final Version Five", "预告片改到第五版"),
    (
      "You’re cutting a club trailer when the president sends edits labeled “final, no more changes v5.” The official account posts at eight tonight.",
      "帮社团剪活动预告片，社长刚刚发来“最终确认不改版 v5”的修改意见，可公众号今晚八点就要推文。"
    ),
    CampusEventPool.opportunity,
    [
      _ReviewedChoice(
        (
          "Lock the main cut and fix the three most visible problems",
          "锁死主线，只动影响观感的三处硬伤"
        ),
        {"tech": 1, "social": 1, "money": 30},
      ),
      _ReviewedChoice(
        (
          "Export the video and politely decline a sixth round of edits",
          "果断导出成片交差，礼貌谢绝第六轮返工"
        ),
        {"energy": 4, "money": 20},
      ),
    ],
  ),
  "hrc_reimbursement": _ReviewedEvent(
    ("Two Missing Reimbursement Signatures", "报销单还差俩签字"),
    (
      "On your admin shift, you find two missing signatures in a stack of event receipts. The finance window closes in half an hour.",
      "助管值班整理一厚叠活动发票，翻到最后发现少了两个经办人签字，而财务报销窗口半小时后就要关门。"
    ),
    CampusEventPool.opportunity,
    [
      _ReviewedChoice(
        (
          "Sort the amounts and get the biggest receipts signed first",
          "按金额从大到小排，先把大额签字补齐"
        ),
        {"academic": 1, "money": 30},
      ),
      _ReviewedChoice(
        (
          "Agree on rush hours and track everyone down for signatures",
          "谈好加急工时，一路小跑直接堵人签完"
        ),
        {"social": 2, "money": 60},
        risk: "money",
      ),
      _ReviewedChoice(
        (
          "Submit the completed paperwork and leave the rest for next week",
          "先把材料齐全的那批交了，缺字的等下周"
        ),
        {"energy": 4, "money": 20},
      ),
    ],
  ),
  "esports_boosting": _ReviewedEvent(
    ("A Rank-Boosting DM", "收到代练私信"),
    (
      "An account sends a rank screenshot and asks you to play a few promotion matches for them, saying payment is negotiable. Something feels off.",
      "游戏主页突然收到一条私信，对方晒了张段位截图，客气地问你方不方便帮打几把晋级赛、“报酬好商量”，听着隐约有点踩线。"
    ),
    CampusEventPool.opportunity,
    [
      _ReviewedChoice(
        (
          "Decline boosting and offer normal same-rank games together",
          "婉拒代打，只接正常同段位开黑陪玩"
        ),
        {"social": 1, "money": 40},
      ),
      _ReviewedChoice(
        (
          "Invite them to a publicly streamed coaching game at a stated price",
          "干脆约对方来一局公开水友教学局，明码标价"
        ),
        {"tech": 1, "social": 4, "money": 80},
        risk: "money",
      ),
      _ReviewedChoice(
        ("Politely turn it down and stay out of it", "礼貌回绝，不碰这单省心"),
        {"energy": 4},
      ),
    ],
  ),
  "food_vlog_ad": _ReviewedEvent(
    ("A Real Recommendation or a Kickback?", "真实推荐还是拿回扣"),
    (
      "A new off-campus shop offers a free meal and cashback if you praise them and bring friends. You paid your own way last time and thought it was just okay.",
      "校外新开的小店店主私信你，说只要你顺手帮着夸几句、拉朋友过来打卡，下次直接给你免单返现；可你上次自费去吃其实觉得味道很一般。"
    ),
    CampusEventPool.opportunity,
    [
      _ReviewedChoice(
        (
          "Recommend only the two dishes that were actually good",
          "只把确实还行的那两道菜如实推给朋友，不盲目吹捧"
        ),
        {"social": 1, "money": 40},
      ),
      _ReviewedChoice(
        (
          "Decline the rebate and tell your friends what you really thought",
          "谢绝店主的返现优惠，按真实体验跟朋友实话实说"
        ),
        {"social": 2, "energy": 4},
      ),
    ],
  ),
  "bio_culture_crash": _ReviewedEvent(
    ("Something’s Off in the Culture Dish", "培养皿好像不太对劲"),
    (
      "The moment you open the incubator, you see a color that shouldn’t be in the culture dish. Everyone around the bench goes quiet.",
      "打开培养箱那一秒，皿里飘出一片不该有的奇怪颜色，整组围在实验台前瞬间鸦雀无声。"
    ),
    CampusEventPool.pressure,
    [
      _ReviewedChoice(
        (
          "Isolate the contaminated dish and start by checking the negative controls",
          "立刻封存污染皿，从阴性对照一路排查"
        ),
        {"academic": 1, "tech": 2},
      ),
      _ReviewedChoice(
        ("Discard this batch and book the next run", "认栽作废这批，赶紧约下一轮实验补救"),
        {"energy": 4},
      ),
    ],
  ),
  "materials_sem_queue": _ReviewedEvent(
    ("The Instrument Booking Collides", "仪器预约临时撞车"),
    (
      "You get to the lab with your samples to find maintenance has been scheduled. Your group has lost most of its time on the instrument.",
      "刚抱着样品盒赶到实验室，却发现仪器临时安排了维护检修，留给你们组的可用窗口一下子被压缩掉了一大半。"
    ),
    CampusEventPool.pressure,
    [
      _ReviewedChoice(
        (
          "Trim the sample list and measure the two most important ones before maintenance",
          "果断精简样品，挑最核心的两件抢在检修前测完"
        ),
        {"tech": 2},
      ),
      _ReviewedChoice(
        (
          "Stop rushing, book tomorrow’s open slot, and head back",
          "不硬赶了，重新约好明天的空闲时段先回寝"
        ),
        {"energy": 5},
      ),
    ],
  ),
  "curation_labels": _ReviewedEvent(
    ("Straightening the Gallery Labels", "策展贴标签"),
    (
      "The exhibition opens tomorrow morning. Xiao Chen is mounting labels alone and thinks the last few are crooked. They ask you to help check the level.",
      "展览明早就要开幕，小陈一个人对着满墙作品贴展签，怎么看都觉得最后几张贴歪了，赶紧拉你进布展现场帮着盯水平线。"
    ),
    CampusEventPool.pressure,
    [
      _ReviewedChoice(
        (
          "Run a straight guide line and align every label",
          "拉根细线逐张对齐，贴到强迫症看着都舒服"
        ),
        {"tech": 1, "social": 2},
      ),
      _ReviewedChoice(
        (
          "Fix the most visible labels along the main aisle and call it a night",
          "先把主通道最显眼的那几张调正，早点收工休息"
        ),
        {"energy": 4},
      ),
    ],
  ),
  "film_construction_audio": _ReviewedEvent(
    ("Next Door Ruined My Voice-Over", "隔壁的噪音毁了我的配音"),
    (
      "You and Xiao Wang are recording narration in your dorm. Just as you get the delivery right, the room next door erupts in laughter and shouting. The mic catches all of it.",
      "你和小王正窝在宿舍里录短片旁白，刚录到情绪最到位的一段，隔壁寝室突然爆发出一阵震天响的大笑和起哄声，全被麦克风收了进去。"
    ),
    CampusEventPool.pressure,
    [
      _ReviewedChoice(
        (
          "Ask next door for ten quiet minutes and finish the take",
          "礼貌去敲隔壁门商量安静十分钟，趁热打铁把这段录完"
        ),
        {"tech": 2, "social": 1},
      ),
      _ReviewedChoice(
        (
          "Take the mic and laptop to an empty classroom and record it again",
          "干脆不管了，抱上麦克风和电脑换去安静空教室重录一遍"
        ),
        {"tech": 1, "energy": 4},
      ),
    ],
  ),
  "finance_margin_call": _ReviewedEvent(
    ("A Margin Call in the Trading Sim", "课程模拟盘爆仓"),
    (
      "The chart in the finance-class simulator plunges. Your team’s virtual margin hits zero in seconds, and everyone catches their breath.",
      "金融课模拟盘行情曲线突然垂直跳水，小组账户里的虚拟保证金一眨眼见了底，全组盯着屏幕倒吸一口凉气。"
    ),
    CampusEventPool.pressure,
    [
      _ReviewedChoice(
        (
          "Cut the losses and close the most volatile positions",
          "果断止损，先平掉波动最狠的仓位"
        ),
        {"academic": 2},
      ),
      _ReviewedChoice(
        ("Rebalance what’s left and bet on a rebound", "反手赌一波反弹，重配剩余仓位搏命"),
        {"academic": 4},
        risk: "academic",
      ),
      _ReviewedChoice(
        ("Step out and write a solid postmortem", "不赌了，干脆退场写份扎实的复盘报告"),
        {"academic": 1, "energy": 4},
      ),
    ],
  ),
  "ppe_argument_map": _ReviewedEvent(
    ("Something’s Off in the Argument", "总感觉逻辑有点混乱"),
    (
      "Three colors of arrows lead from one premise to opposite conclusions. The whiteboard is a tangle and the whole group is stuck.",
      "小组讨论把同一条前提用三种颜色的箭头连向完全相反的结论，白板画成一团乱麻，大家彻底卡壳了。"
    ),
    CampusEventPool.pressure,
    [
      _ReviewedChoice(
        ("Pause and agree on what each color means", "先叫停，把三种箭头代表啥统一讲明白"),
        {"academic": 2, "social": 1},
      ),
      _ReviewedChoice(
        (
          "Take the strongest opposing view and redraw the argument map",
          "换最犀利的反方视角把整张图推倒重画"
        ),
        {"academic": 4, "social": 1},
        risk: "academic",
      ),
      _ReviewedChoice(
        (
          "Draft separate versions and combine them in the morning",
          "各写各的一版，睡醒明早再来合图"
        ),
        {"energy": 4},
      ),
    ],
  ),
  "governance_hearing_minutes": _ReviewedEvent(
    ("A Surprise Topic at the Mock Hearing", "模拟听证会临时加题"),
    (
      "The chair adds a topic without warning. The room is already arguing it, and you haven’t finished the previous page of minutes.",
      "模拟听证会主席突然临时加了一项议题，场上已经开始交锋，你的会议记录还停在上一页没写完。"
    ),
    CampusEventPool.pressure,
    [
      _ReviewedChoice(
        (
          "Finish the last decision quickly and start a fresh page",
          "手速补完上一项决议，再新起一页跟进"
        ),
        {"academic": 2},
      ),
      _ReviewedChoice(
        (
          "Ask the chair to clarify the scope of the new topic",
          "直接举手请主席界定清楚新议题范围"
        ),
        {"academic": 3, "social": 2},
        risk: "academic",
      ),
      _ReviewedChoice(
        (
          "Leave a marker and fill in the missing details from the recording",
          "先画个记号留白，散会找录音补全"
        ),
        {"energy": 4},
      ),
    ],
  ),
  "materials_sample_crack": _ReviewedEvent(
    ("The 3D Print Cracked!", "3D 打印裂了！"),
    (
      "A six-hour print in the maker space is nearly done. Up close, the base has curled and split along the edge. The whole team’s heart sinks.",
      "创客空间里打印了六个小时的模型眼看就要收尾，凑近一看底座边缘居然翘边裂开一道大缝，全组心都凉了半截。"
    ),
    CampusEventPool.pressure,
    [
      _ReviewedChoice(
        (
          "Photograph the lifted edge and log your adjustments for the review",
          "拍照记录翘边原因，老老实实调参数写进复盘"
        ),
        {"tech": 2},
      ),
      _ReviewedChoice(
        (
          "Reset the bed temperature and supports with your partner and print it again overnight",
          "拉着搭档重新调底板温度和支撑结构，连夜重打一版"
        ),
        {"tech": 4, "social": 1, "energy": -2},
        risk: "tech",
      ),
      _ReviewedChoice(
        (
          "Carefully patch it with sandpaper and glue for the demonstration",
          "不重打了，拿砂纸和胶水细心修补一下先顶上展示"
        ),
        {"academic": 1, "energy": 4},
      ),
    ],
  ),
  "amcs_solver_divergence": _ReviewedEvent(
    ("The Solver Blew Up", "数值迭代跑炸了"),
    (
      "On iteration thirty, the assignment code diverges into a screen full of NaNs. The submission countdown is still ticking in the corner.",
      "作业代码迭代到第三十步突然发散成一屏幕 NaN，而提交截止倒计时还在右下角滴答作响。"
    ),
    CampusEventPool.pressure,
    [
      _ReviewedChoice(
        (
          "Reduce the step size and find where it first diverges",
          "调小步长，先把第一次发散的节点抓出来"
        ),
        {"academic": 1, "tech": 2},
      ),
      _ReviewedChoice(
        (
          "Submit a stable baseline and explain where it converges",
          "交一版能稳定跑通的基线，坦诚注明收敛边界"
        ),
        {"academic": 1, "energy": 4},
      ),
    ],
  ),
  "ds_label_leakage": _ReviewedEvent(
    ("The Validation Score Was a Mirage", "验证集高分竟是假象"),
    (
      "The model scores so well on validation you nearly screenshot it for the group. Then you find the label information hiding in the training features.",
      "模型验证准确率高到离谱，刚准备截图发群炫耀，一查代码才发现标签信息悄悄混进了训练特征里。"
    ),
    CampusEventPool.pressure,
    [
      _ReviewedChoice(
        (
          "Rebuild the feature list and isolate the labels completely",
          "推倒重理特征清单，彻底隔离标签泄漏"
        ),
        {"academic": 1, "tech": 2},
      ),
      _ReviewedChoice(
        (
          "Pull the inflated results and rerun a clean baseline",
          "赶紧撤下虚高结果，重跑干净基线"
        ),
        {"energy": 4},
      ),
    ],
  ),
  "wifi_ddl": _ReviewedEvent(
    ("The Wi-Fi Dies at 99%", "交作业卡在 99% 断网"),
    (
      "Two minutes before the deadline, the upload stalls at 99%. The campus Wi-Fi goes down, and the browser’s little dinosaur appears.",
      "截止前两分钟，上传进度条死死停在 99%，校园网偏偏在这时候断了线，浏览器弹出小恐龙。"
    ),
    CampusEventPool.pressure,
    [
      _ReviewedChoice(
        (
          "Switch to your hotspot and upload just the final PDF",
          "秒开手机热点，只传最核心的终稿 PDF"
        ),
        {"academic": 2, "energy": -1},
      ),
      _ReviewedChoice(
        (
          "Take a timestamped screenshot and email the instructor right away",
          "截好带时间戳的图，立刻发邮件向老师报备"
        ),
        {"energy": 4},
      ),
    ],
  ),
  "api_quota_midnight": _ReviewedEvent(
    ("A Long Queue for the Lab GPUs", "实验室 GPU 排长队"),
    (
      "You log into the lab server late at night and the shared queue is packed. The comparison is due tomorrow morning and all you can do is watch the queue.",
      "深夜连上实验室服务器，发现共享队列排得密密麻麻，可明早就要交对照实验结果，你只能盯着排队状态发愁。"
    ),
    CampusEventPool.pressure,
    [
      _ReviewedChoice(
        (
          "Download the logs and organize the comparisons that finished",
          "先拉回已有日志，把跑完的对照整理透"
        ),
        {"tech": 2},
      ),
      _ReviewedChoice(
        ("Make a lighter run and wait for a free node", "改好轻量化脚本，蹲空闲节点硬跑一轮"),
        {"tech": 4, "energy": -2},
        risk: "tech",
      ),
      _ReviewedChoice(
        (
          "Note the job number, set up monitoring, and check in the morning",
          "记下作业编号设好监控，先睡明早再看"
        ),
        {"energy": 5},
      ),
    ],
  ),
  "mahjong_fourth_seat": _ReviewedEvent(
    ("A Late-Night Takeout Order", "室友半夜拉你拼夜宵"),
    (
      "At half past eleven you’re about to wind down when your roommate leans over their delivery app: “We’re fifteen yuan short of the discount. Want to order a late-night snack together?”",
      "晚上十一点半你刚准备收摊，室友盯着外卖页面凑不够起送费，探出头眼巴巴问你：“差十五块满减，要不要一起拼个夜宵？”"
    ),
    CampusEventPool.pressure,
    [
      _ReviewedChoice(
        (
          "Split a light snack and talk for a while before bed",
          "痛快拼一份清淡小食，顺便一块聊会儿天再睡"
        ),
        {"social": 2, "energy": 5, "money": -18},
      ),
      _ReviewedChoice(
        (
          "Invite the next room and put together a larger order for the discount",
          "干脆拉上隔壁寝一起凑大单，顺手解锁满减神券"
        ),
        {"social": 4, "energy": 5, "money": -15},
        risk: "social",
      ),
      _ReviewedChoice(
        (
          "Skip the food, drink some warm water, and get to bed",
          "坚定忍住诱惑，喝口温水早点上床睡觉"
        ),
        {"energy": 7},
      ),
    ],
  ),
  "pool_lane_checkin": _ReviewedEvent(
    ("Running Into a Friend at the Pool", "游泳馆偶遇朋友"),
    (
      "You walk up to the pool ready to get in and see a friend you haven’t made plans with in ages warming up. You both smile.",
      "换好泳衣刚走到泳池边准备下水，正好撞见好久没约上的朋友也在旁边热身，俩人相视一笑。"
    ),
    CampusEventPool.pressure,
    [
      _ReviewedChoice(
        (
          "Swim a few easy laps together and catch up by the pool",
          "并排慢悠悠游几圈，顺便在池边聊会儿近况"
        ),
        {"social": 2, "energy": 7},
      ),
      _ReviewedChoice(
        ("Challenge each other to a target distance", "互相较劲约着游满目标距离，痛快出趟汗"),
        {"social": 3, "energy": 8},
        risk: "energy",
      ),
      _ReviewedChoice(
        ("Say hello and swim at your own pace", "打个招呼各自按自己的节奏放松游"),
        {"energy": 7},
      ),
    ],
  ),
  "used_monitor_meetup": _ReviewedEvent(
    ("Picking Up a Used Monitor", "本地自提二手显示器"),
    (
      "You meet a local Kunshan seller outside the gate to pick up a secondhand monitor. The box is noticeably more battered than in the listing photos, though the screen does light up when powered on.",
      "谈好价后你约了昆山本地卖家在校门外自提二手显示器。到了现场一看外箱比闲置图旧了两圈，好在通上电屏幕倒是能正常亮。"
    ),
    CampusEventPool.pressure,
    [
      _ReviewedChoice(
        (
          "Test for dead pixels and bad ports, then let it run for ten minutes before taking it",
          "当场测坏点、试接口、连开十分钟验明正身再抱走"
        ),
        {"tech": 3, "money": -80},
      ),
      _ReviewedChoice(
        (
          "Politely back out and go back to campus without it",
          "感觉有点悬，礼貌道谢空手回校不踩坑"
        ),
        {"social": 1, "energy": 4},
      ),
    ],
  ),
  "ai_fake_library": _ReviewedEvent(
    ("AI Made That Up?!", "AI 幻觉？！"),
    (
      "After an hour of debugging and searching the docs and GitHub, you realize the package AI recommended doesn’t exist.",
      "跟着报错排查了整整一小时，翻遍文档和 GitHub 才哭笑不得地发现，AI 给你推荐的那个包名压根不存在。"
    ),
    CampusEventPool.pressure,
    [
      _ReviewedChoice(
        (
          "Check the official docs and find a real dependency",
          "乖乖翻官方文档，找真正靠谱的依赖替代"
        ),
        {"academic": 1, "tech": 2},
      ),
      _ReviewedChoice(
        (
          "Roll back to the last good commit and look again tomorrow",
          "先回退到没报错的旧提交，明天脑子清醒再查"
        ),
        {"energy": 5},
      ),
    ],
  ),
  "miniprogram_rush": _ReviewedEvent(
    ("A Rush Mini-App Job", "小程序开发急单"),
    (
      "The off-campus client’s mini-app brief is three lines long. The launch is scheduled for nine tomorrow morning.",
      "接的校外小程序外包，客户发来的需求文档只有短短三行字，上线时间却赫然写着“明天早上九点”。"
    ),
    CampusEventPool.pressure,
    [
      _ReviewedChoice(
        (
          "Define a minimum viable scope and deliver the essentials first",
          "立刻拆出最小可用清单，先交核心功能"
        ),
        {"tech": 2, "money": 50},
      ),
      _ReviewedChoice(
        (
          "Decline the rush build and offer a paid requirements session",
          "拒绝明早赶工，只接一单付费需求梳理"
        ),
        {"academic": 1, "energy": 4, "money": 30},
      ),
    ],
  ),
  "teammate_missing": _ReviewedEvent(
    ("A Teammate Vanishes Before the Defense", "答辩前夜队友失联"),
    (
      "You present tomorrow morning, but the lead speaker’s slides are empty and they missed three WeChat calls. The entire team is scrambling.",
      "明早就要上台答辩，负责主讲的队友那几页 PPT 还空着，微信语音打了三个全没接，全组急得团团转。"
    ),
    CampusEventPool.pressure,
    [
      _ReviewedChoice(
        (
          "Take the lead and organize the material you already have",
          "先顶上主讲位，把手里现有材料串顺"
        ),
        {"academic": 2, "social": 1, "energy": -1},
      ),
      _ReviewedChoice(
        (
          "Use the edit history to check in and reassign the work tonight",
          "顺着文档最后编辑时间找人，连夜重排全组分工"
        ),
        {"academic": 4, "social": 2, "energy": -2},
        risk: "academic",
      ),
      _ReviewedChoice(
        (
          "Tell the instructor what happened and submit using the absence plan",
          "如实发邮件告知老师，按缺席预案提交"
        ),
        {"academic": 1, "energy": 4},
      ),
    ],
  ),
  "fieldwork_dialect": _ReviewedEvent(
    ("A Dialect Listening Test", "访谈变方言听力题"),
    (
      "Your fieldwork interviewee laughs and switches into her Kunshan dialect. Your notes turn into question marks and your partner can barely hold back a laugh.",
      "田野访谈聊到兴头上，受访阿姨笑着切回了地道昆山方言，你的录音速记瞬间变成一排问号，旁边搭档也憋着笑。"
    ),
    CampusEventPool.turnaround,
    [
      _ReviewedChoice(
        (
          "Ask her to slow down and explain in her own words",
          "请阿姨用平时顺口的话慢慢拆开解释"
        ),
        {"tech": 2, "social": 1},
      ),
      _ReviewedChoice(
        (
          "Ask the trip leader who knows the dialect to interpret",
          "喊懂方言的带队老师现场当翻译搭桥"
        ),
        {"tech": 3, "social": 2},
        risk: "tech",
      ),
      _ReviewedChoice(
        (
          "Stop recording, thank her, and schedule a return with an interpreter",
          "先停录道谢，约好带翻译下次再来复访"
        ),
        {"social": 1, "energy": 4},
      ),
    ],
  ),
  "behavior_replication_check": _ReviewedEvent(
    ("The Experiment and the Pilot Disagree", "正式实验和预实验打架"),
    (
      "The full sample shows the opposite trend from the pilot. Your lab partner calls you to the computer and you trace the procedure from the beginning, half anxious and half excited.",
      "正式样本跑出来的趋势跟预实验完全反着来，同组同学拉着你在电脑前从头捋了一遍实验流程，气氛既紧张又刺激。"
    ),
    CampusEventPool.turnaround,
    [
      _ReviewedChoice(
        (
          "Compare the pilot and full procedures step by step",
          "一条条对照预实验和正式流程找差异"
        ),
        {"academic": 1, "tech": 2},
      ),
      _ReviewedChoice(
        ("Do a small blinded rerun with your partner", "和搭档盲法重跑一轮小样本验真伪"),
        {"tech": 4, "social": 1},
        risk: "tech",
      ),
      _ReviewedChoice(
        (
          "Hold the conclusion and write up the discrepancy",
          "先按下结论不乱发，认真写份偏差说明"
        ),
        {"energy": 5},
      ),
    ],
  ),
  "governance_implementation_map": _ReviewedEvent(
    ("When Flowcharts Get Tangled", "流程图互相缠斗"),
    (
      "Halfway through drawing a policy workflow, your team sees that the real bottleneck isn’t where you first guessed. Suddenly the whole team sees a way forward.",
      "大家在白板上把政策执行流程画到一半，突然发现真正卡壳的环节根本不在一开始猜的位置，全组眼前一亮。"
    ),
    CampusEventPool.turnaround,
    [
      _ReviewedChoice(
        ("Redraw the workflow as it actually happens", "干脆照着真实经办路径重新画一张"),
        {"academic": 1, "tech": 2},
      ),
      _ReviewedChoice(
        (
          "Ask the instructor to add the front-line staff’s perspective",
          "请老师补上一线经办人的视角把图补活"
        ),
        {"tech": 3, "social": 2},
        risk: "tech",
      ),
      _ReviewedChoice(
        ("Mark the breakpoints without assigning blame", "把断点先标清楚，不急着乱贴责任标签"),
        {"academic": 1, "energy": 4},
      ),
    ],
  ),
  "bio_faint_band": _ReviewedEvent(
    ("Where’s the Gel Band?", "电泳条带怎么没颜色"),
    (
      "The developed gel shows just one barely visible band. A passing upperclassman takes a calm look and helps you trace the problem from the control group.",
      "显影出来只剩一条若有若无的极淡条带，你正发愁，路过的学姐倒很淡定，拉着你从对照组开始一层层排查。"
    ),
    CampusEventPool.turnaround,
    [
      _ReviewedChoice(
        (
          "Work back from the positive control to find where things went wrong",
          "顺着阳性对照一步步反推哪里出了偏差"
        ),
        {"academic": 1, "tech": 2},
      ),
      _ReviewedChoice(
        (
          "Save the original image, take a break, and book the next development session",
          "把原片保存好，先歇会儿再约下一轮显影"
        ),
        {"energy": 4},
      ),
    ],
  ),
  "econometrics_sign_flip": _ReviewedEvent(
    ("The Regression Coefficient Flips", "回归系数突然反水"),
    (
      "You add a single control, and the coefficient you care about switches signs. The group gathers for a rerun and finds a mechanism worth looking into.",
      "刚往回归模型里多加了一个控制变量，核心系数居然正负倒转，组员立马凑过来一起重跑核对，反而发现了有趣的机制。"
    ),
    CampusEventPool.turnaround,
    [
      _ReviewedChoice(
        (
          "Add the variables one by one to find where the sign changes",
          "一个变量一个变量加进去，揪出变号拐点"
        ),
        {"academic": 2, "tech": 1},
      ),
      _ReviewedChoice(
        (
          "Show both results side by side and explain the model’s sensitivity",
          "把两套结果并排留着，诚实写清模型敏感度"
        ),
        {"academic": 1, "energy": 4},
      ),
    ],
  ),
  "fieldwork_consent_rewrite": _ReviewedEvent(
    ("The Consent Form Sounds Like a Contract", "同意书太官方了"),
    (
      "You hand over the consent form. The interviewee frowns at the legal-sounding language. You and your partner decide to rewrite it in plain language on the spot.",
      "刚把知情同意书递过去，受访者盯着上面一整段像法律条文一样的官方措辞直皱眉，你和搭档对视一眼，决定当场改成大家都能看懂的大白话。"
    ),
    CampusEventPool.turnaround,
    [
      _ReviewedChoice(
        (
          "Explain each sentence plainly and answer their concerns",
          "逐句换成大白话讲清楚，让对方彻底放心"
        ),
        {"academic": 1, "social": 2},
      ),
      _ReviewedChoice(
        (
          "Ask your partner to say it back, check for ambiguity, and polish the survey",
          "请搭档现场复述一遍确认没有歧义，顺便润色整份问卷"
        ),
        {"tech": 2, "social": 3},
        risk: "tech",
      ),
      _ReviewedChoice(
        (
          "Put away the old version and arrange a follow-up once it’s ready",
          "先收起旧版改踏实了再来，礼貌约好下次时间"
        ),
        {"social": 1, "energy": 4},
      ),
    ],
  ),
  "amcs_counterexample": _ReviewedEvent(
    ("One Counterexample Stops the Room", "让全场震撼瘫坐的反例"),
    (
      "After an afternoon of work, a counterexample in the corner of the whiteboard overturns your conjecture. The room goes quiet, then everyone sinks into their seats. Suddenly a new proof idea clicks.",
      "推了半下午的数学猜想被白板角落一个反例直接推翻，全场沉默两秒后集体震撼瘫坐，结果新的证明思路反而一下全通了。"
    ),
    CampusEventPool.turnaround,
    [
      _ReviewedChoice(
        (
          "Write down the minimal conditions that produce the counterexample",
          "把反例的最小构造条件工工整整写下来"
        ),
        {"academic": 2, "tech": 1},
      ),
      _ReviewedChoice(
        (
          "Photograph the gap in the proof, sort out your thoughts, and take a breather",
          "拍张白板留好证明缺口，顺手理清思路再去透透气"
        ),
        {"academic": 1, "energy": 5},
      ),
    ],
  ),
  "ds_missing_data_audit": _ReviewedEvent(
    ("The Missing Values Save the Model", "缺失值反救模型一命"),
    (
      "Before filling in the missing values, you plot the data and uncover group differences the mean was hiding. You nearly missed the most important finding.",
      "填缺失值前顺手画了张分布图，原本藏在均值后面的分组差异一下子全露了出来，差点就错过了最关键的发现。"
    ),
    CampusEventPool.turnaround,
    [
      _ReviewedChoice(
        (
          "Check the pattern by group before choosing an imputation method",
          "按分组看清缺失规律再挑合适的补值法"
        ),
        {"academic": 1, "tech": 2},
      ),
      _ReviewedChoice(
        (
          "Report complete cases only and explain the potential bias",
          "干脆只报完整样本结果，顺手写清偏差来源"
        ),
        {"academic": 1, "energy": 4},
      ),
    ],
  ),
  "design_user_misclick": _ReviewedEvent(
    ("A Misclick Makes the Design Click", "误触点醒交互设计"),
    (
      "In usability testing, a participant taps static instructions three times. The mistake shows your team exactly where the real entry point should be.",
      "可用性测试时，体验者对着一行静态说明文字猛点了三下，虽然闹了个乌龙，却直接点醒了你们真正的交互入口。"
    ),
    CampusEventPool.turnaround,
    [
      _ReviewedChoice(
        (
          "Redraw the interaction around where people actually tap",
          "顺着真实点击习惯把交互流程重画一遍"
        ),
        {"tech": 3, "social": 1},
      ),
      _ReviewedChoice(
        (
          "Save the misclick recording for review and pause the extra features",
          "把误触录屏存好做复盘，先停掉多余新功能"
        ),
        {"tech": 1, "energy": 4},
      ),
    ],
  ),
  "humanities_footnote_trail": _ReviewedEvent(
    ("A Footnote Worth Following", "引人入胜的脚注"),
    (
      "You follow an unassuming footnote from the bottom of a paper and uncover another thread behind the scholarly debate.",
      "顺着论文页底一条不起眼的脚注一路翻过去，居然挖出这场学术争论背后藏着的另一条精彩老线索。"
    ),
    CampusEventPool.turnaround,
    [
      _ReviewedChoice(
        (
          "Trace the footnote back to the earliest primary source",
          "顺藤摸瓜一路追到最早那篇一手文献"
        ),
        {"academic": 2},
      ),
      _ReviewedChoice(
        (
          "Save the lead on a note card and finish this chapter first",
          "把这条线索记进卡片，先专心写完眼前这章"
        ),
        {"academic": 1, "energy": 4},
      ),
    ],
  ),
  "track_night_run": _ReviewedEvent(
    ("A Running Partner After Dark", "夜跑碰上搭子"),
    (
      "You put on headphones for two quiet laps. Two hundred meters in, a familiar runner falls naturally into your pace.",
      "本来只想戴着耳机在操场慢跑两圈散心，刚跑出两百米，旁边就有个熟面孔自然跟上了你的配速。"
    ),
    CampusEventPool.turnaround,
    [
      _ReviewedChoice(
        ("Finish two easy laps at a pace you can talk at", "保持能聊天的舒服配速轻松跑完两圈"),
        {"social": 1, "energy": 7},
      ),
      _ReviewedChoice(
        (
          "Bet your partner you can win a sprint on the last lap",
          "和搭档打赌最后一圈比冲刺"
        ),
        {"social": 2, "energy": 8},
        risk: "energy",
      ),
      _ReviewedChoice(
        ("Slow to a walk, do a lap, and head back", "干脆放慢改成绕场散步一圈就回"),
        {"energy": 6},
      ),
    ],
  ),
  "dayuwan_evening_ride": _ReviewedEvent(
    ("An Evening Ride Around Dayu Bay", "大渔湾兜风骑车"),
    (
      "The sun has just set. A cool breeze comes off the lake and everyone agrees to take one more loop around the bay.",
      "太阳刚落下去，大渔湾的湖风凉得恰到好处，骑到湾边时大伙意犹未尽，一致提议再多绕一小圈。"
    ),
    CampusEventPool.turnaround,
    [
      _ReviewedChoice(
        ("Take another lap along the lit greenway", "沿着亮灯的环湾绿道痛快再骑一圈"),
        {"social": 1, "energy": 8},
      ),
      _ReviewedChoice(
        (
          "Spend ten minutes on the lakeside steps before riding back",
          "在湖边石阶吹十分钟风，刚好返程"
        ),
        {"energy": 7},
      ),
    ],
  ),
  "familymart_professor": _ReviewedEvent(
    ("Running Into Your Professor at FamilyMart", "深夜全家偶遇教授"),
    (
      "At eleven, you turn around with a freshly heated boxed dinner at FamilyMart and catch the eye of your course professor, who came for a hot Americano. You both laugh.",
      "晚上十一点在全家刚热好一份盒饭一转身，正好和来买热美式的任课教授四目相对，俩人都忍不住笑出声。"
    ),
    CampusEventPool.turnaround,
    [
      _ReviewedChoice(
        (
          "Say hello and talk about this week’s classes for a moment",
          "笑着打个招呼，顺口聊两句这周课业"
        ),
        {"academic": 1, "social": 1, "energy": 4},
      ),
      _ReviewedChoice(
        (
          "Keep talking and take a walk around campus together",
          "跟教授越聊越投机，顺路绕着校园散了一圈步"
        ),
        {"academic": 2, "social": 3, "energy": 5},
        risk: "social",
      ),
      _ReviewedChoice(
        (
          "Say a quick hello and take your warm dinner back to the dorm",
          "礼貌问声好，捧着热盒饭赶紧回寝干饭"
        ),
        {"social": 1, "energy": 6},
      ),
    ],
  ),
  "library_tea_room": _ReviewedEvent(
    ("An Unexpected Tea Tasting", "误入茶局"),
    (
      "You only meant to refill your hot water on the third floor. Someone you know pulls you into a tea tasting, and the smell of tea wakes you right up.",
      "原本只是去三楼饮水机接杯热水续命，路过茶室却被朋友一把拉进品茶活动，满屋子茶香瞬间把困意赶跑一半。"
    ),
    CampusEventPool.turnaround,
    [
      _ReviewedChoice(
        (
          "Stay for a round of hot tea, then go back to your work",
          "坐下蹭完一轮热茶，神清气爽回去自习"
        ),
        {"social": 2, "energy": 6},
      ),
      _ReviewedChoice(
        ("Join a blind tasting with your study partner", "和学习搭档凑热闹参加一轮盲品猜茶"),
        {"social": 3, "energy": 8},
        risk: "energy",
      ),
      _ReviewedChoice(
        (
          "Refill your water, politely wave, and get back to your to-do list",
          "接满热水礼貌摆摆手，先回座位清待办"
        ),
        {"academic": 1, "energy": 5},
      ),
    ],
  ),
  "cat_on_keyboard": _ReviewedEvent(
    ("A Cat Takes Over Your Keyboard", "全家门口被校猫踩满键盘"),
    (
      "You’re coding in the afternoon sun on the bench outside FamilyMart. An orange cat strolls onto your lap and marches across your keys, leaving ten lines of mysterious gibberish.",
      "午后坐在全家门口的小长椅上边晒太阳边改代码，一只橘猫大摇大摆跳上腿，顺着你的键盘一路踩过去，屏幕瞬间多出十行神秘乱码。"
    ),
    CampusEventPool.turnaround,
    [
      _ReviewedChoice(
        (
          "Gently lift the cat and hit Ctrl+Z until your code comes back",
          "火速温柔抱开主子，狂按 Ctrl+Z 救回代码"
        ),
        {"tech": 2, "energy": 5},
      ),
      _ReviewedChoice(
        (
          "Laugh, investigate the shortcut it hit, and see what it does",
          "笑出声顺着它踩出的快捷键研究了一下，意外发现个好用功能"
        ),
        {"tech": 3, "energy": 7},
        risk: "energy",
      ),
      _ReviewedChoice(
        (
          "Close the laptop and sit in the sun with the cat",
          "干脆合上电脑，在长椅上陪主子晒会儿太阳"
        ),
        {"social": 1, "energy": 7},
      ),
    ],
  ),
  "dayuwan_radio": _ReviewedEvent(
    ("Is That My Classmate on the Radio?", "电台主播竟是我同学？"),
    (
      "On a late-night campus radio call-in, a familiar voice repeats something you griped about earlier word for word. They sound more like your classmate by the minute, then invite you to come on for ten minutes.",
      "半夜听校园电台连麦，熟悉的声音突然一字不差念出了你白天随口吐槽的一句话，听着越听越像同班同学，对方还笑着邀你顺手客串聊十分钟。"
    ),
    CampusEventPool.turnaround,
    [
      _ReviewedChoice(
        (
          "Take the mic as a guest host and swap campus stories",
          "顺水推舟接过麦，当一回深夜电台客座主播聊起校园趣事"
        ),
        {"tech": 1, "social": 3},
        stream: "started",
      ),
      _ReviewedChoice(
        (
          "Follow the clues in their voice, ask who they are, and trade podcast ideas",
          "顺着声音线索在线追问对方到底是谁，顺便互换播客灵感"
        ),
        {"social": 4, "energy": -2},
        risk: "social",
        stream: "started",
      ),
      _ReviewedChoice(
        (
          "Record the clip with a laugh, then finish the episode on headphones before bed",
          "笑出声顺手录下这段语音，戴着耳机听完这期再去睡"
        ),
        {"social": 1, "energy": 5},
        stream: "listened",
      ),
    ],
  ),
  "local_model_todo": _ReviewedEvent(
    ("An Auto-Synced To-Do", "多出来的一条待办"),
    (
      "You open your to-do app in the morning and find an unfamiliar draft sitting at the top—it looks like a task auto-synced from last night’s late chat with your local assistant, deadline and all.",
      "早上打开待办列表，顶上多了一条半夜自动同步进来的日程——看着像是昨晚跟本地助手聊完研究思路后顺手生成的草稿，连截止时间都替你排好了。"
    ),
    CampusEventPool.turnaround,
    [
      _ReviewedChoice(
        (
          "Check the activity log for the time it appeared",
          "翻开操作日志，查查这条待办半夜几点冒出来的"
        ),
        {"academic": 1, "tech": 2},
      ),
      _ReviewedChoice(
        (
          "Copy the list and investigate how sync added it",
          "复制一份清单做对照，顺藤摸瓜查清同步漏洞"
        ),
        {"tech": 4, "energy": -1},
        risk: "tech",
      ),
      _ReviewedChoice(
        (
          "Delete the stranger’s task and turn off auto-sync",
          "直接删掉陌生待办，顺手关掉自动同步"
        ),
        {"energy": 5},
      ),
    ],
  ),
};

class _ReviewedEvent {
  const _ReviewedEvent(this.title, this.line, this.pool, this.choices);
  final CampusCopy title, line;
  final CampusEventPool pool;
  final List<_ReviewedChoice> choices;
}

class _ReviewedChoice {
  const _ReviewedChoice(this.label, this.effects,
      {this.risk, this.miss = const {}, this.stream});
  final CampusCopy label;
  final Map<String, int> effects, miss;
  final String? risk, stream;
}

const _reviewedRouteAnchors = <String, Set<String>>{
  'ev_sleepless_friday': {'galaxy_railway'},
  'dayuwan_radio': {'galaxy_railway'},
  'esports_boosting': {'galaxy_railway', 'esports'},
  'library_rain_walk': {'galaxy_railway'},
  'lib_security_eleven_pm': {'galaxy_railway'},
  'roommate_late_lamp': {'galaxy_railway'},
  'ev_canteen_gpa_anxiety': {'galaxy_railway'},
  'roommate_game_queue': {'esports'},
  'ai_fake_library': {'advent'},
  'local_model_todo': {'advent'},
  'senior_group_meeting_invite': {'gluttony'},
  'ev_midnight_dm': {'gluttony'},
  'dayuwan_sunset_bike': {'wanderer', 'meeting_you', 'lust'},
  'dayuwan_evening_ride': {'wanderer'},
  'familymart_oden_midnight': {'meeting_you', 'lust'},
};

const _reviewedEventResults = <String, List<CampusCopy>>{
  'mahjong_fourth_seat': [
    (
      'You split some snacks and talk until you’re both ready to call it a night.',
      '两份小食刚好够分，你们吃完聊了一会儿，正好收拾睡觉。'
    ),
    (
      'The room next door joins in. You hit the discount and split the order.',
      '隔壁寝也凑了两份，满减刚好叠上，大家分完一桌夜宵。'
    ),
    (
      'You finish the warm water and turn in before the delivery arrives.',
      '喝完温水你先睡了，外卖送到时已经没听见敲门声。'
    ),
  ],
  'materials_sample_crack': [
    (
      'The photo makes the warped edge clear, and the new settings go into the review.',
      '照片把翘边的位置拍得很清楚，你把调整的参数记进了复盘。'
    ),
    (
      'The new print comes off the bed flat, without the crack along the edge.',
      '第二版从底板上取下来时终于是平的，底边没有再裂。'
    ),
    (
      'You sand and glue the crack just enough to get the model through the demonstration.',
      '砂纸和胶水把裂口修平了，模型赶上了这次展示。'
    ),
  ],
  'film_construction_audio': [
    (
      'Next door quiets down, and you get a clean take while the delivery is still fresh.',
      '隔壁答应安静十分钟，你们趁状态还在录完了干净的一遍。'
    ),
    (
      'The empty classroom is quiet enough to capture the whole voice-over.',
      '空教室够安静，换了地方之后你们把整段旁白重新录了一遍。'
    ),
  ],
  'canteen_last_dumplings': [
    (
      'You split the last serving and both plates wind up full.',
      '最后一份分成两半，配菜打足，两个人都吃上了。'
    ),
    (
      'The server asks the kitchen, and another small batch comes out just before closing.',
      '阿姨帮忙问了后厨，收摊前又端出了最后一小盘。'
    ),
    (
      'The clear soup warms you up on the way out.',
      '换到楼上的热汤面刚出锅，一口清汤下去整个人都暖了。'
    ),
  ],
  'two_crushes_table': [
    (
      'They let out a breath. Neither of you needs to guess why you’ve been saying no anymore.',
      '对方松了口气，说还以为自己做错了什么。你们继续吃饭，终于不用再互相猜。'
    ),
    (
      'You talk until the dishes go cold, and leave knowing how to check in next time.',
      '菜慢慢凉了，你们却把这些周没说出口的话一件件聊开，也约好下次有事直接说。'
    ),
    (
      'They pick up their chopsticks again. The topic moves on, but the question is still there.',
      '对方重新拿起筷子，顺着你换了话题，只是那句没问完的话还悬着。'
    ),
  ],
  'library_rain_walk': [
    (
      'The umbrella barely fits you both. You make it to the dorm turnoff chatting about tomorrow’s lunch.',
      '伞面不大，两个人的外侧肩膀都淋湿了一点，一路聊的却是明天食堂吃什么。'
    ),
    (
      'The voice on the stream keeps you company until you reach the dorm.',
      '直播里的声音一路陪你走到宿舍楼下，雨声也没那么闷了。'
    ),
    ('The hot shower clears a whole evening of fog.', '热水冲下来那一刻，一整晚的脑雾跟着蒸汽散了。'),
  ],
  'ev_ai_neuro_quip': [
    (
      'After a breather, you move two sentences and the second half finally follows the argument.',
      '歇了一会儿再看，你挪了两句话，后半截终于顺着论点接了下去。'
    ),
    (
      'The conclusion comes back quickly. You read it once against the outline before handing it in.',
      '结尾很快就写出来了，你对着提纲读了一遍才交。'
    ),
    (
      'You close the page and pick up the draft the next morning with a clearer head.',
      '网页一关就去洗漱睡觉，第二天再看稿子，哪里不顺一下就看出来了。'
    ),
  ],
  'dayuwan_radio': [
    (
      'You talk for ten minutes about campus, and the host asks you back.',
      '聊满十分钟还没聊完，主播关麦前问你下次还来不来。'
    ),
    (
      'You recognize your classmate before the call ends and trade ideas for the next episode.',
      '挂麦前你认出了同班同学，两人还顺手攒了几个下期能聊的点子。'
    ),
    (
      'You save the clip and leave the show on until the end.',
      '你把那段语音存好，戴着耳机把这期听完才去睡。'
    ),
  ],
};

const _reviewedRiskResults = <String, (CampusCopy, CampusCopy)>{
  'mahjong_fourth_seat': (
    (
      'The next room chips in, but the discount ends before checkout.',
      '隔壁寝凑了单，结账时满减刚好过期了。'
    ),
    (
      'No one can agree on what to get, and the group order falls through.',
      '几个人迟迟没统一想吃什么，最后这单没拼成。'
    ),
  ),
  'materials_sample_crack': (
    (
      'The print holds, though one corner still needs sanding.',
      '第二版没裂，只是还有一个角得磨平。'
    ),
    (
      'The base lifts again, and you save the failed print for the review.',
      '底边又翘了起来，你把失败件留下来做复盘。'
    ),
  ),
  'library_rain_walk': (
    (
      'The stream buffers a few times, but you still hear most of it.',
      '直播卡了几次，走到寝室前还是听完了大半段。'
    ),
    (
      'The signal drops by the library and doesn’t return until you’re back.',
      '走到图书馆门口就断了信号，回寝室才重新连上。'
    ),
  ),
  'two_crushes_table': (
    (
      'You manage to say part of it. They ask if you can finish talking another day.',
      '你说出了一半，对方问能不能找个空一点的晚上接着聊。'
    ),
    (
      'You both get overwhelmed and decide to finish the conversation another day.',
      '说着说着两个人都有点绷不住，只好先约改天再聊。'
    ),
  ),
  'canteen_last_dumplings': (
    (
      'There’s only a spoonful left in the kitchen, but the server adds it to the plate.',
      '后厨只剩一勺，阿姨还是帮你们添到了盘里。'
    ),
    (
      'The kitchen’s closed. You both look for something else to eat.',
      '后厨已经收了，你们只好看看还有什么别的能吃。'
    ),
  ),
};

List<DialogueChoice> _reviewedChoices(
    String id, String actionId, List<DialogueChoice> existing) {
  final review = _finalReviewV3[id];
  if (review == null) return existing;
  final previousIndices = [
    if (review.choices.length == 2 &&
        existing.length == 3 &&
        review.choices.every((choice) => choice.risk == null) &&
        existing[1].isRisky) ...[0, 2] else
      for (var i = 0; i < review.choices.length; i++) i,
  ];
  final results = _reviewedEventResults[id];
  final riskResults = _reviewedRiskResults[id];
  final usedIndices = previousIndices.toSet();
  return [
    for (final (index, reviewed) in review.choices.indexed)
      _applyReviewedChoice(
        id,
        index,
        actionId,
        reviewed,
        existing[previousIndices[index]],
        results?[index],
        riskResults,
      ),
    for (var i = 0; i < existing.length; i++)
      if (!usedIndices.contains(i) && existing[i].requiredMemoryTag != null)
        existing[i],
  ];
}

DialogueChoice _applyReviewedChoice(
  String id,
  int index,
  String actionId,
  _ReviewedChoice reviewed,
  DialogueChoice previous,
  CampusCopy? result,
  (CampusCopy, CampusCopy)? riskResults,
) {
  final json = previous.toJson();
  final stats = {...reviewed.effects}..remove('money');
  final tags = {...previous.storyTags};
  final counters = {...previous.counterDeltas};
  final restorative = (stats['energy'] ?? 0) > 0;
  final noAttribute = const ['academic', 'tech', 'social'].every(
    (stat) => (stats[stat] ?? 0) <= 0,
  );
  final optsOut = RegExp(
    r'摆烂|划走|只当|先睡|早睡|上床|关网页|补觉|断网|放空|不内耗|不碰这单|当白噪音|盖住|一个人|不强求|不排|不赌|不抢|不硬赶',
  ).hasMatch(reviewed.label.$2);
  if (restorative &&
      noAttribute &&
      !optsOut &&
      stats.keys.every((stat) => stat == 'energy') &&
      id != 'canteen_microwave_rewind') {
    stats[switch (actionId) {
      'class' || 'study' => 'academic',
      'research' || 'work' => 'tech',
      _ => 'social',
    }] = 1;
  }

  final stream = reviewed.stream ??
      switch ((id, index)) {
        ('esports_boosting', 1) => 'started',
        ('library_rain_walk', 1) => 'listened',
        _ => null,
      };
  if (stream != null) {
    tags.add(
        stream == 'started' ? 'mem:started_stream' : 'mem:listened_stream');
    counters['galaxyCount'] = 1;
    for (final entry in {
      'riskSuccessCounterDeltas': previous.riskSuccessCounterDeltas,
      'riskNearCounterDeltas': previous.riskNearCounterDeltas,
      'riskMissCounterDeltas': previous.riskMissCounterDeltas,
    }.entries) {
      json[entry.key] = {...entry.value}..remove('galaxyCount');
    }
  }
  switch ((id, index)) {
    case ('roommate_game_queue', 0) ||
          ('esports_boosting', 0) ||
          ('esports_boosting', 1):
      counters['esportsCount'] = 1;
    case ('ai_fake_library', 0) || ('local_model_todo', 1):
      counters['adventCount'] = 1;
    case ('ev_midnight_dm', 0):
      counters['imitationCount'] = 1;
    case ('dayuwan_sunset_bike', 0) ||
          ('dayuwan_sunset_bike', 1) ||
          ('dayuwan_evening_ride', 0):
      counters['wandererCount'] = 1;
    default:
      break;
  }
  if (id == 'mahjong_fourth_seat') {
    json
      ..['choiceId'] = switch (index) {
        0 => 'extra_safe:$id',
        1 => 'extra_risk:$id',
        _ => 'extra_rest:$id',
      }
      ..remove('advanceIfRouteId')
      ..remove('riskIfRouteId')
      ..remove('isIfHook')
      ..remove('requiredItemId');
  }
  if (id == 'library_rain_walk' && index == 1) {
    json
      ..remove('requiredContactId')
      ..remove('riskSupportNodeId')
      ..remove('contactDelta');
  }
  if (result != null) {
    json
      ..['resultTextEn'] = result.$1
      ..['resultTextZh'] = result.$2;
  }
  if (reviewed.risk != null && riskResults != null) {
    json
      ..['riskNearTextEn'] = riskResults.$1.$1
      ..['riskNearTextZh'] = riskResults.$1.$2
      ..['riskMissTextEn'] = riskResults.$2.$1
      ..['riskMissTextZh'] = riskResults.$2.$2;
  }

  if (reviewed.risk != null || previous.isRisky) {
    final posKeys = [
      for (final k in const ['academic', 'tech', 'social'])
        if ((stats[k] ?? 0) > 0) k,
    ];
    final posSum = posKeys.fold<int>(0, (s, k) => s + (stats[k] ?? 0));
    if (posKeys.isNotEmpty && posSum <= 5) {
      final primary = posKeys.first;
      final v = stats[primary] ?? 0;
      stats[primary] = v + (posSum <= 4 ? 2 : 1);
    }
  }

  return DialogueChoice.fromJson(json
    ..['labelEn'] = reviewed.label.$1
    ..['labelZh'] = reviewed.label.$2
    ..['statDeltas'] = stats
    ..['moneyDelta'] = reviewed.effects['money'] ?? 0
    ..['energyRecovery'] = 0
    ..['fixedEffects'] = true
    ..['riskStat'] = reviewed.risk
    ..['riskMissDeltas'] = reviewed.miss
    ..['storyTags'] = tags.toList()
    ..['counterDeltas'] = counters);
}
