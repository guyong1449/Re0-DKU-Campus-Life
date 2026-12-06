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
    speakerZh: '教学楼自习区',
    speakerEn: 'Academic building study area',
    lineZh: '复习录屏刚放到最关键的一步，校园网突然断了，进度条转了半天圈。',
    lineEn:
        'Campus Wi-Fi drops at the key step of the lecture recording, leaving the progress bar spinning.',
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
    lineZh: '你用 SSH 连上学校的服务器集群，先确认队列里前一轮实验已经结束。搭档刚补齐配置，今晚可以提交一轮消融对照，也可以先用 scp 把现有的日志拉回电脑，把参数和结果整理到实验记录里。',
    lineEn: 'You SSH into the university cluster and check that the previous jobs have finished. Your lab partner has updated the configuration. You can submit another ablation run tonight, or use scp to pull the existing logs and record the settings and results.',
  ),
  'offlineDemo': (
    category: 'research',
    speakerZh: '实验室搭档',
    speakerEn: 'Lab partner',
    lineZh: '晚饭后你用 SSH 连上实验室服务器，看见队列正好空出一个节点。你可以把消融脚本提交上去再盯一轮，也可以先用 scp 拉回上一轮日志，核对各组的参数和结果，把能复现的部分归档。',
    lineEn: 'After dinner you SSH into the lab cluster and spot a free node in the queue. You can submit the ablation script and watch the run, or use scp to pull the previous logs, check the settings against each result, and archive the reproducible runs.',
  ),
  'data': (
    category: 'research',
    speakerZh: '实验室工位',
    speakerEn: 'Lab desk',
    lineZh: '打开刚洗好的数据表，发现中间整段缺失值不是随机的，像导出时漏了某个字段。',
    lineEn:
        'You open the cleaned dataset and notice a whole block of missing values, as if a field was dropped during export.',
  ),
  'baseline': (
    category: 'research',
    speakerZh: '实验室工位',
    speakerEn: 'Lab desk',
    lineZh: '随便跑了十分钟的基线，居然比你调了两晚的模型还高两分。',
    lineEn:
        'The ten-minute baseline beats the model you tuned for two nights by two points.',
  ),
  'officeMap': (
    category: 'research',
    speakerZh: '教授办公室外',
    speakerEn: 'Outside the faculty office',
    lineZh: '你在门牌之间绕了两圈，准备好的问题也跟着重排了一遍。',
    lineEn:
        'After two laps among the office signs, your carefully prepared questions have reordered themselves.',
  ),
  'demoProjection': (
    category: 'research',
    speakerZh: '演示教室',
    speakerEn: 'Presentation room',
    lineZh: '投影刚切到结果页，屏幕角落那处之前没注意到的误差突然格外显眼。',
    lineEn:
        'As the results slide hits the projector, an overlooked error in the corner suddenly stands out.',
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
    speakerZh: '实验室终端',
    speakerEn: 'Lab terminal',
    lineZh: 'GPU 队列一动不动，扣费账单倒是很准时地跳了一格。',
    lineEn: 'The GPU queue stalls again, but the bill advances right on time.',
  ),
  'posterBlank': (
    category: 'research',
    speakerZh: '自习区桌面',
    speakerEn: 'Study desk',
    lineZh: '海报标题框闪着输入光标，离打印店关门只剩四十分钟。',
    lineEn:
        'The poster title box keeps blinking with forty minutes left before the print shop closes.',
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
    speakerZh: '熟人朋友',
    speakerEn: 'Close classmate',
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
    category: 'life',
    speakerZh: '傍晚 · 大渔湾步道',
    speakerEn: 'Evening · Dayu Bay boardwalk',
    lineZh: '傍晚溜达到校外的大渔湾水边，晚风吹得很舒服，一只黑猫蹲在木栈道栏杆边抬头看镜头。',
    lineEn:
        'You stroll out to the Dayu Bay boardwalk at dusk. The breeze feels cool, and a black cat sits by the railing looking right at your camera.',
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
    speakerZh: '社团活动',
    speakerEn: 'Clubs and societies',
    lineZh: '学生社团把招新的桌子摆到过道两侧。志愿者都是社团同学，有人在发活动日程，有人在给刚来的同学介绍排练时间。朋友问你愿不愿意帮忙招新。你也可以拿一张日程，挑感兴趣的摊位慢慢逛。',
    lineEn: 'Student clubs line both sides of the walkway with recruitment tables. Club volunteers hand out schedules and tell newcomers when rehearsals start. A friend asks if you can volunteer at their table. You could also pick up a schedule and browse at your own pace.',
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
    speakerZh: '食堂简餐',
    speakerEn: 'Canteen meal',
    lineZh: '食堂窗口刚端出一盘热菜。你打好饭，在窗边找了个位子，坐下时汤还冒着热气。吃完正好有空，回教学楼的路上会经过校内奶茶店。想喝的话得在柜台排队点单，再等店员叫号。',
    lineEn: 'The canteen counter has just brought out a tray of hot food. You find a seat by the window with steam still rising from your soup. There is time after lunch to stop at the campus milk tea shop on the way back to class. Orders are taken at the counter, and you wait for your number.',
  ),
  'campusBreakfast': (
    category: 'life',
    speakerZh: '早八前的早餐',
    speakerEn: 'Breakfast before class',
    lineZh: '早八还有二十分钟。食堂刚开始卖热包子，咖啡柜台也开了。你可以坐下吃完早饭再走，或者买杯冰美式带去教学楼，让自己在第一节课前清醒一点。',
    lineEn: 'Your 8 a.m. class starts in twenty minutes. The canteen has hot buns ready, and the coffee counter is open. You can sit down for breakfast or buy an iced Americano to bring along and wake up before class.',
  ),
  'tieredShorts': (
    category: 'life',
    speakerZh: '阶梯教室',
    speakerEn: 'Lecture hall',
    lineZh: '晚饭后你在阶梯教室找了个靠过道的位置。片尾字幕亮起来，朋友压低声音问你有没有看懂最后那个镜头。',
    lineEn: 'After dinner you find an aisle seat in the lecture hall. As the credits roll, a friend leans over and asks what you made of the last shot.',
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
    speakerZh: '宿舍',
    speakerEn: 'Dorm room',
    lineZh: '空调遥控器明明写着 26 度，出风口偏偏吹得整间屋子像进了冷库。',
    lineEn:
        'The AC remote says 26°C, while the vent insists on turning the dorm into a freezer.',
  ),
};

