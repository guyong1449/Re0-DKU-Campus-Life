import '../models/campus_dialogue.dart';

typedef CampusDialogueCopy = ({
  String category,
  String speakerZh,
  String speakerEn,
  String lineZh,
  String lineEn,
});

const campusDialogueTaskIdsByCategory = <String, List<String>>{
  'academic': [
    'gcc',
    'peer',
    'libraryCheckNotes',
    'swapNotes',
    'courseShowcase',
    'srsPoster',
    'algoRelay',
    'makeupReview',
    'lessonOffline',
    'majorMixer',
  ],
  'research': [
    'lab',
    'data',
    'baseline',
    'officeMap',
    'demoProjection',
    'hackSprint',
    'cloudHold',
    'posterBlank',
  ],
  'social': [
    'dateMeet',
    'peerMeal',
    'peerInvite',
    'outing',
    'baySunset',
    'shareTable',
    'gradPhoto',
    'cafe',
    'fair',
    'expo',
  ],
  'life': [
    'dormCoop',
    'studyRoomCoop',
    'noodlePickup',
    'tieredShorts',
    'rain',
    'travel',
    'shanghaiDay',
    'hangzhouDay',
    'wuhanVisit',
    'filmScoreRoom',
    'takeout',
    'ac',
  ],
};

