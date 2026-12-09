import '../models/campus_content_tag.dart';
import '../models/campus_dialogue.dart';
import 'campus_balance_config.dart';
import 'campus_copy_config.dart';

String? campusRoutineContactId(String actionId) => switch (actionId) {
      'dormCoop' => 'roommate',
      'gcc' => 'study_partner',
      'lab' || 'offlineDemo' => 'rival',
      'peerMeal' => 'roommate',
      'dateMeet' => 'crush',
      'expo' ||
      'fair' ||
      'hackTeam' ||
      'clubMusical' ||
      'photoCrit' ||
      'fridayRun' ||
      'bayBoardGame' =>
        'mentor_club',
      'officeMap' => 'professor:@active',
      _ => null,
    };

String _routineMood(String id, String category) => switch (id) {
      'dateMeet' => 'shy',
      'hackTeam' || 'fridayRun' || 'bayBoardGame' => 'competitive',
      'lab' || 'offlineDemo' || 'officeMap' || 'gcc' => 'quiet',
      _ when category == 'academic' => 'quiet',
      _ => 'warm',
    };

DialogueScene _authoredActivity(String id, List<DialogueChoice> choices) {
  final structured = CampusRoutineCopyCatalog.byId[id];
  if (structured == null) {
    throw StateError(
      'Missing authored routine copy for "$id" in CampusRoutineCopyCatalog. '
      'Silent fallback copy is disabled.',
    );
  }
  return DialogueScene(
    sceneId: 'regular:$id',
    contactId: campusRoutineContactId(id),
    speakerNameZh: structured.speakerZh,
    speakerNameEn: structured.speakerEn,
    expressionTag: _routineMood(id, structured.category),
    linesZh: [structured.setupZh, structured.promptZh],
    linesEn: [structured.setupEn, structured.promptEn],
    choices: choices,
  );
}