DialogueScene _authoredActivity(String id, List<DialogueChoice> choices) {
  final copy = campusDialogueCopies[id]!;
  return DialogueScene(
    sceneId: 'regular:$id',
    speakerNameZh: copy.speakerZh,
    speakerNameEn: copy.speakerEn,
    expressionTag: copy.category,
    linesZh: [copy.lineZh],
    linesEn: [copy.lineEn],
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
        counterDeltas: actionId == 'offlineDemo' ? const {'adventCount': 1} : const {},
        resultTextZh: '你等到第一组对照跑完，把各组配置和曲线记进了实验笔记。',
        resultTextEn: 'You wait for the first comparison to finish and record the settings and curves.',
      ),
      DialogueChoice(
        choiceId: 'cluster_archive:$actionId',
        fixedEffects: true,
        labelZh: '用 scp 拉回日志并归档',
        labelEn: 'Pull and archive the logs with scp',
        statDeltas: const {'energy': -1, 'tech': 2},
        resultTextZh: '你把上一轮日志整理到实验目录，给结果文件补上了对应的参数。',
        resultTextEn: 'You organize the previous logs and file the matching settings with the results.',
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
        resultTextZh: '你吃完热饭又喝了两口汤，起身时感觉缓过来了。',
        resultTextEn: 'You finish the hot meal and sip your soup. You feel better when you get up.',
      ),
      DialogueChoice(
        choiceId: 'order_milk_tea:noodlePickup',
        fixedEffects: true,
        labelZh: '饭后顺路去校内奶茶店点一杯奶茶',
        labelEn: 'Stop at the campus milk tea shop after lunch',
        moneyDelta: -16,
        statDeltas: const {'social': 1},
        resultTextZh: '你排队点好奶茶，等叫号时正好和同班同学聊了聊下午的安排。',
        resultTextEn: 'You order a milk tea and catch up with a classmate while you wait for your number.',
      ),
    ]);
  }
  if (actionId == 'campusBreakfast') {
    return _authoredActivity(actionId, [
      DialogueChoice(
        choiceId: 'eat:campusBreakfast',
        labelZh: '坐下来吃完热包子',
        labelEn: 'Sit down and finish the hot buns',
        statDeltas: const {'energy': 2},
        resultTextZh: '你吃完早饭，踩着铃声前几分钟进了教室。',
        resultTextEn: 'You finish breakfast and get to class a few minutes before it starts.',
      ),
      DialogueChoice(
        choiceId: 'buy_coffee:campusBreakfast',
        fixedEffects: true,
        labelZh: '早饭买一杯冰美式提神',
        labelEn: 'Buy an iced Americano with breakfast',
        moneyDelta: -12,
        grantItemId: 'iced_americano',
        resultTextZh: '你在柜台取到冰美式，带着咖啡赶上了早八。',
        resultTextEn: 'You pick up your iced Americano and make it to your 8 a.m. class.',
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
        statDeltas: const {'energy': -2, 'social': 2},
        resultTextZh: '你发了一轮日程表，还认识了几个想来参加排练的同学。',
        resultTextEn: 'You hand out schedules and meet a few students who want to come to rehearsal.',
      ),
      DialogueChoice(
        choiceId: 'browse:expo',
        fixedEffects: true,
        labelZh: '拿张活动日程随便逛逛',
        labelEn: 'Pick up a schedule and wander around',
        statDeltas: const {'energy': -1, 'social': 1},
        energyRecovery: 1,
        resultTextZh: '你边逛边听了一会儿排练，临走前跟隔壁摊位的同学交换了联系方式。',
        resultTextEn: 'You listen to a bit of rehearsal as you browse and swap contact details with a student at the next table.',
      ),
    ]);
  }
  if (actionId == 'dormCoop' || actionId == 'travel') {
    final game = actionId == 'dormCoop';
    return DialogueScene(
      sceneId: 'regular:$actionId',
      speakerNameZh: game ? '室友' : '同学',
      speakerNameEn: game ? 'Roommate' : 'Classmate',
      expressionTag: 'social',
      linesZh: [game ? '室友空出了一个组队位。' : '下一班车还有十分钟。'],
      linesEn: [
        game
            ? 'Your roommate has one spot free.'
            : 'The next bus is ten minutes away.'
      ],
      choices: [
        DialogueChoice(
          choiceId: 'join:$actionId',
          labelZh: game ? '和室友组队' : '买票出发',
          labelEn: game ? 'Join your roommate' : 'Buy a ticket and go',
          moneyDelta: game ? 0 : -25,
          statDeltas: const {'social': 2},
          counterDeltas:
              game ? const {'gameCount': 1} : const {'wandererCount': 1},
          resultTextZh: game ? '这一局打完，室友约了下次。' : '你坐到终点，下车在陌生街区走了一圈。',
          resultTextEn: game
              ? 'After the match, your roommate asks to play again.'
              : 'You ride to the last stop and wander through an unfamiliar neighborhood.',
        ),
        DialogueChoice(
          choiceId: 'stay:$actionId',
          labelZh: game ? '在旁边看一局' : '留在校园里走走',
          labelEn: game ? 'Watch one match' : 'Take a walk on campus',
          statDeltas: const {'energy': 2},
          resultTextZh: game ? '你靠在椅子上看完了一局。' : '你沿着湖边慢慢走回宿舍。',
          resultTextEn: game
              ? 'You lean back and watch the match.'
              : 'You follow the lakeside path back to your dorm.',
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
      linesEn: const [
        'Your classmate bought an extra energy drink. “Want it?”'
      ],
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
      speakerNameZh: '服务台值班同事',
      speakerNameEn: 'Service desk colleague',
      expressionTag: 'social',
      linesZh: const ['你按排班到图书馆服务台做 Student Worker。借出去的转接头还差一个没还，接班的同学已经在路上。你可以按点交接并登记工时，也可以先和负责人确认加班，再留一会儿等最后一件器材归还。'],
      linesEn: const ['You arrive for your scheduled Student Worker shift at the library desk. One loaned adapter is still out, and the next worker is on their way. You can hand over the desk on time and log your hours, or get approval to stay a little longer for the last return.'],
      choices: [
        DialogueChoice(
          choiceId: 'check_till:fair',
          labelZh: '确认加班后等器材归还，补登工时',
          labelEn: 'Get approval to stay for the last return and log the extra time',
          moneyDelta: 15,
          resultTextZh: '转接头归还后你勾掉了借用记录，负责人确认额外工时一起计入本次工资。',
          resultTextEn: 'You check in the adapter, and the supervisor approves the extra time for this shift’s pay.',
        ),
        DialogueChoice(
          choiceId: 'pack_up:fair',
          labelZh: '按点登记工时，和接班同学交接',
          labelEn: 'Log your shift and hand over the desk on time',
          statDeltas: const {'social': 2},
          resultTextZh: '你登记好工时，把待归还器材的记录交给接班同学。',
          resultTextEn: 'You log your hours and pass the outstanding loan record to the next worker.',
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
          labelZh: '和同学对一下作业答案',
          labelEn: 'Compare homework answers with a classmate',
          statDeltas: const {'social': 1},
          resultTextZh: '你们对了一遍答案，找出了算错的地方。',
          resultTextEn: 'You compare answers and find an arithmetic slip.',
        ),
      ],
    );
  }
  if (actionId == 'baySunset') {
    return _authoredActivity(actionId, [
      DialogueChoice(
        choiceId: 'photo_cat:baySunset',
        labelZh: '举起相机给黑猫和湖面拍几张',
        labelEn: 'Take a few photos of the black cat and the water',
        statDeltas: const {'energy': 5},
        resultTextZh: '快门按下时黑猫刚好歪了下头，拍出来特别出片，心情也跟着松快了不少。',
        resultTextEn:
            'The black cat tilts its head right as the shutter clicks. You walk back feeling much lighter.',
      ),
      DialogueChoice(
        choiceId: 'walk_bay:baySunset',
        labelZh: '沿着水边木栈道多走一圈吹吹风',
        labelEn: 'Walk another loop along the boardwalk in the breeze',
        statDeltas: const {'energy': 7},
        riskStat: 'energy',
        riskBaseChance: .68,
        resultTextZh: '一路吹着湖风彻底放空了脑子，攒了几天的紧绷感散了一大半。',
        resultTextEn:
            'The lakeside breeze clears your head and shakes off days of tension.',
        riskNearTextZh: '走到一半起了点小风，不过站着看会儿水色也挺舒坦。',
        riskNearTextEn:
            'The wind picks up halfway, though pausing by the water still feels nice.',
        riskMissTextZh: '水边风有点凉，走了半圈就先往回撤了。',
        riskMissTextEn:
            'The breeze turns chilly, so you head back after half a loop.',
      ),
      DialogueChoice(
        choiceId: 'share_bay_photo:baySunset',
        labelZh: '把刚拍的晚霞和黑猫发到群里分享',
        labelEn: 'Share the sunset and black cat photos in the group chat',
        requiredStats: const {'social': 55},
        statDeltas: const {'social': 3, 'energy': 3},
        resultTextZh: '群里瞬间冒出一排“好可爱”，还有同学问周末要不要一起去大渔湾转转。',
        resultTextEn:
            'The group chat lights up right away, and a few classmates suggest going together this weekend.',
      ),
    ]);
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
  if (actionId == 'lessonOffline') {
    return _authoredActivity(actionId, [
      DialogueChoice(
        choiceId: 'offline_slides:lessonOffline',
        labelZh: '按本地课件自己顺一遍',
        labelEn: 'Work through the local slides yourself',
        statDeltas: {'academic': 1},
        resultTextZh: '自己推通了一遍，印象比照着听还深。',
        resultTextEn: 'Working through it yourself makes the material stick.',
      ),
      DialogueChoice(
        choiceId: 'offline_notes:lessonOffline',
        labelZh: '先把卡点记下来，回头问同学',
        labelEn: 'Note the blocker and ask a classmate later',
        statDeltas: {'social': 1},
        resultTextZh: '记清问题再发消息，很快拿到了对得上的笔记。',
        resultTextEn: 'You send the specific question and get matching notes back.',
      ),
    ]);
  }
  if (actionId == 'rest') {
    return DialogueScene(
      sceneId: 'regular:rest',
      speakerNameZh: '宿舍',
      speakerNameEn: 'Dorm room',
      expressionTag: 'life',
      linesZh: ['把书包放下，这周的日程总算可以收尾了。'],
      linesEn: ['You set your backpack down. It is finally time to wrap up the week.'],
      choices: [
        DialogueChoice(
          choiceId: 'rest_sleep:rest',
          fixedEffects: true,
          labelZh: '洗个热水澡直接早睡',
          labelEn: 'Take a hot shower and turn in early',
          resultTextZh: '关灯躺下没几分钟就睡着了，下周精神会好不少。',
          resultTextEn: 'You fall asleep minutes after lights out and wake up ready for next week.',
        ),
        DialogueChoice(
          choiceId: 'rest_plan:rest',
          fixedEffects: true,
          labelZh: '把下周待办顺手列完再睡',
          labelEn: 'Jot down next week’s checklist before bed',
          statDeltas: {'academic': 1},
          resultTextZh: '几条死线写进备忘录，心里踏实了不少。',
          resultTextEn: 'With the deadlines written down, you head to sleep with a clear mind.',
        ),
      ],
    );
  }
  return null;
}
