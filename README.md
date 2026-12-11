# Re:DKU · 从零开始的 DKU 生活 · DKU Life from Zero

[中文](#中文) · [English](#english) · [GitHub Releases](https://github.com/guyong1449/Re0-DKU-Campus-Life/releases)

---

<a id="中文"></a>
## 中文

你说的对，但是《从零开始的 DKU 生活》是一款连续熬穿好几个夜做出来的 CS-306 Operating Systems Final Project，用 Flutter 写成的离线校园模拟游戏。

你将扮演一位大一新生，从迎新周踏入昆山杜克校园。在 7 周快局或 24 周完整历程里，你可以捏出自己想要的主角、导入真人或二次元立绘、定制教授和同学的外观，跟他们一起大渔湾干饭、抢课、刷 GPA、跑多教授科研、打电竞、当主播，甚至靠装备与羁绊把精力条玩成电表倒转。谁不想把校园日常活成一场酣畅淋漓的卫戌协议呢？

与此同时，你的每一次选择也在悄悄推开七条隐藏 IF 线的大门：傲慢、强欲、怠惰、虚饰、暴食、愤怒与嫉妒。灵感借鉴了《Re:从零开始的异世界生活》的 IF 线设定，只是这次没有异世界，只有 DKU，以及一些比期末周 DDL 还要让人纠结的抉择。

### 获取与运行

前往 [Releases](https://github.com/guyong1449/Re0-DKU-Campus-Life/releases) 下载最新 Android APK，或在本机用 Flutter 3.32.8 运行：

```sh
cd flutter_app
flutter pub get
flutter run
```

### 核心玩法与新特性

一句话概括：**校园模拟人生 + 轻量肉鸽装备构筑 + 真人/立绘识别捏人 + 多结局剧情。**

**1. 7 周快局与 24 周完整学程**

想快速打一轮可以选择 7 周模式；想从大一迎新一路体验到大三上（横跨十个 Session、多门真实专业课表与学分要求），就开 24 周完整模式。7 周通关后的存档还能直接顺延进 24 周，不用推倒重来。

**2. 21 位内置角色、真人照智能识别与统一捏人工作室**

游戏内置 21 个独立可选立绘（黑发与白发浴衣男生、女生各自独立成角），覆盖日常便服、学院制服、正装、病号服与和风浴衣。

更进一步，开局和游玩途中都能随时打开**人物与教授/同学定制工作室**（`立绘 | 调色 | 发型 | 穿搭 | 配饰 | 资料` 六大标签页）：

- **智能人脸识别与小人生成**：不管是给主角换脸，还是在人物簿里识别并定制**教授与同学**，导入任意真人照片或立绘后，系统都会自动框选 `1:1` 头像与 `3:4` 半身裁切区，提取肤色、发色、瞳色、衣着、眼镜与胡须特征，一键生成配套的像素小人。
- **照片级校色与主题三色板**：针对真人照片提供**自动白平衡**、**吸管选灰白参考点**与**曝光亮度微调**；同时自动提取「主色 / 辅色 / 高光」三色主题，直接驱动人物卡片、星芒背景与界面高亮，也能在裁切页或「调色」页用 360° 色环和预设色板随时手动微调。
- **6 部位全自由调色与换装**：支持发色、肤色、眼睛、上衣、领口、书包 6 个区域独立调色，搭配多种发型、胡须、眼镜框、服装与背包；卡片顶部直接复用主界面动态预览（左栏点名字和性别/自定义称呼，右侧半身立绘点击触发互动特效，旁侧还有小人实时漫步）。
- **教授映射与 `.campuspack` 分享**：人物簿支持按专业包一键映射教授槽位，也能把定制好的整套同学与教授外观打包成 `.campuspack` 文件分享给朋友。

**3. 50+ 校园舞台、80+ 动画与自由摄影棚（Lounge Studio）**

从 IB、AB、图书馆、CCTE/CCTW、教授办公室、体育馆到大渔湾与宿舍客厅，游戏实装了 50 多个校园舞台与 80+ 角色动画，附带抢课、寻物、试音、实验室核对等场景小互动。

在休息厅摄影棚里，**场景、人物（最多 3 人 + 校园小猫）、动作、表情与特效 5 个维度完全解耦**，想把哪位教授和同学拉进哪个场景、摆什么表情和特效都能自由编排。

**4. 每周商店、Combo 连击、Spark 暴击与电表倒转**

每周商店支持购买装备、锁定商品留到下周，还能凑出不同道具羁绊。连续完成任务板行动会叠加 **`Combo`（任务连击）**，提升触发率、倍率与精力返还；**`Spark`（灵感暴击）** 自带连空保底与低精力“越困越醒”加成，触发即放大收益并必掉道具。当 `Spark` 概率突破 100%，超出部分按 `1:1` 转为额外倍率，中后期合理构筑就能跑出“单次返还精力大于消耗”的电表倒转循环。

**5. 20+ 结局、七条隐藏 IF 线与 4-Isolate OS 架构**

除了 GPA、多教授科研、社交、兼职与恋爱线，你还能解锁七条隐藏 IF 线以及电竞、直播、旅行、AI 等彩蛋结局。每轮结束可生成带表情切换的结局海报与详细生涯报告，并支持本地自动存档与 Android 备份导入导出。

作为 CS-306 操作系统课程项目，应用底层采用 **4-Isolate 并发架构**（`Root` UI 渲染、`SchedulerWorker` 回合调度、`StorageWorker` 持久化读写、`ClockIrqIsolate` 独立时钟中断驱动游玩计时），并在游戏内提供实时 Isolate 状态监视器。

---

<a id="english"></a>
## English

You're right, but *DKU Life from Zero* is a CS-306 Operating Systems Final Project built over several sleep-deprived nights with Flutter—an offline campus life simulation game set at Duke Kunshan University.

Starting from Orientation Week as a freshman, you can play a brisk 7-week sprint or a full 24-week campaign across ten academic sessions. Customize your character, import real photos or illustrations for yourself, classmates, and professors, grab meals at Dayu Bay, race for courses, chase GPA, join multi-professor research, play esports, start streaming, or build equipment synergies until your Energy bar literally runs backward.

At the same time, your everyday choices quietly unlock seven hidden IF routes—Pride, Greed, Sloth, Vainglory, Gluttony, Wrath, and Envy—inspired by *Re:ZERO*, except there is no other world to escape to, only DKU and choices harder than finals week.

### Download & Setup

Grab the latest Android APK from [Releases](https://github.com/guyong1449/Re0-DKU-Campus-Life/releases), or run locally with Flutter 3.32.8:

```sh
cd flutter_app
flutter pub get
flutter run
```

### What's Inside

In short: **campus life simulation + roguelike equipment builds + smart portrait/photo recognition + branching endings.**

**1. 7-Week Sprint & 24-Week Full Campaign**

Play a quick 7-week semester or a 24-week journey from Freshman Orientation to Junior Fall across 10 sessions and authentic DKU degree tracks. Finished 7-week saves can continue seamlessly into 24-week mode without restarting.

**2. 21 Built-In Looks, Smart Photo Recognition & Unified Character Studio**

Choose from 21 built-in character looks (with separate dark-haired and white-haired yukata characters) spanning casual wear, uniforms, formal attire, hospital gowns, and traditional outfits.

Both the protagonist and **every classmate and professor in the directory** share a unified 6-tab **Character & Faculty Studio** (`Portrait | Colors | Hair | Outfit | Gear | Info`):

- **Face Detection & Auto Chibi Generation**: Import any photo or portrait and the local detector automatically frames `1:1` avatar and `3:4` bust crops, extracts skin tone, hair, eyes, outfit color, glasses, and facial hair, and generates a matching chibi sprite.
- **Photo Calibration & Editable 3-Color Theme**: Real photos get **Auto White Balance**, a **Gray/White Reference Eyedropper**, and **Exposure (EV)** tuning. The cropper extracts a **Primary / Accent / Glow** palette that powers card backdrops and burst FX, and you can fine-tune all three colors anytime with the 360° color wheel or swatches in either the cropper or the `Colors` tab.
- **6-Region Coloring & Live Home-Style Preview**: Customize hair, skin, eyes, top, collar, and bag colors independently alongside hairstyles, facial hair, glasses, outfits, and bags. The pinned preview card reuses the home profile layout—tap the name or gender/pronoun pills on the left, tap the interactive half-portrait on the right for FX, and watch the chibi roam beside it.
- **Professor Mapping & `.campuspack` Sharing**: Map professor slots from major packs in one tap, or export and share custom classmate and professor rosters as `.campuspack` bundles.

**3. 50+ Animated Campus Stages & Decoupled Lounge Studio**

Explore IB, AB, Library, CCTE/CCTW, faculty offices, the gym, dorm lounges, and Dayu Bay across 50+ stages and 80+ animations, complete with inline mini-interactions like course registration, item hunts, auditions, and lab checks. In the Lounge Studio, **Scenes, Cast (up to 3 characters + campus cats), Actions, Moods, and FX** are fully decoupled for free-form staging.

**4. Weekly Shop, Combo, Spark & Energy Loops**

Buy gear in the weekly shop, lock offers for next week, and trigger synergies. Chaining Task Board actions builds **`Combo`**, boosting trigger odds, multipliers, and Energy refunds. **`Spark`** (with miss-streak pity and low-Energy `Bounce Back`) amplifies positive gains and guarantees an item drop; Spark chance above `100%` converts `1:1` into extra multiplier, enabling late-game builds that refund more Energy than they spend.

**5. 20+ Endings, Seven IF Routes & 4-Isolate OS Architecture**

Pursue GPA, multi-professor research, social bonds, part-time work, romance, seven hidden IF routes, and special endings (*Queue Up*, *Galaxy Railway*, *Wander*, *Advent*), complete with expression-switchable ending posters, career reports, and Android save backup. Under the hood, the app runs on a **4-Isolate OS architecture** (`Root`, `SchedulerWorker`, `StorageWorker`, and `ClockIrqIsolate`) observable in the in-game Live Isolate Monitor.

---

## 美术立绘与开源参考署名 · Credits & References

- **角色立绘（わたおきば / Wataokiba）**：[主页](https://wataokiba.net/) · [使用条款](https://wataokiba.net/%E5%88%A9%E7%94%A8%E8%A6%8F%E7%B4%84/) · [署名明细](flutter_app/assets/ui/WATAOKIBA-credits.txt) · [立绘对照表](docs/WATAOKIBA-portraits.md)
- **音频与字体**：[音频署名](flutter_app/assets/audio/CREDITS.md) · [Noto Serif SC / CampusTitle 许可](flutter_app/assets/fonts/CampusTitle-OFL.txt)
- **开源与校园资料**：[Flutter Casual Games Toolkit](https://github.com/flutter/games/blob/main/templates/card/README.md) · [DKU AMCS 专业要求](https://ugstudies.dukekunshan.edu.cn/majors/applied-mathematics-and-computational-sciences-with-tracks-in-computer-science-and-mathematics/) · [DKU Hub](https://dkuhub.dku.edu.cn/) · [DKU 学分与 PE 政策](https://ugstudies.dukekunshan.edu.cn/academic-policies-and-procedures/)
- **仓库文档**：[WATAOKIBA 立绘对照](docs/WATAOKIBA-portraits.md) · [场景动画与表情索引](docs/场景动画与人物表情索引.md) · [历史归档](docs/archive/)
