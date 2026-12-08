part of 'campus_copy_config.dart';

const _campusMilestoneTracks = <String, List<CampusMilestoneSceneCopy>>{
  'roommate': [
    (
      setup: (
        'Two parcels are stacked just inside the dorm door.',
        '宿舍门里叠着两个快递盒。'
      ),
      line: (
        'I saw yours at the pickup counter and brought it up.',
        '我取快递看见你的也到了，就拿上来了。'
      ),
      reply: ('Offer to collect both parcels next time', '说下次换你一起取'),
      replyResult: (
        'You put both pickup codes in the dorm chat.',
        '你俩把取件码都发到了寝室群。'
      ),
      keep: ('Say thanks and open the parcel', '道声谢，拆开快递'),
      keepResult: (
        'They slide a pair of scissors across the desk.',
        '室友把剪刀从桌子那头推了过来。'
      ),
    ),
    (
      setup: (
        'After evening class, your roommate sets a cold soda on your desk.',
        '晚课回来，室友往你桌上放了一罐冰可乐。'
      ),
      line: (
        'I found a co-op game. Want to try it on Friday?',
        '我找到一个双人游戏，周五要不要试试？'
      ),
      reply: ('Set a time for Friday', '约好周五开一局'),
      replyResult: (
        'You pick a time after dinner and add it to the dorm calendar.',
        '你俩定了晚饭后，在寝室日历上圈了一格。'
      ),
      keep: ('Ask them to send the game link', '让室友把链接发来'),
      keepResult: (
        'They send the link along with a clip of their very first loss.',
        '室友发来链接，附赠自己第一局输掉的录像。'
      ),
    ),
    (
      setup: (
        'Your roommate is folding laundry when your desk lamp flicks on.',
        '你刚拧亮台灯，室友正在叠衣服。'
      ),
      line: (
        'You came back without dinner again. There are noodles in the drawer.',
        '你又没吃晚饭就回来了。抽屉里有面。'
      ),
      reply: ('Make two bowls', '煮两碗面'),
      replyResult: (
        'You split the last egg and eat by the window.',
        '你俩分掉最后一颗鸡蛋，坐在窗边吃完。'
      ),
      keep: ('Take one and thank them', '拿一包，认真道谢'),
      keepResult: (
        'They leave the kettle full before heading out.',
        '室友出门前把水壶灌满了。'
      ),
    ),
    (
      setup: (
        'On packing day, a paper strip falls from behind the dorm calendar.',
        '收拾行李时，寝室日历后面掉出一条纸。'
      ),
      line: (
        'That is the list of things we meant to do. How did we only finish two?',
        '这是咱俩开学列的清单吧？怎么才做了两件？'
      ),
      reply: ('Pick one for next term', '挑一件留到下学期'),
      replyResult: (
        'You circle late-night breakfast and tuck the list into your suitcase.',
        '你圈了“半夜去吃早饭”，把纸条塞进行李箱。'
      ),
      keep: ('Take a picture of the list', '把清单拍下来'),
      keepResult: (
        'Your roommate holds the paper flat so the crossed-out lines fit in the frame.',
        '室友把纸按平，勾掉的两件也一起拍进去了。'
      ),
    ),
  ],
  'study_partner': [
    (
      setup: (
        'At the library table, you both stop on the same practice problem.',
        '图书馆里，你们同时卡在同一道练习题上。'
      ),
      line: (
        'I started from the diagram. Where did you get stuck?',
        '我是从图开始的。你卡在哪一步？'
      ),
      reply: ('Put your two solutions side by side', '把两份解法摊开对一遍'),
      replyResult: (
        'The missing assumption is right between your two notes.',
        '两份笔记一对，正好补上那个没写的假设。'
      ),
      keep: ('Mark it for later', '先做个记号，回头再看'),
      keepResult: (
        'They circle the problem number so you can find it again.',
        '对方帮你圈了题号，回头翻起来方便。'
      ),
    ),
    (
      setup: (
        'Your study partner opens a shared outline after the last problem.',
        '对完最后一道题，学习搭子打开了一份共享提纲。'
      ),
      line: (
        'I organized the tricky bits by chapter. Can you check the last page?',
        '容易弄混的我按章节分了。最后一页你能帮我看看吗？'
      ),
      reply: ('Add your example to the outline', '把自己的例题补进提纲'),
      replyResult: (
        'The outline now has a worked example next to the rule everyone forgets.',
        '大家最容易忘的规则旁边，多了一道完整例题。'
      ),
      keep: ('Read through the last page', '把最后一页过一遍'),
      keepResult: (
        'You catch a mislabeled chapter before the file gets shared.',
        '文件发出去前，你发现了一处章节标错。'
      ),
    ),
    (
      setup: (
        'Five minutes before a quiz, your study partner closes the practice set.',
        '小测前五分钟，学习搭子把题册合上了。'
      ),
      line: (
        'Ask me the one you always get wrong. Then I will ask you mine.',
        '考我一道你老做错的。考完换我问你。'
      ),
      reply: ('Trade questions out loud', '轮流口头出题'),
      replyResult: (
        'You both remember the examples when the papers arrive.',
        '卷子发下来，你们都想起了刚才那两道例题。'
      ),
      keep: ('Use the old flash cards', '一起翻两张旧卡片'),
      keepResult: (
        'They find the card with the definition you keep mixing up.',
        '对方抽出一张卡，正好是你老弄混的定义。'
      ),
    ),
    (
      setup: (
        'End-of-term review takes over an entire library whiteboard.',
        '期末复习占满了图书馆一整面白板。'
      ),
      line: (
        'You explain this better than the slides. Want to start the review?',
        '这块你讲得比课件明白。等会儿复习你先讲？'
      ),
      reply: ('Lead with a worked example', '用一道例题开场'),
      replyResult: (
        'They take questions while you finish the diagram.',
        '你补完图，对方帮你接了同学的提问。'
      ),
      keep: ('Split the review into two parts', '把复习分成两段，各讲一半'),
      keepResult: (
        'You divide the board down the middle and start from opposite ends.',
        '你们把白板一分为二，从两头开始写。'
      ),
    ),
  ],
  'senior': [
    (
      setup: (
        'You pause at an unfamiliar academic building entrance.',
        '你在陌生的教学楼入口停了一下。'
      ),
      line: (
        'The room numbers go backward on the other side. Where are you headed?',
        '另一边的房间号是倒着排的。你找哪间？'
      ),
      reply: ('Ask them to show you the route', '请对方带你认一下路'),
      replyResult: (
        'You learn the shortcut and make it upstairs before class.',
        '你记住了近路，赶在上课前上了楼。'
      ),
      keep: ('Ask which staircase to take', '问该走哪边楼梯'),
      keepResult: (
        'They point past the courtyard to the quieter staircase.',
        '对方朝院子另一侧那条人少的楼梯指了指。'
      ),
    ),
    (
      setup: (
        'Your senior brings a folded copy of next term’s course list.',
        '学长学姐带来一张折过的下学期课表。'
      ),
      line: (
        'These two looked manageable on paper. Both projects were due on Friday.',
        '这两门看着都还好，结果项目全在周五交。'
      ),
      reply: ('Work through your timetable together', '一起过一遍备选课表'),
      replyResult: (
        'You spread the project deadlines across two different days.',
        '你把两门大作业错开，周五少压了一项。'
      ),
      keep: ('Mark the two project courses', '先把两门项目课标出来'),
      keepResult: (
        'They tell you where to find last term’s syllabi.',
        '对方告诉你上哪儿找上学期的课程大纲。'
      ),
    ),
    (
      setup: (
        'You find your senior crossing the quad with a printed application.',
        '你在广场碰到学长学姐，手上拿着一份打印的申请。'
      ),
      line: (
        'I kept my first draft. Want to see what I changed before sending it?',
        '第一稿我还留着。给你看看投出去之前改了哪几处？'
      ),
      reply: ('Compare the draft with the final version', '把初稿和定稿对照着看'),
      replyResult: (
        'One vague paragraph gives you a concrete idea for your own draft.',
        '看到那段空泛的自我介绍，你知道自己的稿子该怎么改了。'
      ),
      keep: ('Ask about one sentence in your draft', '只问自己稿子里卡住的一句'),
      keepResult: (
        'They read it and ask what you actually did on the project.',
        '对方看完问你，那次项目你具体做了什么。'
      ),
    ),
    (
      setup: (
        'During graduation photos, your senior saves you a place on the steps.',
        '拍毕业照那天，学长学姐在台阶上给你留了个位置。'
      ),
      line: (
        'When someone asks you for directions next year, show them our staircase.',
        '明年有人跟你问路，记得带人走咱们那条楼梯。'
      ),
      reply: ('Take a picture on the old route afterwards', '拍完再去老路上合个影'),
      replyResult: (
        'The second photo catches both of you laughing on the landing.',
        '第二张是在楼梯转角拍的，两个人都没忍住笑。'
      ),
      keep: ('Promise to pass on the shortcut', '答应把近路教给新同学'),
      keepResult: (
        'They wave you over just as the photographer counts down.',
        '摄影师开始倒数，对方招手叫你赶紧站过去。'
      ),
    ),
  ],
  'rival': [
    (
      setup: (
        'The lab printer drops two plots into the same tray.',
        '实验室打印机把你们的两张图吐进了同一个托盘。'
      ),
      line: (
        'These axes are the same. Why do our last points disagree?',
        '坐标轴都一样，最后一个点怎么差这么多？'
      ),
      reply: ('Run the same sample on both setups', '用同一份样本各跑一遍'),
      replyResult: (
        'One missing calibration step accounts for the difference.',
        '差异追到最后，原来有一步校准漏了。'
      ),
      keep: ('Compare your settings first', '先核对各自的参数'),
      keepResult: (
        'You copy both settings into the lab notebook for the next run.',
        '你们把两组参数都记进实验本，下次接着查。'
      ),
    ),
    (
      setup: (
        'The other team leaves a model running on the desk beside you.',
        '隔壁组在你旁边的工位上跑模型。'
      ),
      line: (
        'Your method wins on the easy set. Can it handle the noisy one?',
        '你这方法在简单样本上赢了。换成带噪声的那组呢？'
      ),
      reply: ('Set up one benchmark for both teams', '定一套两组都用的评测'),
      replyResult: (
        'The rankings flip on two samples and you both want to know why.',
        '有两个样本的排名对调了，两边都想弄清原因。'
      ),
      keep: ('Ask for their dataset split', '问对方怎么切的数据'),
      keepResult: (
        'They leave you the sample list and the random seed.',
        '对方把样本列表和随机种子一并留给你。'
      ),
    ),
    (
      setup: (
        'Before a poster session, your rival catches a swapped label on your chart.',
        '海报展示前，科研搭子发现你有两条图例写反了。'
      ),
      line: (
        'Fix it before the judges get here. Then you can check mine.',
        '评审来之前赶紧改。改完你也看看我的。'
      ),
      reply: ('Proofread each other’s posters', '互相看一遍海报'),
      replyResult: (
        'You catch a missing unit on theirs just before the display opens.',
        '开放前一分钟，你也找到了对方图上漏掉的单位。'
      ),
      keep: ('Correct your figure and thank them', '改好图，回头道谢'),
      keepResult: (
        'They hand you the tape for the replacement print.',
        '对方把胶带递过来，你刚好能贴上新图。'
      ),
    ),
    (
      setup: (
        'At the last lab meeting, both notebooks end up open on the same page.',
        '最后一次组会，你们的实验本翻到了同一个问题。'
      ),
      line: (
        'We both stopped at that result. Want to see where it goes together?',
        '咱们都做到这儿就停了。要不要一起把后面跑完？'
      ),
      reply: ('Outline a joint follow-up', '列一份共同的后续计划'),
      replyResult: (
        'You book the instrument once and divide the analysis.',
        '你们合订了一次仪器时段，再把分析各分一半。'
      ),
      keep: ('Share the results you already have', '先把各自已有的结果发过去'),
      keepResult: (
        'The two figures line up for the first time.',
        '两个人的图第一次在同一页对上了。'
      ),
    ),
  ],
  'mentor_club': [
    (
      setup: (
        'The last box of club supplies is still by the door after rehearsal.',
        '排练散场了，门边还剩一箱社团物料。'
      ),
      line: (
        'Can you grab the other end? The storage room is around the corner.',
        '能帮我抬另一头吗？拐个弯就是库房。'
      ),
      reply: ('Carry it over together', '一起把箱子抬过去'),
      replyResult: (
        'You learn where the club keeps the spare supplies.',
        '你顺便认了社团放备用物料的架子。'
      ),
      keep: ('Hold the storage-room door', '去帮忙把库房门撑住'),
      keepResult: (
        'They get the box through before the door swings shut.',
        '箱子刚推进去，门就自己弹回来了。'
      ),
    ),
    (
      setup: (
        'The organizer puts away the sign-in sheet after the event.',
        '活动结束，社团朋友把签到表收进夹子。'
      ),
      line: (
        'Were you the one who got the last group seated? Thanks for catching that.',
        '最后那拨人是你领进去的吧？幸好你看见了。'
      ),
      reply: ('Ask about the next event', '问问下次活动缺什么人'),
      replyResult: (
        'They send the schedule and offer you the check-in desk.',
        '对方发来排班，问你要不要负责签到台。'
      ),
      keep: ('Offer to help with cleanup again', '答应下回再帮忙收场'),
      keepResult: (
        'They hand you the last unopened drink from the cooler.',
        '对方从冰桶里捞出最后一瓶没开的饮料递给你。'
      ),
    ),
    (
      setup: (
        'Two names are missing from the rehearsal roster.',
        '彩排名单上有两个人还没到。'
      ),
      line: (
        'You know the flow by now. Can we switch the first two acts?',
        '流程你已经熟了。咱先把头两个节目换个顺序？'
      ),
      reply: ('Cue the second act first', '去给第二组发候场信号'),
      replyResult: (
        'The first group arrives just as the replacement act finishes.',
        '第二组刚下场，原来第一组的人就到了。'
      ),
      keep: ('Move the welcome speech forward', '先请主持人上台说开场'),
      keepResult: (
        'The extra minute gives both groups time to get ready.',
        '这多出来的一分钟，正好够两组准备妥当。'
      ),
    ),
    (
      setup: (
        'After the last showcase, the organizer opens a fresh planning folder.',
        '最后一场展示结束，社团朋友新建了一个策划文件夹。'
      ),
      line: (
        'Pick something you want to run next term. We can start with one small event.',
        '下学期挑一个你想做的吧。从一场小活动开始。'
      ),
      reply: ('Pitch a short lunchtime showcase', '提一个午休小展示'),
      replyResult: (
        'You put a ten-minute rehearsal on the calendar to see how it feels.',
        '你们先约了十分钟试排，看看做出来是什么样。'
      ),
      keep: ('Write a handover for next term’s team', '给下学期的伙伴写份交接'),
      keepResult: (
        'They add the sign-in template and pin the folder in the chat.',
        '对方补上签到模板，把文件夹钉在群置顶。'
      ),
    ),
  ],
  'crush': [
    (
      setup: (
        'You walk out of the Library under a strip of dusk orange and end up matching pace along the lakeside path.',
        '傍晚从图书馆出来时天边还留着一点橘色，你们顺路沿着湖边步道慢慢走，脚步不知不觉就对齐了。'
      ),
      line: (
        'Every time I run into you lately, the whole day feels a little brighter. Where do you usually sit before evening class?',
        '最近每次碰上你，感觉这一天都会顺一点。你晚课前一般都在哪儿待着呀？'
      ),
      reply: ('Tell them your usual seat and say to come find you', '告诉对方常坐的位置，顺口说下次来找你'),
      replyResult: (
        'They smile right away and promise to save the window seat with an outlet for you next time.',
        '对方眼睛一下亮了，笑着说那下回提前帮你把靠窗带插座的位置留好。'
      ),
      keep: ('Smile back and tell them to text anytime', '笑着说有空随时发消息碰面'),
      keepResult: (
        'A few minutes after parting, your phone lights up with a photo of the sunset they just took for you.',
        '分开没走几步，手机就亮了一下——是对方刚拍的湖边晚霞，配了句“给你看”。'
      ),
    ),
    (
      setup: (
        'An evening breeze drifts across Dayu Bay as you step outside; they press a warm cup of milk tea right into your hands.',
        '大渔湾傍晚的风有点凉，刚走出店门，对方把手里那杯还热着的奶茶塞进你手里。'
      ),
      line: (
        'Take a break from the timetable this weekend—just the two of us, a slow walk around the lake?',
        '周末别光顾着赶课表了，就咱们两个人，去大渔湾慢慢走一圈好不好？'
      ),
      reply: ('Say yes and keep Saturday evening just for them', '直接答应，把周六傍晚空给对方'),
      replyResult: (
        'They grin without trying to hide it and mark Saturday evening on their phone right in front of you.',
        '对方藏不住笑意，当场掏出手机把周六傍晚标上了记号，说早点去还能看日落。'
      ),
      keep: ('Tease that you will text the second deadlines clear', '笑着打趣说交完作业就第一时间找你'),
      keepResult: (
        'They laugh softly: “Deal—I’ll scout a nice spot ahead of time and wait for your message.”',
        '对方笑着应下来：“行，那我提前把湖边位置看好，等你忙完随时出发。”'
      ),
    ),
    (
      setup: (
        'A light rain starts as evening class lets out. Standing shoulder to shoulder under the eaves, you can catch the faint scent of laundry soap on their jacket.',
        '晚课散场时飘起细雨，教学楼屋檐下只剩你们并肩站着，肩膀挨得很近，能闻到对方外套上淡淡的洗衣液香味。'
      ),
      line: (
        'You already noticed I have been waiting outside before your class ends, didn’t you?',
        '其实你早就看出来，我最近总是在下课前专门等你了吧？'
      ),
      reply: ('Meet their eyes and admit you were looking forward to it too', '迎着对方的目光点头，说自己其实也一直在等'),
      replyResult: (
        'Their ears tint slightly pink as they tilt most of the umbrella over you: “Then I won’t pretend it’s a coincidence anymore.”',
        '对方耳尖微微发红，把伞撑开往你这边斜了大半：“那以后就不用装作顺路了。”'
      ),
      keep: ('Tug their sleeve lightly and suggest walking back together', '轻轻拉住对方衣袖，说先一起走回宿舍'),
      keepResult: (
        'Under one umbrella, both of your steps naturally slow down—neither of you is in any hurry to reach the dorm.',
        '雨不大，一把伞下两个人的步子不知不觉放得很慢，谁也没急着走到宿舍门口。'
      ),
    ),
    (
      setup: (
        'Warm streetlights shimmer across Dayu Bay at night. Halfway through the walk, their fingers slip naturally into yours.',
        '夜色下的大渔湾步道亮起一排暖黄路灯，散步到一半，对方很自然地伸手牵住了你的指尖。'
      ),
      line: (
        'Deal—no matter which deadline hits next, I’ll be waiting outside when your class ends.',
        '讲好了，以后不管赶哪门 DDL，下课我都来接你。'
      ),
      reply: ('Interlace your fingers with theirs and promise to wait for them too', '反手扣紧对方的手指，说下次换我提前在楼下等你'),
      replyResult: (
        'With a soft laugh, they tuck your hand into their coat pocket as you plan next week’s dinner spots.',
        '晚风吹过湖面，对方笑着把你的手揣进外套口袋，一路聊着下周想去吃的店。'
      ),
      keep: ('Squeeze their hand gently and smile', '轻轻捏了捏对方的手，笑着应了一声好'),
      keepResult: (
        'You linger for another half-lap by the water and agree to grab warm drinks together before tomorrow’s morning class.',
        '你们在湖边又多绕了半圈，临回宿舍前约好了明天早八前一起买热饮。'
      ),
    ),
  ],
  'crush_2': [
    (
      setup: (
        'Sharing a café table turns into an effortless chat that lasts until the ice in both cups has nearly melted.',
        '下午在咖啡厅拼桌赶各自的事，聊着聊着忘了时间，杯子里的冰块都快化完了。'
      ),
      line: (
        'I wrote two tracks on the back of this receipt for you. Next time we come here, your drink is on me.',
        '我在小票背面给你写了两首歌，写作业听特别顺。下次再来，这杯我请。'
      ),
      reply: ('Tuck the receipt away and trade playlists on the spot', '收好小票笑着说一言为定，当场交换歌单'),
      replyResult: (
        'On the walk back, you hit play on the first track right as their text arrives asking how you like it.',
        '回去路上戴上耳机点开第一首，屏幕里很快弹出对方问你喜不喜欢的消息。'
      ),
      keep: ('Thank them with a smile and save both tracks', '笑着道谢，把那两首歌存进收藏夹'),
      keepResult: (
        'They wave goodbye with a “same time next week,” glancing back once through the café glass.',
        '对方冲你挥手说下周同一时间见，推门出去时还隔着玻璃回头看了一眼。'
      ),
    ),
    (
      setup: (
        'In the evening breeze along the walkway, they wheel their bike slowly beside you as streetlights stretch your shadows.',
        '晚风里沿着步道慢慢走，对方推着单车故意放慢步子跟在你身侧，影子在路灯下拉得很长。'
      ),
      line: (
        'How do I always happen to run into you on the exact days I need cheering up?',
        '怎么每次我心情一般的时候，刚好就能撞见你？'
      ),
      reply: ('Joke that it’s good luck and suggest grabbing a warm drink', '笑着说是缘分，顺路去买杯热饮庆祝一下'),
      replyResult: (
        'You pick up two hot lattes at the corner shop and walk back to campus talking closer than ever.',
        '两人在路口小店买了两杯热拿铁，一路碰着杯走回校门，聊得比平时更近。'
      ),
      keep: ('Tell them softly they can just text you directly next time', '轻声说那以后心情不好可以直接发消息叫我出来'),
      keepResult: (
        'They stop the bike and look at you with a bright grin: “Careful—I’m definitely holding you to that.”',
        '对方停下车认真看着你笑：“这话你说了我可真当真了啊。”'
      ),
    ),
    (
      setup: (
        'Past nine after an event wraps, you share a cup of hot oden under the warm FamilyMart lights, neither of you eager to head back.',
        '活动散场后已经九点多，你们站在全家门口的暖光下分着一盒热关东煮，谁也没有先提回宿舍。'
      ),
      line: (
        'Maybe we can stop calling it a coincidence whenever we end up walking back together?',
        '要不以后这句“刚好顺路”，咱们就别找借口了吧？'
      ),
      reply: ('Nod with a smile and admit you never saw it as a coincidence', '笑着点点头，说本来就没把你当普通顺路'),
      replyResult: (
        'They let out a warm laugh and brush the back of your hand: “Then tonight officially counts as a date.”',
        '对方松了口气似的笑出声，伸手轻轻碰了碰你的手背：“那从今天起算正式约会。”'
      ),
      keep: ('Pop the last piece of radish into your mouth to hide a smile and tell them to ask earlier next time', '把最后一块白萝卜送入嘴掩饰着笑意，说下次早点约'),
      keepResult: (
        'They catch your smile with an unmistakable grin and lock in dinner and a walk for this weekend.',
        '对方一眼看穿，笑得藏不住得意，当场定下了这周末的晚饭和散步。'
      ),
    ),
    (
      setup: (
        'A rose-gold sunset washes over Dayu Bay. Sitting side by side on a lakeside bench, their fingers quietly hook around yours.',
        '周末傍晚的大渔湾落日把湖面染成粉金色，你们并排坐在水边长椅上吹风，对方的指尖悄悄勾住了你的手。'
      ),
      line: (
        'Just so we’re clear—half of your remaining weekends this term are officially mine.',
        '讲好了啊，这学期剩下的周末，有一半得归我。'
      ),
      reply: ('Lean in with a laugh and offer to count the other half too', '笑着靠过去一点，说那剩下一半也一起算上好了'),
      replyResult: (
        'They squeeze your hand tighter, and even the distant campus lights feel warmer in the evening air.',
        '对方笑着捏紧了你的手，晚风里连远处教学楼的灯光都显得格外温柔。'
      ),
      keep: ('Say yes and snap a photo of the sunset together', '笑着应下来，拍下湖面和牵在一起的手'),
      keepResult: (
        'They lean over to check the screen and murmur that it’s going straight to their lock screen.',
        '对方凑过来看着屏幕里的照片，小声说这张要直接设成锁屏壁纸。'
      ),
    ),
  ],
  'crush_3': [
    (
      setup: (
        'Leaving the study room at 10:30 p.m. in a drizzle, they spot you without an umbrella and quietly raise theirs over your head.',
        '晚上十点半从自习室出来外面下着小雨，对方看到你没带伞，就把伞撑到了你头顶。'
      ),
      line: (
        'One of my shoulders is fine—get something warm to drink upstairs, and I’ll see you tomorrow.',
        '淋湿一点没事，回寝记得喝点热的，明天见。'
      ),
      reply: ('Hand over a tissue for their damp shoulder and promise to return the favor', '递上纸巾帮对方擦掉肩上的雨滴，说下次换我送你'),
      replyResult: (
        'They pause for a beat, then smile softly as they take it: “Alright, I’ll remember that.”',
        '对方愣了一下，接过纸巾笑起来：“好，我记着了。”'
      ),
      keep: ('Thank them warmly and text once you’re upstairs', '轻声道谢，回寝后立刻发消息问对方到了没'),
      keepResult: (
        'Less than a minute later their reply pops up: “Just got in—get some rest.”',
        '不到一分钟对方就回了消息：“刚到，你也早点睡。”'
      ),
    ),
    (
      setup: (
        'You casually mentioned liking warm croissants a few days ago; today after break, a still-warm pastry bag and a folded note wait on your desk.',
        '前几天随口提过一次喜欢吃刚出炉的牛角包，今天课间回到座位，桌上竟多了一袋温热的面包和一张折好的小纸条。'
      ),
      line: (
        'Passed by while they were fresh—eat it warm so afternoon class feels easier.',
        '刚路过买的，趁热吃，下午上课别犯困。'
      ),
      reply: ('Snap a photo and tease that they secretly wrote it down', '拍了张照发给对方，笑着问是不是偷偷记在小本本上了'),
      replyResult: (
        'They reply right away with a shy sticker: “Just thought of you when I saw it—glad you like it.”',
        '对方很快回了个害羞的表情：“刚好看见就想起来了，喜欢吃就好。”'
      ),
      keep: ('Take a bite and send back a heartfelt thank-you', '咬了一口酥脆的牛角包，心里暖暖地回了一句谢谢'),
      keepResult: (
        'After class, they are waiting at the end of the hall with a warm lemon tea.',
        '下午下课时对方刚好在走廊尽头等你，递来一瓶温热柠檬茶。'
      ),
    ),
    (
      setup: (
        'After late-night study, the campus walkways are quiet. Under the lamps, they quietly switch to the windward side as you walk back.',
        '深夜自习结束，校园里几乎没人了。路灯下对方不动声色地换到了迎风那一侧。'
      ),
      line: (
        'I’m usually terrible at replying to texts, you know—except yours. I always open yours first.',
        '其实我平时挺懒得回消息的，但你发过来的每一条，我都会第一时间看。'
      ),
      reply: ('Smile softly and admit seeing their name pop up calms your day too', '轻轻笑起来，说每次看到你名字弹出来就会安心'),
      replyResult: (
        'They exhale softly and straighten your windblown collar, their eyes bright and unmistakable.',
        '对方轻轻呼出一口气，伸手替你理了理被风吹乱的衣领，眼神亮得藏不住。'
      ),
      keep: ('Step a little closer and say you’ll keep messaging no matter how late', '走近半步，说那以后不管多晚我都给你发消息'),
      keepResult: (
        'They murmur a quiet “always,” walking you all the way to the dorm card reader.',
        '对方轻声应了个“嗯”，一直把你送到楼下刷卡门前才挥手离开。'
      ),
    ),
    (
      setup: (
        'On a quiet evening before finals, you share a pair of earbuds on a sheltered bench outside the Library as dusk settles in.',
        '期末前的安静傍晚，你们坐在图书馆外避风的长椅上分着同一副耳机，天色一点点暗下来。'
      ),
      line: (
        'With you next to me, even Kunshan winters feel warm.',
        '有你在旁边，连昆山的冬天都觉得暖和多了。'
      ),
      reply: ('Put an arm around their shoulder and promise to spend every winter together', '轻轻揽住对方肩膀，说以后每个冬天都一起过'),
      replyResult: (
        'They smile, turn the volume down a notch, and stay close through the entire song.',
        '对方弯起眼睛把耳机音量调小了一格，安静地依偎着听完了一整首歌。'
      ),
      keep: ('Hold their hand to warm it and promise dinner right after exams', '握住对方的手暖在掌心，笑着说考完试一起去吃顿好的'),
      keepResult: (
        'They nod softly and trace a tiny, playful mark into your palm.',
        '对方轻轻点头，指尖在你掌心轻轻划了个只有你们懂的小记号。'
      ),
    ),
  ],
};
