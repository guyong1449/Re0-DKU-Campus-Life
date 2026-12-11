# Re:DKU · 从零开始的 DKU 生活 · DKU Life from Zero

[中文](#中文) · [English](#english) · [GitHub Releases](https://github.com/guyong1449/Re0-DKU-Campus-Life/releases)

---

<a id="中文"></a>
## 中文

你说的对，但是《从零开始的 DKU 生活》是连续熬穿了一周做出来的 CS-306 Final Project，一款使用 Flutter 开发的离线校园模拟游戏。

你将扮演一位「大一新生」，从迎新周开始自己的 DKU 生活。在接下来的 7 周快局或 24 周完整流程里，你可以自定义主角名字、性别与代词，邂逅性格各异、自带被动能力的同学和教授，跟他们一起干饭、卷 GPA、跑多教授科研、打电竞、当主播，甚至靠装备把精力条玩成电表倒转，谁不想酣畅淋漓地活成一场卫戌协议！

除此之外，你的日常选择还会悄悄推开七条神秘 IF 线的大门：傲慢、强欲、怠惰、虚饰、暴食、愤怒和嫉妒。借鉴了一点《Re:从零开始的异世界生活》的 IF 线概念，不过这次没有异世界，只有 DKU，以及一些可能比小说里还复杂的选择。

美术素材非常丰富，内含 100+ 事件、80+ 动画，可以从立绘触发各种小表情，剧情里也不要错过各种小人的互动呀！

### 获取与运行

前往 [Releases](https://github.com/guyong1449/Re0-DKU-Campus-Life/releases) 下载最新 Android APK，或在本机用 Flutter 3.32.8 运行：

```sh
cd flutter_app
flutter pub get
flutter run
```

### 玩法一览

一句话概括：**模拟人生 + 轻量肉鸽装备构筑 + 校园剧情 + 多结局。**

**1. 7 周快局与 24 周完整流程**

想快速体验可以选择 7 周模式，一学期很快就能打完；如果想从大一一路玩到大三上，则可以选择 24 周模式，覆盖十个 Session。

另外，7 周模式结束后的存档可以继续顺延到 24 周，不需要重新开档。毕竟有些事情，七周可能真的不够。

**2. 21 个内置角色、真人照片导入与小人定制**

目前内置了 21 个独立可选人物立绘（黑发与白发浴衣男生、女生各自独立成角），涵盖现代便服、校园制服、正式服装、病号服和和风、浴衣等造型。

开局和游玩途中都可以随时换人，并支持**导入个人照片或立绘**（自动人脸框选、白平衡矫正与肤色吸附），自动生成对应的小人。小人还支持自定义发型、胡须、眼镜、肤色、卫衣、外套和围巾；人物簿里的同学和教授也支持改名、换装与导入，还能通过 `.campuspack` 打包分享。

**3. 50+ 校园场景与实时动画**

从上课、大渔湾干饭、夜跑、琴房、社团排练，到在办公室当 Student Worker，目前已经设计了 50 多个校园舞台与 80+ 动画！我是说这个真的可爱，不觉得吗！

不同事件会通过小人动画实时演出，针对不同场景也设计了抢课、寻物、试音、实验室核对等等各种小互动。

**4. 每周商店、Combo、Spark 与电表倒转**

每周都会有商店，可以购买装备、锁定商品留到下周，还可以通过装备组合和道具触发不同羁绊。

任务板上的连续行动可以积累 **`Combo`（任务连击）**，叠层后提升触发概率、倍率与精力返还，并设有阶段里程碑奖励。另外还有 **`Spark`（灵感暴击）** 系统（含连空保底与低精力“越困越醒”加成），触发后放大正向收益并必掉 1 件道具。

`Spark` 概率超过 100% 后，还会按照 `1:1` 转换成额外倍率。到了中后期，合理搭配装备、朋友被动、成就和道具，就有机会实现单次返还精力超过消耗的效果，简单来说就是电表倒转！

**5. 20+ 结局、七条隐藏 IF 线与存档备份**

除了常规的校园生活结局，还有 GPA、多教授科研、社交、兼职、校园恋爱等不同发展方向，每位朋友也都有自己的被动加成与专属邀约剧情。

此外你将逐步发掘「傲慢、强欲、怠惰、虚饰、暴食、愤怒、嫉妒」七条神秘 IF 线的真相，还有一些致敬别的作品的特殊结局，总感觉现实里的选择比小说里充满戏剧化的抉择还要困难呢！

每次结束游戏后，都可以导出生成对应的结局海报和生涯报告，记录这一轮的经历；游戏同时支持本地自动存档与 Android 端存档备份导入导出。

---

<a id="english"></a>
## English

You're right, but *DKU Life from Zero* is actually my CS-306 Final Project, built over one rather sleep-deprived week. It's an offline campus life simulation game developed with Flutter.

You play as a freshman starting from Orientation Week. Over a 7-week sprint or a 24-week campaign, you can customize your name, gender, and pronouns, meet classmates and professors with distinct passives and personalities, grab meals at Dayu Bay, chase GPA, join multi-professor research, play esports, start streaming, and get involved in all sorts of campus activities.

And of course, college life isn't just about studying. You can buy equipment from the weekly shop, build synergies, use items, and chain actions together until your energy system starts behaving in rather questionable ways. By the late game, you might even find builds that give back more energy than they cost.

Who wouldn't want to turn their campus life into a full-blown Garrison Protocol?

Your everyday decisions also gradually unlock seven hidden IF routes: Pride, Greed, Sloth, Vainglory, Gluttony, Wrath, and Envy. They're inspired by the IF routes of *Re:ZERO*, except this time there's no other world to escape to. Just DKU, and some surprisingly complicated college life decisions.

### Download & Setup

Grab the latest Android APK from [Releases](https://github.com/guyong1449/Re0-DKU-Campus-Life/releases), or run locally with Flutter 3.32.8:

```sh
cd flutter_app
flutter pub get
flutter run
```

### What's Inside

In short: **campus life simulation + roguelike equipment builds + branching stories and multiple endings.**

**1. Two Game Modes: 7 Weeks or 24 Weeks**

Choose a quick 7-week run or a longer 24-week campaign covering ten academic sessions, from Freshman year to Junior Fall.

Finished 7-week saves can also be continued into the 24-week mode, so there's no need to start over.

**2. 21 Built-In Characters, Custom Photo Import & Chibi Editor**

There are 21 independent built-in character options (including separate dark-haired and white-haired yukata characters), spanning casual outfits, campus uniforms, formal clothing, hospital wear, and traditional Japanese outfits.

You can switch characters mid-run, tap the large portrait for dynamic expressions, or **import your own photos and portraits** (with automatic face detection, white balance, and skin-tone snapping) to generate matching chibi sprites. You can also customize hair, facial hair, glasses, skin tone, hoodies, coats, and scarves, rename or restyle classmates and professors in the directory, and share sets as `.campuspack` files.

**3. 50+ Animated Campus Scenes**

From classes, Dayu Bay dinners, and night runs to music rooms, club rehearsals, and Student Worker shifts, the game features more than 50 campus stages and 80+ animations.

Events play out through animated chibi characters, with inline micro-interactions such as course registration, item searches, and music auditions.

**4. Weekly Shop, Combo, Spark & Energy Loops**

Every week comes with a shop where you can purchase equipment, lock items for the following week, and combine different gear and items to trigger synergies.

Chaining Task Board actions builds **`Combo`**, increasing trigger chance, multiplier, Energy refunds, and milestone rewards. The **`Spark`** system (including miss-streak pity and low-Energy `Bounce Back`) multiplies positive gains and guarantees an item drop.

Spark chance above 100% converts at a `1:1` ratio into additional multiplier. With the right late-game combinations of gear, friend passives, and items, you can build setups that refund more Energy than they consume.

**5. 20+ Endings, Seven Hidden IF Routes & Save Backup**

There are multiple ways to shape your college life, including GPA, multi-professor research, social life, friend passives, part-time jobs, and campus relationships, alongside seven hidden IF routes and several special endings:

- Esports: *Queue Up*
- Streaming: *Galaxy Railway*
- Travel: *Wander*
- AI: *Advent*

At the end of each run, the game generates an illustrated ending poster and a career report summarizing your journey, with local auto-save and Android save backup import/export.

---

## 美术立绘与开源参考署名 · Credits & References

- **角色立绘（わたおきば / Wataokiba）**：[主页](https://wataokiba.net/) · [使用条款](https://wataokiba.net/%E5%88%A9%E7%94%A8%E8%A6%8F%E7%B4%84/) · [署名明细](flutter_app/assets/ui/WATAOKIBA-credits.txt) · [立绘对照表](docs/WATAOKIBA-portraits.md)
- **音频与字体**：[音频署名](flutter_app/assets/audio/CREDITS.md) · [Noto Serif SC / CampusTitle 许可](flutter_app/assets/fonts/CampusTitle-OFL.txt)
- **开源与校园资料**：[Flutter Casual Games Toolkit](https://github.com/flutter/games/blob/main/templates/card/README.md) · [DKU AMCS 专业要求](https://ugstudies.dukekunshan.edu.cn/majors/applied-mathematics-and-computational-sciences-with-tracks-in-computer-science-and-mathematics/) · [DKU Hub](https://dkuhub.dku.edu.cn/) · [DKU 学分与 PE 政策](https://ugstudies.dukekunshan.edu.cn/academic-policies-and-procedures/)
- **仓库文档**：[WATAOKIBA 立绘对照](docs/WATAOKIBA-portraits.md) · [场景动画与表情索引](docs/场景动画与人物表情索引.md) · [历史归档](docs/archive/)