DialogueScene? campusRegularDialogueScene(String actionId) {
  if (actionId == 'lab' || actionId == 'offlineDemo') {
    return _authoredActivity(actionId, [
      DialogueChoice(
        choiceId: 'cluster_ablation:$actionId',
        fixedEffects: true,
        labelZh: '提交脚本跑消融对照',
        labelEn: 'Submit the ablation jobs',
        statDeltas: const {'energy': -2, 'tech': 3},
        counterDeltas:
            actionId == 'offlineDemo' ? const {'adventCount': 1} : const {},
        resultTextZh: '你等到第一组对照跑完，把各组配置和曲线记进了实验笔记。',
        resultTextEn:
            'You wait for the first comparison to finish and record the settings and curves.',
      ),
      DialogueChoice(
        choiceId: 'cluster_archive:$actionId',
        fixedEffects: true,
        labelZh: '用 scp 拉回日志并归档',
        labelEn: 'Pull and archive the logs with scp',
        statDeltas: const {'energy': -1, 'tech': 2},
        resultTextZh: '你把上一轮日志整理到实验目录，给结果文件补上了对应的参数。',
        resultTextEn:
            'You organize the previous logs and file the matching settings with the results.',
      ),
    ]);
  }
  if (actionId == 'noodlePickup') {
    return _authoredActivity(actionId, [
      DialogueChoice(
        choiceId: 'finish_meal:noodlePickup',
        fixedEffects: true,
        labelZh: '趁热把这顿饭安心吃完',
        labelEn: 'Take your time and finish the meal while it’s hot',
        resultTextZh: '你吃完热饭又喝了两口汤，起身时精神好多了',
        resultTextEn:
            'You finish the hot meal and sip your soup. You feel better when you get up.',
      ),
      DialogueChoice(
        choiceId: 'order_milk_tea:noodlePickup',
        fixedEffects: true,
        labelZh: '饭后顺路去校内奶茶店点一杯奶茶',
        labelEn: 'Stop at the campus milk tea shop after lunch',
        moneyDelta: -CampusBalanceConfig.eventSmallSpend,
        statDeltas: {'social': 1},
        resultTextZh: '你排队点好奶茶，等叫号时正好和同班同学聊了聊下午的安排。',
        resultTextEn:
            'You order a milk tea and catch up with a classmate while you wait for your number.',
      ),
    ]);
  }
  if (actionId == 'campusBreakfast') {
    return _authoredActivity(actionId, [
      DialogueChoice(
        choiceId: 'eat:campusBreakfast',
        labelZh: '坐下来吃完热包子',
        labelEn: 'Sit down and finish the hot buns',
        resultTextZh: '趁热啃完两个肉包再喝完豆浆，踩着上课铃前几分钟稳稳进了教室。',
        resultTextEn:
            'You finish the hot buns and warm soy milk, walking into class a few minutes before the bell.',
      ),
      DialogueChoice(
        choiceId: 'buy_coffee:campusBreakfast',
        fixedEffects: true,
        labelZh: '早饭买一杯冰美式提神',
        labelEn: 'Buy an iced Americano with breakfast',
        moneyDelta: -CampusBalanceConfig.eventTinySpend,
        grantItemId: 'iced_americano',
        resultTextZh: '你在柜台取到冰美式，带着咖啡赶上了早八',
        resultTextEn:
            'You pick up your iced Americano and make it to your 8 a.m. class.',
      ),
    ]);
  }
  if (actionId == 'expo') {
    return _authoredActivity(actionId, [
      DialogueChoice(
        choiceId: 'volunteer:expo',
        fixedEffects: true,
        labelZh: '义务帮摊位招新',
        labelEn: 'Volunteer at the recruitment table',
        statDeltas: {'energy': -2, 'social': 2},
        resultTextZh: '你发了一轮日程表，还认识了几个想来参加排练的同学',
        resultTextEn:
            'You hand out schedules and meet a few students who want to come to rehearsal.',
      ),
      DialogueChoice(
        choiceId: 'browse:expo',
        fixedEffects: true,
        labelZh: '拿张活动日程随便逛逛',
        labelEn: 'Pick up a schedule and wander around',
        statDeltas: {'energy': -1, 'social': 1},
        energyRecovery: 1,
        resultTextZh: '你边逛边听了一会儿排练，临走前跟隔壁摊位的同学交换了联系方式。',
        resultTextEn:
            'You listen to a bit of rehearsal as you browse and swap contact details with a student at the next table.',
      ),
    ]);
  }
  if (actionId == 'hackTeam') {
    return _authoredActivity(actionId, [
      DialogueChoice(
        choiceId: 'code_module:hackTeam',
        fixedEffects: true,
        labelZh: '上手一起写核心功能模块',
        labelEn: 'Code a core prototype module together',
        statDeltas: {'tech': 2, 'social': 1},
        resultTextZh: '你和队友把关键接口联调跑通，大家在白板前击了个掌',
        resultTextEn:
            'You and a teammate get the core module running end-to-end and trade high-fives.',
      ),
      DialogueChoice(
        choiceId: 'pitch_docs:hackTeam',
        fixedEffects: true,
        labelZh: '帮忙整理 Demo 展示与分工',
        labelEn: 'Organize the demo pitch and team tasks',
        statDeltas: {'social': 2, 'academic': 1},
        resultTextZh: '展示逻辑理顺了不少，大家还顺便互加了 GitHub 和好友。',
        resultTextEn:
            'The pitch flows much more cleanly, and you swap contacts with new teammates.',
      ),
    ]);
  }
  if (actionId == 'clubMusical') {
    return _authoredActivity(actionId, [
      DialogueChoice(
        choiceId: 'rehearse_stage:clubMusical',
        fixedEffects: true,
        labelZh: '上台跟着大家合练一段',
        labelEn: 'Join the onstage rehearsal run',
        statDeltas: {'social': 2, 'energy': 2},
        resultTextZh: '音乐响起那一刻彻底放松下来，台下社员们跟着节拍鼓掌',
        resultTextEn:
            'Once the music starts, all the week’s stress melts away as clubmates clap along.',
      ),
      DialogueChoice(
        choiceId: 'backstage_crew:clubMusical',
        fixedEffects: true,
        labelZh: '在后台帮忙调音控光',
        labelEn: 'Help run sound and lighting backstage',
        statDeltas: {'social': 2, 'tech': 1},
        resultTextZh: '你把灯光切换点记在台本上，和后台搭档配合得相当默契',
        resultTextEn:
            'You mark the lighting cues cleanly and click right away with the backstage crew.',
      ),
    ]);
  }
  if (actionId == 'photoCrit') {
    return _authoredActivity(actionId, [
      DialogueChoice(
        choiceId: 'share_critique:photoCrit',
        fixedEffects: true,
        labelZh: '分享样片交流构图与调色',
        labelEn: 'Share shots and swap editing tips',
        statDeltas: {'social': 2, 'academic': 1},
        resultTextZh: '大家点评了你抓拍的湖面倒影，还学到两招实用调色思路',
        resultTextEn:
            'Everyone likes your lakeside reflection shot, and you pick up two handy color-grading tricks.',
      ),
      DialogueChoice(
        choiceId: 'sunset_walk:photoCrit',
        fixedEffects: true,
        labelZh: '趁日落前再沿湖补拍几张',
        labelEn: 'Catch one last golden-hour walk by the lake',
        statDeltas: {'energy': 3, 'social': 1},
        resultTextZh: '趁着夕阳收了满满一卷好片，吹完湖风心情轻松了不少',
        resultTextEn:
            'You capture a great set of golden-hour photos and feel refreshed by the breeze.',
      ),
    ]);
  }
  if (actionId == 'fridayRun') {
    return _authoredActivity(actionId, [
      DialogueChoice(
        choiceId: 'bay_jog:fridayRun',
        fixedEffects: true,
        labelZh: '跟大部队沿大渔湾跑五公里',
        labelEn: 'Join the 5K jog around Dayu Bay',
        statDeltas: {'energy': 4, 'social': 1},
        resultTextZh: '出了一身透汗，吹着晚风拉伸完感觉脑子清醒多了',
        resultTextEn:
            'A good sweat and cool evening stretches leave your head clear and energized.',
      ),
      DialogueChoice(
        choiceId: 'gym_badminton:fridayRun',
        fixedEffects: true,
        labelZh: '去体育馆打两局轻松羽毛球',
        labelEn: 'Play a relaxed badminton match indoors',
        statDeltas: {'social': 2, 'energy': 2},
        resultTextZh: '双打打得有来有回，笑声不断，顺便约了下次一起打球',
        resultTextEn:
            'The doubles rally is full of laughs, and you plan another match next week.',
      ),
    ]);
  }
  if (actionId == 'bayBoardGame') {
    return _authoredActivity(actionId, [
      DialogueChoice(
        choiceId: 'tabletop_round:bayBoardGame',
        fixedEffects: true,
        labelZh: '入座来一局策略桌游',
        labelEn: 'Join the strategy tabletop game',
        statDeltas: {'social': 2, 'energy': 2},
        resultTextZh: '一局反转不断，大家复盘到活动室快关门才意犹未尽地散场。',
        resultTextEn:
            'The game stays tense until the last turn, and everyone swaps stories afterward.',
      ),
      DialogueChoice(
        choiceId: 'mock_debate:bayBoardGame',
        fixedEffects: true,
        labelZh: '加入旁边的模拟辩论热场',
        labelEn: 'Jump into the mock debate table',
        statDeltas: {'academic': 1, 'social': 2},
        resultTextZh: '几轮交锋逻辑越辩越清，表达和临场反应都练到了',
        resultTextEn:
            'Several sharp rounds sharpen both your arguments and quick thinking.',
      ),
    ]);
  }
  if (actionId == 'officeMap') {
    return _authoredActivity(actionId, [
      DialogueChoice(
        choiceId: 'ask_problem:officeMap',
        fixedEffects: true,
        labelZh: '请教本周最卡壳的推导题',
        labelEn: 'Walk through this week’s toughest problem',
        statDeltas: {'academic': 2, 'social': 1},
        resultTextZh: '教授在白板上两步就点透了关键思路，你把要点仔细记了下来。',
        resultTextEn:
            'Two quick steps on the whiteboard unlock the whole problem, and you note every detail.',
      ),
      DialogueChoice(
        choiceId: 'ask_research:officeMap',
        fixedEffects: true,
        labelZh: '聊聊延伸阅读与科研方向',
        labelEn: 'Ask about research directions and readings',
        statDeltas: {'tech': 1, 'social': 2},
        resultTextZh: '教授给你推了两篇入门论文，还说下周有想法随时再来聊',
        resultTextEn:
            'The professor recommends two starter papers and invites you back next week.',
      ),
    ]);
  }
  if (actionId == 'dormCoop' || actionId == 'travel') {
    final game = actionId == 'dormCoop';
    return _authoredActivity(actionId, [
      DialogueChoice(
        choiceId: 'join:$actionId',
        labelZh: game ? '和室友组队' : '买票出发',
        labelEn: game ? 'Join your roommate' : 'Buy a ticket and go',
        moneyDelta: game ? 0 : -CampusBalanceConfig.eventMediumSpend,
        statDeltas: const {'social': 2},
        counterDeltas:
            game ? const {'gameCount': 1} : const {'wandererCount': 1},
        resultTextZh: game
            ? '你们配合着把最后一波团战打赢，室友摘下耳机拍桌笑了一声，顺口约好周末再开一局。'
            : '你坐到终点站下车，顺着陌生街区慢悠悠走了一圈，在路边小店买了杯热饮才返程。',
        resultTextEn: game
            ? 'You pull off the final team fight together; your roommate laughs, pulls off their headset, and calls dibs on a rematch this weekend.'
            : 'You ride to the last stop, wander through an unfamiliar neighborhood, and grab a warm drink before heading back.',
      ),
      DialogueChoice(
        choiceId: 'stay:$actionId',
        labelZh: game ? '在旁边看一局' : '留在校园里走走',
        labelEn: game ? 'Watch one match' : 'Take a walk on campus',
        statDeltas: const {'energy': 2},
        resultTextZh: game
            ? '你搬过凳子在旁边给室友报点看了一局，一边看一边把桌上剩的半包薯片吃完了。'
            : '你沿着湖边步道慢慢绕回宿舍楼下，吹了会儿晚风，脑子清醒了不少。',
        resultTextEn: game
            ? 'You pull up a chair to call out plays for a match and split the rest of the chips on the desk.'
            : 'You take the slow lakeside loop back to your dorm and let the evening breeze clear your head.',
      ),
    ]);
  }
  if (actionId == 'peerInvite') {
    return _authoredActivity(actionId, [
      DialogueChoice(
        choiceId: 'swap_contacts:peerInvite',
        fixedEffects: true,
        labelZh: '交换联系方式，约一次同组自习',
        labelEn: 'Swap contacts and plan a study session',
        statDeltas: {'social': 2, 'academic': 1},
        resultTextZh: '你们互相加了好友，把下周的复习时间敲定了',
        resultTextEn:
            'You trade contact details and pencil in a study session for next week.',
      ),
      DialogueChoice(
        choiceId: 'coffee_chat:peerInvite',
        fixedEffects: true,
        labelZh: '买杯咖啡，顺便多聊半小时',
        labelEn: 'Grab coffee and stay to chat for half an hour',
        moneyDelta: -CampusBalanceConfig.snackMealPrice,
        statDeltas: {'social': 3, 'energy': 2},
        resultTextZh: '一杯咖啡聊完，从选课聊到社团，彼此一下熟络了不少',
        resultTextEn:
            'Over coffee, the talk moves from courses to clubs and you click right away.',
      ),
    ]);
  }
  if (actionId == 'peerMeal') {
    return _authoredActivity(actionId, [
      DialogueChoice(
        choiceId: 'accept_drink:peerMeal',
        labelZh: '收下饮料，说声谢谢',
        labelEn: 'Take the drink and say thanks',
        grantItemId: 'energy_drink',
        resultTextZh: '你笑着接过饮料塞进书包，顺口跟对方约好下回换你请客',
        resultTextEn:
            'You smile, tuck the drink into your bag, and promise the next round is on you.',
      ),
      DialogueChoice(
        choiceId: 'catch_up:peerMeal',
        labelZh: '把饮料留给对方，再聊一会儿',
        labelEn: 'Let them keep it and stay to chat',
        statDeltas: {'social': 2},
        resultTextZh: '你们在 CCTW 门口吐槽完这周的作业量，聊到快上课才各自挥手回教学楼。',
        resultTextEn:
            'You trade stories about this week’s workload outside CCTW until it is nearly time for class.',
      ),
    ]);
  }
  if (actionId == 'fair') {
    return _authoredActivity(actionId, [
      DialogueChoice(
        choiceId: 'check_till:fair',
        labelZh: '多留一会儿把收尾做完，补登工时',
        labelEn: 'Stay a bit longer to wrap up and log extra hours',
        moneyDelta: CampusBalanceConfig.eventSmallEarn,
        resultTextZh: '材料全部归档完毕，负责人把这段额外工时一起记进了工资单。',
        resultTextEn:
            'Everything is filed away, and the coordinator adds the extra time to your timesheet.',
      ),
      DialogueChoice(
        choiceId: 'pack_up:fair',
        labelZh: '按点登记工时，和接班同学交接',
        labelEn: 'Log your shift and hand over on time',
        statDeltas: {'social': 2},
        resultTextZh: '你登记好工时，把待办交接给下一班同学，顺便聊了两句',
        resultTextEn:
            'You log your hours, hand over the checklist, and chat briefly with the next worker.',
      ),
    ]);
  }
  if (actionId == 'gcc') {
    return _authoredActivity(actionId, [
      DialogueChoice(
        choiceId: 'regular_focus:gcc',
        labelZh: '加做两道练习题',
        labelEn: 'Do the extra practice problems',
        statDeltas: {'academic': 1},
        resultTextZh: '两道选做题都做完了，思路顺了不少',
        resultTextEn: 'You finish both extra problems and feel much clearer on the topic.',
      ),
      DialogueChoice(
        choiceId: 'regular_chat:gcc',
        labelZh: '和同学对一下作业答案',
        labelEn: 'Compare homework answers with a classmate',
        statDeltas: {'social': 1},
        resultTextZh: '你们对了一遍答案，及时找出了一个算错的地方',
        resultTextEn: 'You compare answers and catch an arithmetic slip right away.',
      ),
    ]);
  }
  if (actionId == 'baySunset') {
    return _authoredActivity(actionId, [
      DialogueChoice(
        choiceId: 'photo_cat:baySunset',
        labelZh: '举起相机给黑猫和湖面拍几张',
        labelEn: 'Take a few photos of the black cat and the water',
        statDeltas: {'energy': 5},
        resultTextZh: '快门按下时黑猫刚好歪了下头，拍出来特别出片，心情也好多了。',
        resultTextEn:
            'The black cat tilts its head right as the shutter clicks. You walk back feeling much lighter.',
      ),
      DialogueChoice(
        choiceId: 'walk_bay:baySunset',
        labelZh: '沿着水边木栈道多走一圈吹吹风',
        labelEn: 'Walk another loop along the boardwalk in the breeze',
        statDeltas: {'energy': 7},
        riskStat: 'energy',
        riskBaseChance: .68,
        resultTextZh: '一路吹着湖风彻底放空了脑子，攒了几天的紧绷感散了一大半。',
        resultTextEn:
            'The lakeside breeze clears your head and shakes off days of tension.',
        riskNearTextZh: '走到一半起了点小风，不过站着看会儿水色也挺舒坦',
        riskNearTextEn:
            'The wind picks up halfway, though pausing by the water still feels nice.',
        riskMissTextZh: '水边风有点凉，走了半圈就先往回撤了',
        riskMissTextEn:
            'The breeze turns chilly, so you head back after half a loop.',
      ),
      DialogueChoice(
        choiceId: 'share_bay_photo:baySunset',
        labelZh: '把刚拍的晚霞和黑猫发到群里分享',
        labelEn: 'Share the sunset and black cat photos in the group chat',
        requiredStats: {'social': 55},
        statDeltas: {'social': 3, 'energy': 3},
        resultTextZh: '群里立马冒出一排“好可爱”，还有同学问周末要不要一起去大渔湾转转。',
        resultTextEn:
            'The group chat lights up right away, and a few classmates suggest going together this weekend.',
      ),
    ]);
  }
  if (actionId == 'dateMeet') {
    return _authoredActivity(actionId, [
      DialogueChoice(
        choiceId: 'date_catch_up:dateMeet',
        labelZh: '聊聊这周过得怎么样',
        labelEn: 'Catch up on the past week',
        statDeltas: {'social': 1},
        resultTextZh: '你们端着热饮从大渔湾一路聊回校门，快到门禁点才笑着各自回宿舍。',
        resultTextEn:
            'You walk back from Dayu Bay with warm drinks, talking all the way until the gates are nearly closing.',
      ),
      DialogueChoice(
        choiceId: 'date_ask:dateMeet',
        tags: const {CampusContentTag.romanticDate},
        labelZh: '约对方下周单独出来',
        labelEn: 'Ask them out next week',
        statDeltas: {'social': 2},
        riskStat: 'social',
        riskBaseChance: .52,
        riskSuccessStoryTags: ['mem:romantic_choice'],
        resultTextZh: '对方眼睛亮了一下，当场翻出手机和你敲定了下周六傍晚在湖边碰面。',
        resultTextEn:
            'Their eyes light up as they pull out their phone and lock in Saturday evening by the lake.',
        riskNearTextZh: '对方笑着说下周还有场 presentation 要排，等定下空档就第一时间发你消息。',
        riskNearTextEn:
            'They smile and mention a presentation next week, promising to text as soon as their slot opens up.',
        riskMissTextZh: '对方顿了一下，笑着说最近作业太赶想先顾着上课，不过平时一起吃个饭还是随时叫我。',
        riskMissTextEn:
            'They pause with a polite smile, saying they want to focus on classes for now though casual meals are always welcome.',
      ),
    ]);
  }
  if (actionId == 'lessonOffline') {
    return _authoredActivity(actionId, [
      DialogueChoice(
        choiceId: 'offline_slides:lessonOffline',
        labelZh: '按本地课件自己顺一遍',
        labelEn: 'Work through the local slides yourself',
        statDeltas: {'academic': 1},
        resultTextZh: '自己推通了一遍，印象比照着听还深',
        resultTextEn: 'Working through it yourself makes the material stick.',
      ),
      DialogueChoice(
        choiceId: 'offline_notes:lessonOffline',
        labelZh: '先把卡点记下来，回头问同学',
        labelEn: 'Note the blocker and ask a classmate later',
        statDeltas: {'social': 1},
        resultTextZh: '记清问题再发消息，很快拿到了对得上的笔记',
        resultTextEn: 'You send the specific question and get matching notes back.',
      ),
    ]);
  }
  if (actionId == 'rest') {
    return _authoredActivity(actionId, [
      DialogueChoice(
        choiceId: 'rest_sleep:rest',
        fixedEffects: true,
        labelZh: '洗个热水澡直接早睡',
        labelEn: 'Take a hot shower and turn in early',
        statDeltas: {'energy': 8},
        resultTextZh: '洗完热水澡钻进被窝，关灯没几分钟就睡沉了，一觉睡到天亮。',
        resultTextEn:
            'After a hot shower, you fall fast asleep minutes after lights out and wake up well rested.',
      ),
      DialogueChoice(
        choiceId: 'rest_plan:rest',
        labelZh: '把下周待办和笔记理完再睡',
        labelEn: 'Organize notes and next week’s checklist',
        statDeltas: {'academic': 2},
        resultTextZh: '把下周的 deadline 和课堂笔记逐条排进日程表，明天先做什么一眼清楚',
        resultTextEn:
            'With next week’s deadlines and lecture notes sorted into your schedule, you head to sleep with a clear mind.',
      ),
      DialogueChoice(
        choiceId: 'rest_chat:rest',
        labelZh: '和室友或朋友聊会儿天再睡',
        labelEn: 'Chat with friends or roommates before bed',
        statDeltas: {'social': 2},
        resultTextZh: '熄灯前和室友互相吐槽这周的离谱小事，笑着笑着一整周的紧绷都散开了。',
        resultTextEn:
            'Trading funny stories from the week with your roommate before lights out melts the tension away.',
      ),
      DialogueChoice(
        choiceId: 'rest_gig:rest',
        labelZh: '接个小单整理点外快再睡',
        labelEn: 'Wrap up a quick side gig before bed',
        moneyDelta: CampusBalanceConfig.eventMediumEarn,
        resultTextZh: '花半小时把一份排版小活收尾发出去，对方爽快结了账，下周饭钱又宽裕了一点。',
        resultTextEn:
            'You finish a quick formatting gig in half an hour and pocket some extra cash for next week.',
      ),
    ]);
  }
  return null;
}