const campusDialogueCopies = <String, CampusDialogueCopy>{
  'gcc': (
    category: 'academic',
    speakerZh: '共享文档里的队友',
    speakerEn: 'Teammate in the shared doc',
    lineZh: '共享文档冷场十分钟，光标们总算同时开始蹦字了。',
    lineEn:
        'The shared document stayed blank for ten minutes. At last, every cursor starts moving.',
  ),
  'peer': (
    category: 'academic',
    speakerZh: '同桌',
    speakerEn: 'Classmate',
    lineZh: '他把草稿推过来，页边写着三个大大的“这里不懂”。',
    lineEn:
        'They slide over a draft with three enormous “I don’t get this” notes in the margin.',
  ),
  'libraryCheckNotes': (
    category: 'academic',
    speakerZh: '图书馆搭子',
    speakerEn: 'Library partner',
    lineZh: '闭馆音乐响了，彼此的笔记还差最后一页没有对完。',
    lineEn:
        'The closing music starts while one last page of notes still needs comparing.',
  ),
  'swapNotes': (
    category: 'academic',
    speakerZh: '隔壁座位的同学',
    speakerEn: 'Student in the next seat',
    lineZh: '两本笔记拼在一起，刚好补上了彼此走神的十分钟。',
    lineEn:
        'Put together, the two notebooks perfectly cover the ten minutes each of you zoned out.',
  ),
  'courseShowcase': (
    category: 'academic',
    speakerZh: '展示搭档',
    speakerEn: 'Showcase partner',
    lineZh: '翻页笔忽然没电，台下却正等着最关键的那张图。',
    lineEn:
        'The clicker dies just as the audience waits for the most important slide.',
  ),
  'srsPoster': (
    category: 'academic',
    speakerZh: '海报前的老师',
    speakerEn: 'Faculty at the poster',
    lineZh: '老师盯着误差条停了两秒，问的问题比海报标题还短。',
    lineEn:
        'The professor studies the error bars for two seconds, then asks a question shorter than the title.',
  ),
  'algoRelay': (
    category: 'academic',
    speakerZh: '接力赛队友',
    speakerEn: 'Relay teammate',
    lineZh: '最后一组样例又红了，倒计时只剩一杯冰美式的时间。',
    lineEn:
        'The final sample turns red again, with only one iced Americano’s worth of time left.',
  ),
  'makeupReview': (
    category: 'academic',
    speakerZh: '助教',
    speakerEn: 'Teaching assistant',
    lineZh: '补交窗口还亮着，你的文件名已经进化到了 final_final_3。',
    lineEn:
        'The late-submission portal is still open, and the file is already named final_final_3.',
  ),
  'lessonOffline': (
    category: 'academic',
    speakerZh: '离线课程页面',
    speakerEn: 'Offline course page',
    lineZh: '校园网精准断在最关键的一句，屏幕卡成老师半张嘴的表情包。',
    lineEn:
        'Campus Wi-Fi drops on the key sentence, leaving half the lecturer’s face in the cache.',
  ),
  'majorMixer': (
    category: 'academic',
    speakerZh: '旁专业的同学',
    speakerEn: 'Student from another major',
    lineZh: '聊到第三门课时，你们才发现彼此的 DDL 居然能拼成一周。',
    lineEn:
        'By the third course, you realize your deadlines fit together into one impossible week.',
  ),
  'lab': (
    category: 'research',
    speakerZh: '实验室搭档',
    speakerEn: 'Lab partner',
    lineZh: '训练进度卡在 99%，主机风扇嗡嗡转得比谁都有信心。',
    lineEn:
        'The training log freezes at 99%, while the fans sound more confident than anyone here.',
  ),
  'data': (
    category: 'research',
    speakerZh: '数据文件',
    speakerEn: 'The dataset',
    lineZh: '缺失值不是随机的，像有人故意从表格里挖走一块。',
    lineEn:
        'The missing values are not random. It feels as if someone deliberately cut a hole in the table.',
  ),
  'baseline': (
    category: 'research',
    speakerZh: '研究搭档',
    speakerEn: 'Research partner',
    lineZh: '随便跑了十分钟的基线，居然比你调了两晚的模型还高两分。',
    lineEn:
        'The ten-minute baseline beats the model you tuned for two nights by two points.',
  ),
  'officeMap': (
    category: 'research',
    speakerZh: '办公室门口',
    speakerEn: 'Outside the faculty office',
    lineZh: '你在门牌之间绕了两圈，准备好的问题也跟着重排了一遍。',
    lineEn:
        'After two laps among the office signs, your carefully prepared questions have reordered themselves.',
  ),
  'demoProjection': (
    category: 'research',
    speakerZh: '大屏上的光标',
    speakerEn: 'Cursor on the big screen',
    lineZh: '你没有碰鼠标，光标却自己圈出了最不该被看见的误差。',
    lineEn:
        'You never touch the mouse, yet the cursor circles the one error nobody should have seen.',
  ),
  'hackSprint': (
    category: 'research',
    speakerZh: '通宵队友',
    speakerEn: 'Hackathon teammate',
    lineZh: '凌晨三点，大家开始用表情包给每一次成功构建计数。',
    lineEn:
        'At three in the morning, the team starts counting successful builds with reaction memes.',
  ),
  'cloudHold': (
    category: 'research',
    speakerZh: '云端队列',
    speakerEn: 'Cloud queue',
    lineZh: 'GPU 队列一动不动，扣费账单倒是很准时地跳了一格。',
    lineEn: 'The GPU queue stalls again, but the bill advances right on time.',
  ),
  'posterBlank': (
    category: 'research',
    speakerZh: '空白海报',
    speakerEn: 'Blank poster',
    lineZh: '标题框闪着输入光标，离打印店关门只剩四十分钟。',
    lineEn:
        'The title box keeps blinking with forty minutes left before the print shop closes.',
  ),
  'dateMeet': (
    category: 'social',
    speakerZh: '约好见面的人',
    speakerEn: 'The person you came to meet',
    lineZh: '对方比约定早到五分钟，手里还拿着你提过的那杯饮料。',
    lineEn:
        'They arrive five minutes early, holding the drink you once mentioned.',
  ),
  'peerMeal': (
    category: 'social',
    speakerZh: '饭搭子',
    speakerEn: 'Dinner buddy',
    lineZh: '小丸子刚端上桌，对方顺手就把最后一颗夹到了你碗里。',
    lineEn:
        'The takoyaki has barely arrived when they slide the last piece toward you.',
  ),
  'peerInvite': (
    category: 'social',
    speakerZh: '新消息',
    speakerEn: 'New message',
    lineZh: '“周六有空吗”停在聊天框里，后面跟着一只装作随意的猫。',
    lineEn:
        '“Free Saturday?” sits in the chat, followed by a cat sticker pretending to be casual.',
  ),
  'outing': (
    category: 'social',
    speakerZh: '同行的人',
    speakerEn: 'Your companion',
    lineZh: '回程车快到了，你们都故意把最后一个话题说得很慢。',
    lineEn:
        'The ride home is almost here, and both of you deliberately slow down the final topic.',
  ),
  'baySunset': (
    category: 'social',
    speakerZh: '大渔湾晚风',
    speakerEn: 'Dayu Bay evening breeze',
    lineZh: '晚风把头发吹乱，刚才没说出口的话反而变得更清楚。',
    lineEn:
        'The wind tangles your hair and somehow makes the unsaid words clearer.',
  ),
  'shareTable': (
    category: 'social',
    speakerZh: '拼桌的同学',
    speakerEn: 'Student sharing the table',
    lineZh: '你们对着最后一个插座客气了三轮，最后干脆把排插串成一条龙。',
    lineEn:
        'After yielding the last outlet three times, you simply connect every cable together.',
  ),
  'gradPhoto': (
    category: 'social',
    speakerZh: '镜头后的人',
    speakerEn: 'Person behind the camera',
    lineZh: '快门按下前一秒有人喊你名字，抓拍出来的笑反倒最自然。',
    lineEn:
        'Someone calls your name just before the shutter, so your smile comes out perfectly unposed.',
  ),
  'cafe': (
    category: 'social',
    speakerZh: '咖啡店窗边',
    speakerEn: 'Cafe window seat',
    lineZh: '冰美式的水珠爬到桌面，话题也从课程慢慢绕到了以后。',
    lineEn:
        'Condensation reaches the table as the conversation drifts from classes toward the future.',
  ),
  'fair': (
    category: 'social',
    speakerZh: '招聘会摊位前',
    speakerEn: 'At the career fair booth',
    lineZh: '简历刚递出去，校友先问你最近真正着迷的是什么。',
    lineEn:
        'You hand over your resume, and the alum first asks what has genuinely fascinated you lately.',
  ),
  'expo': (
    category: 'social',
    speakerZh: '社团摊位',
    speakerEn: 'Club booth',
    lineZh: '扫码进群只用一秒，留下来帮忙却让你认识了一整排人。',
    lineEn:
        'Joining the group takes one second; staying to help introduces you to an entire row of people.',
  ),
  'dormCoop': (
    category: 'life',
    speakerZh: '室友',
    speakerEn: 'Roommate on the top bunk',
    lineZh: '熄灯以后，耳机里那句“赢一把就睡”听起来格外有说服力。',
    lineEn:
        'After lights-out, “one more round” sounds unusually convincing through the headset.',
  ),
  'studyRoomCoop': (
    category: 'life',
    speakerZh: '自习室搭子',
    speakerEn: 'Study-room partner',
    lineZh: '你们说好各学各的，十分钟后却开始一起排查同一个报错。',
    lineEn:
        'You agree to study separately, then spend ten minutes debugging the same error together.',
  ),
  'noodlePickup': (
    category: 'life',
    speakerZh: '取餐柜',
    speakerEn: 'Pickup locker',
    lineZh: '凌晨的取餐码亮起，走廊尽头传来一段没有署名的电台声。',
    lineEn:
        'The late-night pickup code lights up as an unsigned radio program drifts down the corridor.',
  ),
  'tieredShorts': (
    category: 'life',
    speakerZh: '短视频下一条',
    speakerEn: 'The next short video',
    lineZh: '本来只想刷五分钟，一抬头窗外天都泛白了。',
    lineEn:
        'You meant to watch for five minutes; when you look up, the sky has changed shades of blue.',
  ),
  'rain': (
    category: 'life',
    speakerZh: '雨夜广播',
    speakerEn: 'Rainy-night broadcast',
    lineZh: '雨点敲着伞面，耳机里的主播却准确说出了你经过的路口。',
    lineEn:
        'Rain taps the umbrella while the host names the exact intersection you are crossing.',
  ),
  'travel': (
    category: 'life',
    speakerZh: '检票口',
    speakerEn: 'Ticket gate',
    lineZh: '早鸟票刷过闸机，今天的日程第一次没有任何课程名字。',
    lineEn:
        'The early-bird ticket clears the gate; for once, today’s schedule contains no course names.',
  ),
  'shanghaiDay': (
    category: 'life',
    speakerZh: '上海街角',
    speakerEn: 'A Shanghai street corner',
    lineZh: '导航让你左转，朋友却指向一家只在闲鱼见过的外设店。',
    lineEn:
        'Navigation says left, but your friend points toward a gear shop you only knew from Xianyu.',
  ),
  'hangzhouDay': (
    category: 'life',
    speakerZh: '湖边长椅',
    speakerEn: 'Bench by the lake',
    lineZh: '手机只剩百分之八，你们决定先把这一段风景留给眼睛。',
    lineEn:
        'With eight percent battery left, you decide to save this view for your eyes instead.',
  ),
  'wuhanVisit': (
    category: 'life',
    speakerZh: '樱花大道',
    speakerEn: 'Cherry Blossom Avenue',
    lineZh: '风一吹，花瓣落进背包拉链，像一张不用买的返程票。',
    lineEn:
        'A petal slips into your backpack zipper like a return ticket nobody had to buy.',
  ),
  'filmScoreRoom': (
    category: 'life',
    speakerZh: '配乐教室',
    speakerEn: 'Film-scoring room',
    lineZh: '画面已经黑了，最后一个和弦却在教室里多停了几秒。',
    lineEn:
        'The screen has gone black, but the final chord lingers in the room for several extra seconds.',
  ),
  'takeout': (
    category: 'life',
    speakerZh: '外卖骑手',
    speakerEn: 'Delivery rider',
    lineZh: '省钱卡又省了六块，袋子里还多塞了一张手写小票。',
    lineEn:
        'The discount card saves six yuan, and the bag contains an extra handwritten receipt.',
  ),
  'ac': (
    category: 'life',
    speakerZh: '宿舍空调',
    speakerEn: 'Dorm air conditioner',
    lineZh: '遥控器明明写着 26 度，出风口偏偏吹出了一种极地求生的气势。',
    lineEn:
        'The remote says 26°C, while the vent insists on living in another season.',
  ),
};

