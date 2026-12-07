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
    speakerZh: 'Library 搭子',
    speakerEn: 'Library partner',
    lineZh: 'Library 闭馆音乐响了，彼此的笔记还差最后一页没有对完。',
    lineEn:
        'The Library closing music starts while one last page of notes still needs comparing.',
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
    speakerZh: '竞赛队友',
    speakerEn: 'Contest teammate',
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
    speakerZh: 'AB 自习区',
    speakerEn: 'AB study area',
    lineZh: '在 AB 自习区看复习录屏刚放到最关键的一步，校园网突然断了，进度条转了半天圈。',
    lineEn:
        'Campus Wi-Fi drops in the AB study area at the key step of the lecture recording, leaving the progress bar spinning.',
  ),
  'majorMixer': (
    category: 'academic',
    speakerZh: '小周',
    speakerEn: 'Xiao Zhou',
    lineZh: '聊到第三门课时，你们才发现彼此的 DDL 居然能拼成一周。',
    lineEn:
        'By the third course, you realize your deadlines fit together into one impossible week.',
  ),
  'lab': (
    category: 'research',
    speakerZh: 'IB 实验室搭档',
    speakerEn: 'IB lab partner',
    lineZh: '在 IB 实验室刚 SSH 连上集群，扫了眼队列，前一轮总算跑完了。搭档把配置也补齐了，今晚是直接把消融对照拿来做组会，还是先把日志拉回本地整理清楚再看？',
    lineEn: 'You SSH into the cluster from the IB lab and see the previous run finally cleared. Your lab partner just finished the config. Bring the ablation results straight to group meeting tonight, or pull the logs back first and sort them out?',
  ),
  'offlineDemo': (
    category: 'research',
    speakerZh: 'IB 实验室搭档',
    speakerEn: 'IB lab partner',
    lineZh: '吃完晚饭晃回 IB，连上实验室服务器一看，居然正好空着一个节点。要不趁热把消融脚本挂上去盯着跑，或者先把上一轮日志拉回来把能复现的结果归个档？',
    lineEn: 'Back in IB after dinner, you check the lab server and spot a free node. Queue the ablation script while it is open, or pull the last round of logs first and archive what reproduces?',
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
    speakerZh: 'AB / WDR 教授办公室外',
    speakerEn: 'Outside the AB/WDR faculty office',
    lineZh: '在 AB 和 WDR 之间对着门牌绕了两圈，准备好的问题在脑子里又跟着重排了一遍。',
    lineEn:
        'After two laps checking doorplates between AB and WDR, your carefully prepared questions have reordered themselves.',
  ),
  'demoProjection': (
    category: 'research',
    speakerZh: 'IB 演示教室',
    speakerEn: 'IB presentation room',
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
    speakerZh: '湖心亭 · 约好见面的人',
    speakerEn: 'Water Pavilion · Your meetup',
    lineZh: '刚走到湖心亭步道边，对方已经比约定早到几分钟，迎面微笑着牵起你的手，晚风刚好掠过水面。',
    lineEn:
        'By the time you reach the Water Pavilion walkway, they are already a few minutes early, smiling as they take your hand while an evening breeze skims the water.',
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
    speakerZh: '朋友',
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
    speakerZh: 'AB 咖啡店',
    speakerEn: 'AB Cafe',
    lineZh: 'AB 咖啡店的落地玻璃边，两人分别捧着各自的奶茶和咖啡，杯壁凝结的水珠缓缓滑落到桌面。话题不知不觉从这周的课业绕到了以后。',
    lineEn:
        'By the floor-to-ceiling glass at AB Cafe, the two of you hold your milk tea and coffee as condensation slips slowly onto the table and the conversation drifts from this week’s classes toward the future.',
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
    speakerZh: '社团 Expo！',
    speakerEn: 'Club Expo!',
    lineZh: '体育馆里立满各家社团的长海报，传单和贴纸摆满一排排长桌，人挤得差点走不动。朋友冲你招手喊“快来帮我盯会儿摊！”，你也可以先顺张活动单，在场馆里慢慢逛。',
    lineEn: 'Tall club posters line the sports complex hall, with flyers and stickers across every table in a lively crowd. A friend waves you over to help staff their table, or you can grab a flyer and browse the hall.',
  ),
  'dormCoop': (
    category: 'life',
    speakerZh: '室友',
    speakerEn: 'Roommate (Dorms A–H)',
    lineZh: '熄灯以后，耳机里那句“赢一把就睡”听起来格外有说服力。',
    lineEn:
        'After lights-out in the residence hall, “one more round” sounds unusually convincing through the headset.',
  ),
  'studyRoomCoop': (
    category: 'life',
    speakerZh: 'Library 讨论间搭子',
    speakerEn: 'Library study-room partner',
    lineZh: '在 Library 讨论间说好各学各的，十分钟后却开始一起排查同一个报错。',
    lineEn:
        'You agree to study separately in the Library study room, then spend ten minutes debugging the same error together.',
  ),
  'noodlePickup': (
    category: 'life',
    speakerZh: '食堂简餐',
    speakerEn: 'Canteen meal',
    lineZh: '食堂热菜刚出锅，端着餐盘抢到个靠窗的好位置，先喝一口热汤，整个人才算真正缓过来。窗外阳光刚好落在桌角，离下节课还有点空档，不紧不慢吃完再顺路带杯喝的也完全来得及。',
    lineEn: 'Fresh dishes just came out at the canteen. You grab a sunny window seat, take a sip of hot soup, and finally unwind. There is still plenty of time before the next class to eat unhurriedly and pick up a drink on the way.',
  ),
  'campusBreakfast': (
    category: 'life',
    speakerZh: '早八前的早餐',
    speakerEn: 'Breakfast before class',
    lineZh: '离早八只剩二十分钟，食堂刚出笼的热包子冒着白气，顺手再打杯美式就行。是安安心心坐着吃完早饭，还是端着咖啡一路小跑冲去 AB？',
    lineEn: 'Twenty minutes until your 8 a.m. class. Hot buns are steaming at the canteen, and you can grab a cup of Americano on the side. Sit down and enjoy breakfast in peace, or jog over to AB with your coffee?',
  ),
  'tieredShorts': (
    category: 'life',
    speakerZh: 'AB 阶梯教室',
    speakerEn: 'AB lecture hall',
    lineZh: '在 CCTW 吃完晚饭后，你在 AB 阶梯教室找了个靠过道的位置。片尾字幕亮起来，朋友压低声音问你有没有看懂最后那个镜头。',
    lineEn: 'After dinner at CCTW, you find an aisle seat in the AB lecture hall. As the credits roll, a friend leans over and asks what you made of the last shot.',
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
    speakerZh: '宿舍（A–H 栋）',
    speakerEn: 'Residence Hall (Dorms A–H)',
    lineZh: '宿舍空调遥控器明明写着 26 度，出风口偏偏吹得整间屋子像进了冷库。',
    lineEn:
        'The dorm AC remote says 26°C, while the vent insists on turning the room into a freezer.',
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
      speakerNameZh: '值班同事',
      speakerNameEn: 'Student Worker colleague',
      expressionTag: 'social',
      linesZh: const ['这周 DNAS、图书馆、人文研究中心和 Career Services 都有 Student Worker 行政 / 科研辅助岗空缺，临近下班还有一批材料整理和登记没收尾'],
      linesEn: const ['Student Worker administrative and research-support shifts are open across DNAS, the Library, Humanities Research Center, and Career Services, with a few wrap-up tasks left before closing'],
      choices: [
        DialogueChoice(
          choiceId: 'check_till:fair',
          labelZh: '多留一会儿把收尾做完，顺手补登工时',
          labelEn: 'Stay a bit longer to wrap up and log extra hours',
          moneyDelta: 15,
          resultTextZh: '材料全部归档完毕，负责人把这段额外工时一起记进了工资单',
          resultTextEn: 'Everything is filed away, and the coordinator adds the extra time to your timesheet',
        ),
        DialogueChoice(
          choiceId: 'pack_up:fair',
          labelZh: '按点登记工时，和接班同学交接',
          labelEn: 'Log your shift and hand over on time',
          statDeltas: const {'social': 2},
          resultTextZh: '你登记好工时，把待办交接给下一班同学，顺便聊了两句',
          resultTextEn: 'You log your hours, hand over the checklist, and chat briefly with the next worker',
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
      linesZh: ['把书包放下，这周的日程总算可以收尾了。睡前打算怎么收个尾？'],
      linesEn: ['You set your backpack down. How do you want to wind down before bed?'],
      choices: [
        DialogueChoice(
          choiceId: 'rest_sleep:rest',
          fixedEffects: true,
          labelZh: '洗个热水澡直接早睡',
          labelEn: 'Take a hot shower and turn in early',
          statDeltas: {'energy': 8},
          resultTextZh: '关灯躺下没几分钟就睡着了，额外多攒回了不少精力。',
          resultTextEn: 'You fall asleep minutes after lights out and recover extra energy for next week.',
        ),
        DialogueChoice(
          choiceId: 'rest_plan:rest',
          labelZh: '把下周待办和笔记理完再睡',
          labelEn: 'Organize notes and next week’s checklist',
          statDeltas: {'academic': 2},
          resultTextZh: '死线和重点笔记理清楚了，虽然晚睡了片刻，但心里踏实得多。',
          resultTextEn: 'With notes and deadlines sorted, you head to sleep with a clear mind.',
        ),
        DialogueChoice(
          choiceId: 'rest_chat:rest',
          labelZh: '和室友或朋友聊会儿天再睡',
          labelEn: 'Chat with friends or roommates before bed',
          statDeltas: {'social': 2},
          resultTextZh: '吐槽完这周的趣事，气氛轻松了不少，感情也更熟络了。',
          resultTextEn: 'Swapping stories from the week leaves everyone in a lighter mood.',
        ),
        DialogueChoice(
          choiceId: 'rest_gig:rest',
          labelZh: '顺手接个小单整理点外快再睡',
          labelEn: 'Wrap up a quick side gig before bed',
          moneyDelta: 30,
          resultTextZh: '花半小时把一个小活收尾交付，顺手多赚了点下周的零花钱。',
          resultTextEn: 'You wrap up a quick commission before bed and pocket some extra cash for next week.',
        ),
      ],
    );
  }
  return null;
}
