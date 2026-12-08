part of 'campus_copy_config.dart';

const _campusMilestoneTracks = <String, List<CampusMilestoneSceneCopy>>{
  'roommate': [
    (
      setup: (
        'Two parcels are stacked just inside the dorm door.',
        '宿舍门后摞着两个快递盒。'
      ),
      line: (
        'I saw yours at the pickup counter and brought it up.',
        '刚才顺路取快递，看见你的也到了就一起捎上来了。'
      ),
      reply: ('Offer to collect both parcels next time', '说下次顺路换我帮他带'),
      replyResult: (
        'You put both pickup codes in the dorm chat.',
        '你俩把取件码都甩进了寝室群'
      ),
      keep: ('Say thanks and open the parcel', '道声谢，拆开快递'),
      keepResult: (
        'They slide a pair of scissors across the desk.',
        '室友从桌对面把剪刀递了过来'
      ),
    ),
    (
      setup: (
        'After evening class, your roommate sets a cold soda on your desk.',
        '晚课回来，室友往你桌上放了一罐冰可乐。'
      ),
      line: (
        'I found a co-op game. Want to try it on Friday?',
        '刚发现一个双人联机游戏，周五晚上要不要开一把？'
      ),
      reply: ('Set a time for Friday', '约好周五开一局'),
      replyResult: (
        'You pick a time after dinner and add it to the dorm calendar.',
        '约好周五晚饭后开黑，直接记进了待办'
      ),
      keep: ('Ask them to send the game link', '让他先发个游戏链接看看'),
      keepResult: (
        'They send the link along with a clip of their very first loss.',
        '室友甩来链接，还顺带发了段自己第一把翻车的录屏'
      ),
    ),
    (
      setup: (
        'Your roommate is folding laundry when your desk lamp flicks on.',
        '晚上回寝刚拧亮台灯，室友正站在柜子边叠衣服。'
      ),
      line: (
        'You came back without dinner again. There are noodles in the drawer.',
        '又没吃晚饭就回来了吧？我抽屉里还有两包面。'
      ),
      reply: ('Make two bowls', '一起泡两碗面'),
      replyResult: (
        'You drop a couple of eggs and greens into the soup—warm and filling.',
        '拿开水泡上，各加一根火腿肠和卤蛋，热汤喝下去舒服多了'
      ),
      keep: ('Take one and thank them', '拿一包泡上，说声谢了'),
      keepResult: (
        'They leave the kettle full before heading out.',
        '室友把电水壶灌满水按下了烧水键'
      ),
    ),
    (
      setup: (
        'On packing day, a paper strip falls from behind the dorm calendar.',
        '期末收拾行李，墙上的日历后面掉出一张便签纸。'
      ),
      line: (
        'That is the list of things we meant to do. How did we only finish two?',
        '这不咱俩开学列的心愿单吗？怎么才划掉两件？'
      ),
      reply: ('Pick one for next term', '挑一件挪到下学期接着办'),
      replyResult: (
        'You circle late-night breakfast and tuck the list into your suitcase.',
        '你在“半夜出门吃早饭”那行画了个圈，把纸条夹进了行李箱。'
      ),
      keep: ('Take a picture of the list', '把清单拍下来'),
      keepResult: (
        'Your roommate holds the paper flat so the crossed-out lines fit in the frame.',
        '室友伸手把纸角按平，连着已经划掉的那两行一块拍了下来。'
      ),
    ),
  ],
  'study_partner': [
    (
      setup: (
        'At the library table, you both stop on the same practice problem.',
        '在图书馆自习时，你们俩同时卡在了同一道练习题上。'
      ),
      line: (
        'I started from the diagram. Where did you get stuck?',
        '我是从画图开始推的，你卡在哪一步了？'
      ),
      reply: ('Put your two solutions side by side', '把两份草稿摊开对一遍'),
      replyResult: (
        'The missing assumption is right between your two notes.',
        '两份草稿对着一看，正好找出漏写的那条前提条件'
      ),
      keep: ('Mark it for later', '先画个记号，待会儿再看'),
      keepResult: (
        'They circle the problem number so you can find it again.',
        '对方帮你把题号圈了出来，回头翻笔记一眼就能找着'
      ),
    ),
    (
      setup: (
        'Your study partner opens a shared outline after the last problem.',
        '做完最后一道题，学习搭子打开了一份共享复习提纲。'
      ),
      line: (
        'I organized the tricky bits by chapter. Can you check the last page?',
        '易错点我按章节归类了，最后一页麻烦帮我看一眼对不对？'
      ),
      reply: ('Add your example to the outline', '把自己的例题也补进去'),
      replyResult: (
        'The outline now has a worked example next to the rule everyone forgets.',
        '大家最容易混的规则旁边，多了一道完整例题'
      ),
      keep: ('Read through the last page', '帮着把最后一页过一遍'),
      keepResult: (
        'You catch a mislabeled chapter before the file gets shared.',
        '文件发进大群前，你正好揪出了一处标错的章节号'
      ),
    ),
    (
      setup: (
        'Five minutes before a quiz, your study partner closes the practice set.',
        '离小测还剩五分钟，学习搭子把题册合上了。'
      ),
      line: (
        'Ask me the one you always get wrong. Then I will ask you mine.',
        '来，考我一道你最容易错的，考完换我考你。'
      ),
      reply: ('Trade questions out loud', '互相口头抽查一轮'),
      replyResult: (
        'You both remember the examples when the papers arrive.',
        '卷子刚发下来，刚好就考到了刚才对过的那两道题'
      ),
      keep: ('Use the old flash cards', '翻两张之前做的知识卡片'),
      keepResult: (
        'They find the card with the definition you keep mixing up.',
        '对方抽出的那张卡片上，正好写着你老记混的定义'
      ),
    ),
    (
      setup: (
        'End-of-term review takes over an entire library whiteboard.',
        '期末复习把图书馆讨论室一整面白板都写满了。'
      ),
      line: (
        'You explain this better than the slides. Want to start the review?',
        '这块你讲得比课件清楚多了，待会儿复习你先来带？'
      ),
      reply: ('Lead with a worked example', '拿一道例题开场讲起'),
      replyResult: (
        'They take questions while you finish the diagram.',
        '你在白板上画图时，对方替你接住了台下抛来的问题'
      ),
      keep: ('Split the review into two parts', '一人讲一半，把复习拆成两段'),
      keepResult: (
        'You divide the board down the middle and start from opposite ends.',
        '你们把白板从中间画了条线，各自从一头写起'
      ),
    ),
  ],
  'senior': [
    (
      setup: (
        'You pause at an unfamiliar academic building entrance.',
        '你在教学楼门口停下来看了眼门牌方向。'
      ),
      line: (
        'The room numbers go backward on the other side. Where are you headed?',
        '那边的教室编号是反着排的，你找哪一间？'
      ),
      reply: ('Ask them to show you the route', '请对方顺路带自己认一下门'),
      replyResult: (
        'You learn the shortcut and make it upstairs before class.',
        '记住了穿楼的近路，赶在上课铃前上了楼'
      ),
      keep: ('Ask which staircase to take', '问一下走哪边楼梯更近'),
      keepResult: (
        'They point past the courtyard to the quieter staircase.',
        '对方指了指院子另一头人少的那道楼梯'
      ),
    ),
    (
      setup: (
        'Your senior brings a folded copy of next term’s course list.',
        '学长学姐带了一张折得皱巴巴的下学期选课单。'
      ),
      line: (
        'These two looked manageable on paper. Both projects were due on Friday.',
        '这两门看课表还挺轻松，结果大作业全撞在周五交。'
      ),
      reply: ('Work through your timetable together', '拿自己的选课单一起对一遍'),
      replyResult: (
        'You spread the project deadlines across two different days.',
        '把两门课的截止日错开了，周五没那么挤了'
      ),
      keep: ('Mark the two project courses', '把那两门项目课先标出来'),
      keepResult: (
        'They tell you where to find last term’s syllabi.',
        '对方顺便告诉你去哪儿翻上学期的教学大纲'
      ),
    ),
    (
      setup: (
        'You find your senior crossing the quad with a printed application.',
        '在广场上碰见学长学姐，手里正拿着一沓打印出来的申请材料。'
      ),
      line: (
        'I kept my first draft. Want to see what I changed before sending it?',
        '初稿我还留着呢，要不要看看我投出去前改了哪几处？'
      ),
      reply: ('Compare the draft with the final version', '把初稿和定稿并排对一遍'),
      replyResult: (
        'One vague paragraph gives you a concrete idea for your own draft.',
        '看到那段改掉的空话，一下就知道自己手头那份文书该怎么改了。'
      ),
      keep: ('Ask about one sentence in your draft', '挑自己文书里卡住的那一句请教'),
      keepResult: (
        'They read it and ask what you actually did on the project.',
        '对方看完直接问你，当时那个项目里你具体做了哪一块'
      ),
    ),
    (
      setup: (
        'During graduation photos, your senior saves you a place on the steps.',
        '拍毕业照那天，学长学姐在台阶上给你留了个空位。'
      ),
      line: (
        'When someone asks you for directions next year, show them our staircase.',
        '明年有人跟你打听教室，记得也带人走咱们那道楼梯。'
      ),
      reply: ('Take a picture on the old route afterwards', '拍完再去那条楼梯口合个影'),
      replyResult: (
        'The second photo catches both of you laughing on the landing.',
        '第二张是在楼梯转角拍的，两个人都笑开了'
      ),
      keep: ('Promise to pass on the shortcut', '笑着说一定把近路传下去'),
      keepResult: (
        'They wave you over just as the photographer counts down.',
        '摄影师刚喊倒数，对方招手叫你赶紧站进队伍里'
      ),
    ),
  ],
  'rival': [
    (
      setup: (
        'The lab printer drops two plots into the same tray.',
        '实验室打印机把你们俩刚打的两张图吐进了同一个托盘。'
      ),
      line: (
        'These axes are the same. Why do our last points disagree?',
        '坐标轴明明一样，最后一个点怎么差这么多？'
      ),
      reply: ('Run the same sample on both setups', '拿同一份样本两边各跑一次'),
      replyResult: (
        'One missing calibration step accounts for the difference.',
        '一路排查下来，原来是其中一边漏了一步校准'
      ),
      keep: ('Compare your settings first', '先对一遍各自的参数设置'),
      keepResult: (
        'You copy both settings into the lab notebook for the next run.',
        '你们把两组参数抄进实验本，留着下轮接着对'
      ),
    ),
    (
      setup: (
        'The other team leaves a model running on the desk beside you.',
        '隔壁工位上正挂着另一个组的模型在跑。'
      ),
      line: (
        'Your method wins on the easy set. Can it handle the noisy one?',
        '你这套方法在干净样本上确实赢了，换带噪声的那组也能扛得住吗？'
      ),
      reply: ('Set up one benchmark for both teams', '约好用同一套测试集跑一轮'),
      replyResult: (
        'The rankings flip on two samples and you both want to know why.',
        '其中两个样本排名反了过来，两边都凑在一起想查个明白'
      ),
      keep: ('Ask for their dataset split', '问问对方数据是怎么切的'),
      keepResult: (
        'They leave you the sample list and the random seed.',
        '对方直接把样本列表和随机种子发了过来'
      ),
    ),
    (
      setup: (
        'Before a poster session, your rival catches a swapped label on your chart.',
        '海报展示前，科研搭子扫了一眼发现你有两条图例写反了。'
      ),
      line: (
        'Fix it before the judges get here. Then you can check mine.',
        '趁评审还没过来赶紧改了，改完也帮我看看我的。'
      ),
      reply: ('Proofread each other’s posters', '互相帮忙通读一遍海报'),
      replyResult: (
        'You catch a missing unit on theirs just before the display opens.',
        '开展前一分钟，你也帮对方抓出了图上漏掉的单位'
      ),
      keep: ('Correct your figure and thank them', '改好图重打出来，顺口道谢'),
      keepResult: (
        'They hand you the tape for the replacement print.',
        '对方递来一卷双面胶，帮你把新打的图贴上去'
      ),
    ),
    (
      setup: (
        'At the last lab meeting, both notebooks end up open on the same page.',
        '期末最后一次组会，你们俩的实验本翻开正好停在同一个问题上。'
      ),
      line: (
        'We both stopped at that result. Want to see where it goes together?',
        '咱俩怎么都做到这儿卡住了，下学期要不要合起来接着跑完？'
      ),
      reply: ('Outline a joint follow-up', '一起列份后续实验计划'),
      replyResult: (
        'You book the instrument once and divide the analysis.',
        '合约了一次机时，剩下的分析一人分一半'
      ),
      keep: ('Share the results you already have', '先把各自跑出来的数据发过去'),
      keepResult: (
        'The two figures line up for the first time.',
        '两份数据叠在一起，曲线第一次对上了号'
      ),
    ),
  ],
  'mentor_club': [
    (
      setup: (
        'The last box of club supplies is still by the door after rehearsal.',
        '排练散场了，门口还剩最后一箱社团物料。'
      ),
      line: (
        'Can you grab the other end? The storage room is around the corner.',
        '搭把手抬一下另一头？拐个弯就是储物间了。'
      ),
      reply: ('Carry it over together', '搭手把箱子抬进储物间'),
      replyResult: (
        'You learn where the club keeps the spare supplies.',
        '顺便认清了社团备用物料平时都放在哪排架子上'
      ),
      keep: ('Hold the storage-room door', '过去帮忙把储物间门扶住'),
      keepResult: (
        'They get the box through before the door swings shut.',
        '箱子刚放进去，门就顺势关上了'
      ),
    ),
    (
      setup: (
        'The organizer puts away the sign-in sheet after the event.',
        '活动散场，社团朋友把签到表收进文件夹。'
      ),
      line: (
        'Were you the one who got the last group seated? Thanks for catching that.',
        '刚才最后那拨人是你引进去坐下的吧？多亏你盯了一眼神。'
      ),
      reply: ('Ask about the next event', '顺口问问下次活动还缺人不'),
      replyResult: (
        'They send the schedule and offer you the check-in desk.',
        '对方把排班表发了过来，问你要不要来管签到台'
      ),
      keep: ('Offer to help with cleanup again', '说下次收尾有需要再叫我'),
      keepResult: (
        'They hand you the last unopened drink from the cooler.',
        '对方从冰桶里摸出最后一瓶没开的饮料塞给了你'
      ),
    ),
    (
      setup: (
        'Two names are missing from the rehearsal roster.',
        '彩排名单上有两位同学临时还没赶到。'
      ),
      line: (
        'You know the flow by now. Can we switch the first two acts?',
        '流程你都摸熟了，要不咱们先把前两个节目换个顺序？'
      ),
      reply: ('Cue the second act first', '去后台通知第二组先候场'),
      replyResult: (
        'The first group arrives just as the replacement act finishes.',
        '第二组刚演完下来，原定第一组的人也赶到了'
      ),
      keep: ('Move the welcome speech forward', '先让主持人上台垫两句开场'),
      keepResult: (
        'The extra minute gives both groups time to get ready.',
        '多争取出来的这一两分钟，刚好够两组人把道具摆好'
      ),
    ),
    (
      setup: (
        'After the last showcase, the organizer opens a fresh planning folder.',
        '最后一场专场结束，社团朋友新建了个下学期策划文件夹。'
      ),
      line: (
        'Pick something you want to run next term. We can start with one small event.',
        '下学期挑个你想牵头的活动呗，先从一场小规模的做起。'
      ),
      reply: ('Pitch a short lunchtime showcase', '提议搞个午间快闪小展示'),
      replyResult: (
        'You put a ten-minute rehearsal on the calendar to see how it feels.',
        '先约了十分钟碰头试排，看看效果怎么样'
      ),
      keep: ('Write a handover for next term’s team', '帮着给下届写份交接文档'),
      keepResult: (
        'They add the sign-in template and pin the folder in the chat.',
        '对方把签到表模板补进去，又把文件夹置顶在了群里'
      ),
    ),
  ],
  'crush_1': [
    (
      setup: (
        'You run into each other outside the Library at dusk and end up walking along the lakeside path, talking easily the whole way.',
        '傍晚从图书馆出来正好碰上，你们顺路沿着湖边聊着走了一段，谁也没急着加快脚步。'
      ),
      line: (
        'Lately, whenever I happen to walk back with you after class, the whole day feels a lot less rushed.',
        '最近只要下课能碰上你一起走，感觉这一天都没那么赶了。'
      ),
      reply: ('Tell them your usual seat and say to drop by next time', '告诉对方常坐的位置，顺口说下次有空可以来找你'),
      replyResult: (
        'They smile right away and say they will save a window seat with an outlet next time they get there first.',
        '对方笑了笑，说那下次先到的话，顺手帮你把靠窗带插座的位置占着。'
      ),
      keep: ('Smile and tell them to text whenever they are free', '笑着说以后下课有空随时发消息碰面'),
      keepResult: (
        'Not long after you head separate ways, they send over a quick photo of the evening sky over the lake.',
        '分开没多久，手机就收到了对方顺手拍的湖边晚霞，配了句“刚走到路口拍的”。'
      ),
    ),
    (
      setup: (
        'You meet up by Dayu Bay on a weekend evening; they hand you a warm low-sugar milk tea they picked up on the way.',
        '周末傍晚在大渔湾碰头，对方顺手给你带了杯少糖的热奶茶，说刚好路过就一起买了。'
      ),
      line: (
        'If you are not buried in assignments this weekend, want to take a slower walk around the lake together?',
        '要是这周不赶作业的话，咱们要不要沿湖多走一圈？'
      ),
      reply: ('Say yes and keep Saturday evening free for them', '直接答应下来，把周六傍晚空出来'),
      replyResult: (
        'They look genuinely happy and immediately note it down on their phone so neither of you forgets.',
        '对方挺开心地应了下来，顺手在手机里记了个时间，说早点来还能赶上日落。'
      ),
      keep: ('Say you will text as soon as you wrap up your coursework', '说把手头作业收完尾就第一时间发消息'),
      keepResult: (
        'They laugh and tell you not to rush—the lakeside path is nicer once the crowd clears out anyway.',
        '对方笑着说不急，等你忙完再约也行，晚点人少了反而更好逛。'
      ),
    ),
    (
      setup: (
        'A light rain starts as evening class lets out, and they are waiting right outside the academic building with an umbrella to walk back with you.',
        '晚课散场时外面下着小雨，对方已经在教学楼门口拿着伞等你一起回寝了。'
      ),
      line: (
        'Okay, I admit it—I have been timing my walk past this building right before your class ends.',
        '好吧，其实我最近确实总掐着你下课的点从这栋楼经过。'
      ),
      reply: ('Smile and admit you have been looking forward to seeing them too', '笑着点头，说自己其实也挺期待下课能碰见对方'),
      replyResult: (
        'They laugh softly under the umbrella and say they will stop pretending it is just a coincidence from now on.',
        '对方在伞下笑了出来，说那以后就不用老找借口装作碰巧路过了。'
      ),
      keep: ('Laugh it off lightly and head back together under the umbrella', '笑着没拆穿，撑着伞并肩往宿舍走'),
      keepResult: (
        'Neither of you hurries in the light rain, chatting all the way until you reach the dorm entrance.',
        '雨不大，两个人边聊边慢慢往回走，一路说到了宿舍楼下。'
      ),
    ),
    (
      setup: (
        'Walking slowly along Dayu Bay in the evening breeze, they reach over and naturally take your hand.',
        '傍晚沿着大渔湾慢慢散步时，对方很自然地牵起了你的手。'
      ),
      line: (
        'From now on, whenever we are free after class or on weekends, let us stop using "on the way" as an excuse.',
        '以后下课或者周末没事的时候，咱们就别再找“顺路”当理由了吧。'
      ),
      reply: ('Hold their hand back and agree right away', '反手握住对方的手，笑着应了一声好'),
      replyResult: (
        'They smile easily as you keep walking by the water, already talking about where to grab dinner next week.',
        '对方笑着点了点头，两个人顺着湖边接着往前走，一路聊着下周想去吃的店。'
      ),
      keep: ('Give their hand a gentle squeeze and nod with a smile', '轻轻捏了捏对方的手，笑着点点头'),
      keepResult: (
        'You stay out for another quiet lap around the lake and agree to grab breakfast before tomorrow’s morning class.',
        '你们在湖边又多绕了一小圈，临回寝前约好了明天早课前一起买早饭。'
      ),
    ),
  ],
  'crush_2': [
    (
      setup: (
        'Sharing a café table to get homework done turns into an easy conversation until you both lose track of time.',
        '在咖啡厅拼桌写作业，结果聊着聊着忘了时间，手头的题反倒没写几道。'
      ),
      line: (
        'I just sent you the playlist I usually put on when studying. Next time we come here, your drink is on me.',
        '刚把我平时常听的歌单发你微信上了。下次再来，这杯我请。'
      ),
      reply: ('Say deal and send back a few of your own favorite tracks', '笑着说一言为定，也顺手挑了几首常听的歌发回去'),
      replyResult: (
        'On the walk back, you put on the first track and get a message asking which song you liked best.',
        '回去路上戴上耳机听了两首，很快收到对方发消息问你觉得哪首最顺耳。'
      ),
      keep: ('Thank them and save the playlist for later', '道声谢，把歌单顺手存进了收藏夹'),
      keepResult: (
        'They wave goodbye at the door and say to text whenever you want a study break again.',
        '对方在门口冲你摆摆手，说下次写累了随时喊人一起出来换换脑子。'
      ),
    ),
    (
      setup: (
        'On your walk back to the dorms at dusk, they spot you while pushing their bike and slow down to match your pace.',
        '傍晚回寝的路上碰见对方推着车，对方干脆放慢步子跟着你一起慢慢走。'
      ),
      line: (
        'How is it that every time I am feeling a bit drained, I somehow end up running into you?',
        '怎么每次我刚觉得今天有点累，刚好就能撞见你？'
      ),
      reply: ('Joke that it is good luck and suggest grabbing a warm drink nearby', '笑着说是运气好，顺路去校门口买杯热饮歇一会儿'),
      replyResult: (
        'You grab two hot lattes near the gate and walk back chatting—the tired mood fades almost immediately.',
        '两人在校门口买了两杯热拿铁边走边聊，原本有点闷的心情很快就散开了。'
      ),
      keep: ('Tell them they can just message you directly whenever they want company', '说以后要是觉得累，直接发消息喊人出来走走就行'),
      keepResult: (
        'They grin and say they are definitely taking you up on that next week.',
        '对方笑着应下来，说那这话自己可就真记住了。'
      ),
    ),
    (
      setup: (
        'After an evening campus event wraps up past nine, you both stop by FamilyMart for some hot food and sit down to chat.',
        '活动散场已经九点多，两个人顺路去全家买了点热食，坐下来边吃边聊。'
      ),
      line: (
        'Honestly, your dorm is not on my way back at all—I just wanted to hang out a bit longer.',
        '其实你宿舍跟我压根不顺路，我就是想多待一会儿。'
      ),
      reply: ('Smile and say you already figured that out and do not mind at all', '笑着说早就看出来了，不过自己也挺乐意多聊一会儿'),
      replyResult: (
        'They laugh with relief and ask if you are free for dinner together this weekend.',
        '对方听完轻松了不少，笑着顺口约了这周末一起吃顿晚饭。'
      ),
      keep: ('Tease them lightly and tell them to just ask earlier next time', '笑着打趣两句，说那下次直接早点约就行'),
      keepResult: (
        'They grin and immediately pull out their phone to check when you are both free.',
        '对方爽快地掏出手机，当场跟你对起了这周末的空档。'
      ),
    ),
    (
      setup: (
        'After watching the sunset at Dayu Bay on the weekend, you walk back side by side as the evening lights come on.',
        '周末在大渔湾看完日落，并肩往回走时，湖边的路灯刚好一排排亮了起来。'
      ),
      line: (
        'What do you say—want to just leave the rest of this term’s weekends open so we can spend them together?',
        '这学期剩下的周末，要不要干脆都留出来一起过？'
      ),
      reply: ('Laugh and say that sounds like a plan', '笑着点头，说这个安排听起来挺不错'),
      replyResult: (
        'They look visibly brighter and start listing all the places around Kunshan they want to check out with you.',
        '对方明显开心起来，一路顺着聊起了昆山周边想去逛的几个地方。'
      ),
      keep: ('Smile and say yes as long as they help pick the food spots', '笑着应下来，说只要对方负责挑吃的就行'),
      keepResult: (
        'They accept the job right away, already promising to send over a shortlist tonight.',
        '对方一口应承下来，说回寝就先整理一份清单发给你挑。'
      ),
    ),
  ],
  'crush_3': [
    (
      setup: (
        'Leaving the study room past ten in a light rain without an umbrella, they walk over and share theirs all the way to your dorm.',
        '晚上十点多从自习室出来赶上小雨，你没带伞，对方直接把伞撑过来送你到宿舍楼下。'
      ),
      line: (
        'No trouble at all—head upstairs and get some rest early tonight.',
        '顺手的事，回去早点休息，明天见。'
      ),
      reply: ('Thank them and say you will treat them to coffee next time', '道声谢，说下次顺路请对方喝杯咖啡'),
      replyResult: (
        'They nod with a quiet smile and say they will hold you to it after midterms.',
        '对方轻轻笑了笑，说好，等这周忙完就来兑现。'
      ),
      keep: ('Say thanks and text them once you get back to your room', '道了声谢，上楼后发消息问对方到了没'),
      keepResult: (
        'A minute later their message comes through: “Just got back—good night.”',
        '没过一分钟对方就回了消息：“刚到寝室，晚安。”'
      ),
    ),
    (
      setup: (
        'A few days ago you casually mentioned wanting a fresh croissant from the shop near the gate; before morning class, they hand you a warm bag.',
        '前几天聊天时你随口提过一句想吃校门口新烤的牛角包，隔天早课前对方顺路买了一份递给你。'
      ),
      line: (
        'I passed by right as a fresh batch came out, so I grabbed an extra one for you.',
        '刚好路过赶上新出炉，就顺手多带了一个。'
      ),
      reply: ('Thank them warmly and joke that they have a really good memory', '笑着道谢，顺口夸对方记性也太好了'),
      replyResult: (
        'They smile a little shyly and tell you to eat it while it is still warm before lecture starts.',
        '对方有点不好意思地笑了笑，提醒你趁上课前赶紧趁热吃。'
      ),
      keep: ('Say thanks and promise to bring their favorite drink next time', '道声谢，说下次早课前换我帮你带杯喝的'),
      keepResult: (
        'They tell you their usual order without hesitation, looking quietly pleased.',
        '对方很自然地报了自己常点的口味，看起来心情不错。'
      ),
    ),
    (
      setup: (
        'Walking back from the Library late at night, the campus paths are quiet and the conversation turns unexpectedly candid.',
        '晚上一起从图书馆回寝，校园里已经挺安静了，两个人边走边聊起了近况。'
      ),
      line: (
        'I am honestly pretty bad at checking my phone, except when it is a message from you—I usually reply right away.',
        '我平时其实不太爱看手机，但你发过来的消息基本都会很快回。'
      ),
      reply: ('Smile and admit seeing their message pop up always makes your day better', '笑着说每次看到对方回消息，心情也都会轻松一点'),
      replyResult: (
        'They smile softly and say you can text them anytime, even when you are just taking a break from studying.',
        '对方弯起嘴角，说那以后不管是不是在赶作业，想聊天随时发消息就行。'
      ),
      keep: ('Nod with a smile and say you will keep messaging whenever you are up late', '笑着点点头，说那以后熬夜自习的时候继续找你说话'),
      keepResult: (
        'They walk you right up to the dorm entrance and wave goodnight before heading back.',
        '对方一路把你送到宿舍门口，道了声晚安才转身往回走。'
      ),
    ),
    (
      setup: (
        'After wrapping up a late study session before finals, you sit together on a campus bench for a breather, sharing a pair of earbuds.',
        '期末前一起自习完，你们在校园长椅上歇了会儿，分着听同一副耳机里的歌。'
      ),
      line: (
        'Having you around this term has honestly made everything feel a lot steadier.',
        '这学期有你在身边，感觉踏实多了。'
      ),
      reply: ('Lean a little closer and say you want to keep spending time together after exams too', '往旁边靠了靠，说考完试以后也想继续这么一起待着'),
      replyResult: (
        'They smile quietly and stay right beside you until the song finishes.',
        '对方轻声应了个“好”，安静地陪你坐着把这首歌听完。'
      ),
      keep: ('Smile and suggest celebrating with a proper dinner once finals are over', '笑着说等期末一考完，一起去校外好好吃顿饭'),
      keepResult: (
        'They nod right away and say they are already looking forward to having a whole evening with no deadlines.',
        '对方立刻点头，说已经开始期待考完试不用赶作业的那顿晚饭了。'
      ),
    ),
  ],
};