DialogueScene? campusRegularDialogueScene(String actionId) {
  if (actionId == 'offlineDemo') {
    return DialogueScene(
      sceneId: 'regular:offlineDemo',
      speakerNameZh: '实验室同学',
      speakerNameEn: 'Labmate',
      expressionTag: 'research',
      linesZh: const ['断开网络，看看刚配好的小模型能不能跑。'],
      linesEn: const ['Disconnect the network and see whether the local model still runs.'],
      choices: [
        DialogueChoice(
          choiceId: 'offline_demo:offlineDemo',
          labelZh: '断网演示',
          labelEn: 'Run the demo offline',
          requiredItemId: 'local_open_model',
          statDeltas: const {'tech': 2},
          counterDeltas: const {'adventCount': 1},
          resultTextZh: '拔掉网线后，模型仍然回答了第一个问题。',
          resultTextEn: 'The model still answers the first question after you unplug the network.',
        ),
      ],
    );
  }
  if (const {'majorMixer', 'lab', 'noodlePickup'}.contains(actionId)) {
    final row = switch (actionId) {
      'majorMixer' => ('公开课旁听', 'Open class', '拿一份旁听课表', 'Pick up the audit timetable',
          'cross_major_timetable', 'audit_timetable', '你把课表折好放进了包里。', 'You fold the timetable and put it in your bag.'),
      'lab' => ('实验室', 'Lab', '问问能不能离线跑', 'Ask about running it offline',
          'local_open_model', 'offline_model', '助教指给你一套可以离线运行的配置。', 'The TA shows you a setup that can run offline.'),
      _ => ('食堂取餐台', 'Canteen counter', '拿走多出的一杯咖啡', 'Take the extra coffee',
          'iced_americano', 'accept_takeout', '你把冰美式带回去了。', 'You take the iced coffee with you.'),
    };
    return DialogueScene(
      sceneId: 'regular:$actionId',
      speakerNameZh: row.$1,
      speakerNameEn: row.$2,
      expressionTag: 'social',
      linesZh: [actionId == 'noodlePickup' ? '取餐台说多做了一杯冰美式。' : '你停下来问了两句。'],
      linesEn: [actionId == 'noodlePickup' ? 'The counter made one extra iced Americano.' : 'You stop to ask a question.'],
      choices: [
        DialogueChoice(
          choiceId: '${row.$6}:$actionId',
          labelZh: row.$3,
          labelEn: row.$4,
          grantItemId: row.$5,
          resultTextZh: row.$7,
          resultTextEn: row.$8,
        ),
        DialogueChoice(
          choiceId: 'proceed:$actionId',
          labelZh: '先忙自己的事',
          labelEn: 'Get on with what you came to do',
          statDeltas: {actionId == 'lab' ? 'tech' : 'academic': 2},
        ),
      ],
    );
  }
  if (actionId == 'dormCoop' || actionId == 'travel') {
    final game = actionId == 'dormCoop';
    return DialogueScene(
      sceneId: 'regular:$actionId',
      speakerNameZh: game ? '室友' : '同学',
      speakerNameEn: game ? 'Roommate' : 'Classmate',
      expressionTag: 'social',
      linesZh: [game ? '室友空出了一个组队位。' : '下一班车还有十分钟。'],
      linesEn: [game ? 'Your roommate has one spot free.' : 'The next bus is ten minutes away.'],
      choices: [
        DialogueChoice(
          choiceId: 'join:$actionId',
          labelZh: game ? '和室友组队' : '买票出发',
          labelEn: game ? 'Join your roommate' : 'Buy a ticket and go',
          moneyDelta: game ? 0 : -25,
          statDeltas: const {'social': 2},
          counterDeltas: game ? const {'gameCount': 1} : const {'wandererCount': 1},
          resultTextZh: game ? '这一局打完，室友约了下次。' : '你坐到终点，下车在陌生街区走了一圈。',
          resultTextEn: game ? 'After the match, your roommate asks to play again.' : 'You ride to the last stop and wander through an unfamiliar neighborhood.',
        ),
        DialogueChoice(
          choiceId: 'stay:$actionId',
          labelZh: game ? '在旁边看一局' : '留在校园里走走',
          labelEn: game ? 'Watch one match' : 'Take a walk on campus',
          statDeltas: const {'energy': 2},
          resultTextZh: game ? '你靠在椅子上看完了一局。' : '你沿着湖边慢慢走回宿舍。',
          resultTextEn: game ? 'You lean back and watch the match.' : 'You follow the lakeside path back to your dorm.',
        ),
      ],
    );
  }
  if (actionId == 'peerMeal') {
    return DialogueScene(
      sceneId: 'regular:peerMeal',
      speakerNameZh: '饭搭子',
      speakerNameEn: 'Classmate',
      expressionTag: 'social',
      linesZh: const ['对方买多了一罐饮料，问你要不要带回去。'],
      linesEn: const ['Your classmate bought an extra energy drink. “Want it?”'],
      choices: [
        DialogueChoice(
          choiceId: 'accept_drink:peerMeal',
          labelZh: '收下饮料，说声谢谢',
          labelEn: 'Take the drink and say thanks',
          grantItemId: 'energy_drink',
          resultTextZh: '你把饮料放进了包里。',
          resultTextEn: 'You put the drink in your bag.',
        ),
        DialogueChoice(
          choiceId: 'catch_up:peerMeal',
          labelZh: '把饮料留给对方，再聊一会儿',
          labelEn: 'Let them keep it and stay to chat',
          statDeltas: const {'social': 2},
          resultTextZh: '你们聊到店里开始收桌。',
          resultTextEn: 'You talk until the staff start clearing tables.',
        ),
      ],
    );
  }
  if (actionId == 'fair') {
    return DialogueScene(
      sceneId: 'regular:fair',
      speakerNameZh: '摊位负责人',
      speakerNameEn: 'Booth lead',
      expressionTag: 'social',
      linesZh: const ['快收摊了，负责人问你能不能再帮忙对一下账。'],
      linesEn: const ['The booth is closing. The lead asks if you can check the till.'],
      choices: [
        DialogueChoice(
          choiceId: 'check_till:fair',
          labelZh: '留下来对账',
          labelEn: 'Stay to check the till',
          moneyDelta: 15,
          resultTextZh: '负责人把对账的报酬和工钱一起结给你。',
          resultTextEn: 'The lead adds the till bonus to your pay.',
        ),
        DialogueChoice(
          choiceId: 'pack_up:fair',
          labelZh: '帮忙把剩下的东西收好',
          labelEn: 'Help pack up the booth',
          statDeltas: const {'social': 2},
          resultTextZh: '你们把剩下的东西装进箱子，约好下次再搭班。',
          resultTextEn: 'You box up the remaining stock and agree to share another shift.',
        ),
      ],
    );
  }
  if (actionId == 'gcc') {
    return DialogueScene(
      sceneId: 'regular:gcc',
      speakerNameZh: '同班同学',
      speakerNameEn: 'Classmate',
      expressionTag: 'academic',
      linesZh: const ['作业后面还有两道选做题。'],
      linesEn: const [
        'There are two optional problems at the end of the homework.'
      ],
      choices: [
        DialogueChoice(
          choiceId: 'regular_focus:gcc',
          labelZh: '加做两道练习题',
          labelEn: 'Do the extra practice problems',
          statDeltas: const {'academic': 1},
          resultTextZh: '两道选做题都做完了。',
          resultTextEn: 'You finish both extra problems.',
        ),
        DialogueChoice(
          choiceId: 'regular_chat:gcc',
          grantItemId: 'printing_voucher',
          labelZh: '和同学对一下作业答案',
          labelEn: 'Compare homework answers with a classmate',
          statDeltas: const {'social': 1},
          resultTextZh: '你们对了一遍答案，找出了算错的地方。',
          resultTextEn: 'You compare answers and find an arithmetic slip.',
        ),
      ],
    );
  }
  if (actionId == 'dateMeet') {
    return DialogueScene(
      sceneId: 'regular:dateMeet',
      speakerNameZh: '你有好感的同学',
      speakerNameEn: 'Classmate',
      expressionTag: 'social',
      linesZh: const ['吃完饭，你们在湖边走了一会儿。'],
      linesEn: const ['After dinner, you take a walk by the lake.'],
      choices: [
        DialogueChoice(
          choiceId: 'date_catch_up:dateMeet',
          labelZh: '聊聊这周过得怎么样',
          labelEn: 'Catch up on the past week',
          statDeltas: const {'social': 1},
          resultTextZh: '你们聊到快要关门才回宿舍。',
          resultTextEn: 'You talk until the gates are about to close.',
        ),
        DialogueChoice(
          choiceId: 'date_ask:dateMeet',
          labelZh: '约对方下周单独出来',
          labelEn: 'Ask them out next week',
          statDeltas: const {'social': 2},
          riskStat: 'social',
          riskBaseChance: .52,
          riskSuccessStoryTags: const ['mem:romantic_choice'],
          resultTextZh: '对方答应下周再见，你们约好了时间。',
          resultTextEn: 'They say yes, and you pick a time for next week.',
          riskNearTextZh: '对方还没确定时间，说过两天再回复。',
          riskNearTextEn:
              'They are not sure about their schedule and ask for a couple of days.',
          riskMissTextZh: '对方说还是想做朋友。',
          riskMissTextEn: 'They say they would rather stay friends.',
        ),
      ],
    );
  }
  final copy = campusDialogueCopies[actionId];
  if (copy == null) return null;
  final (
    secondZh,
    secondEn,
    firstZh,
    firstEn,
    secondChoiceZh,
    secondChoiceEn,
    firstResultZh,
    secondResultZh,
    stat
  ) = switch (copy.category) {
    'academic' => (
        '眼看时间不早，你打算怎么收尾？',
        'The deadline keeps moving closer, but this moment still deserves a choice.',
        '趁热把坑记进笔记',
        'Write down the key idea',
        '拉旁边的人一起吐槽两句',
        'Work through it together',
        '记下来了，下回考到保准不懵。',
        '俩人一对进度，发现大家都没写完，瞬间安心不少。',
        'academic',
      ),
    'research' => (
        '屏幕还在闪，这波怎么处理？',
        'The logs, plots, and your intuition point in different directions. You must choose where to start.',
        '先跑个最小样例试试水',
        'Run the smallest reproducible test',
        '叫搭档过来看一眼',
        'Check the assumption with a partner',
        '跑通了！虽然小，但至少没报错。',
        '旁观者清，搭档一眼就指出了那个低级笔误。',
        'tech',
      ),
    'social' => (
        '气氛刚好聊到这儿，顺手接一句？',
        'The crowd keeps moving, but this conversation seems to slow down by half a beat.',
        '顺着话头接着聊',
        'Stay with what they are saying',
        '抛个轻松的梗接住',
        'Catch it with a gentle joke',
        '越聊越投机，差点忘了看表。',
        '对方直接笑出声，场面一下热络起来。',
        'social',
      ),
    _ => (
        '难得从课表里溜出来一小会儿。',
        'This small moment outside the timetable suddenly finds a rhythm of its own.',
        '先不管别的，享受当下',
        'Follow the mood of the moment',
        '随手拍一张发给熟人',
        'Capture it for someone close',
        '脑子彻底放空十分钟，整个人回血不少。',
        '对面秒回一个“带我一个”，顺手约上了下回。',
        'energy',
      ),
  };
  return DialogueScene(
    sceneId: 'regular:$actionId',
    speakerNameZh: copy.speakerZh,
    speakerNameEn: copy.speakerEn,
    expressionTag: copy.category,
    linesZh: [copy.lineZh, secondZh],
    linesEn: [copy.lineEn, secondEn],
    choices: [
      DialogueChoice(
        choiceId: 'regular_focus:$actionId',
        labelZh: firstZh,
        labelEn: firstEn,
        statDeltas: {stat: 1},
        resultTextZh: firstResultZh,
        resultTextEn:
            'You turn the moment into something you can carry forward.',
      ),
      DialogueChoice(
        choiceId: 'regular_chat:$actionId',
        labelZh: secondChoiceZh,
        labelEn: secondChoiceEn,
        statDeltas: const {'social': 1},
        resultTextZh: secondResultZh,
        resultTextEn:
            'A sincere reply leaves a little more warmth in the scene.',
      ),
    ],
  );
}
