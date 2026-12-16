# Re:DKU · 从零开始的 DKU 生活 · DKU Life from Zero

[**网页版即玩 · Play online**](https://re-dku.guyong.site/) · [中文](#中文) · [English](#english) · [GitHub Releases](https://github.com/guyong1449/Re0-DKU-Campus-Life/releases) · [教授角色包仓库](https://github.com/guyong1449/dku-faculty-campuspacks)

<p align="center">
  <img src="docs/images/campus-home.png" width="340" alt="游戏首页与图书馆场景">
  <img src="docs/images/campus-activities.png" width="340" alt="每周属性与活动列表">
</p>

<a id="中文"></a>
## 中文

你说的对，但是《从零开始的 DKU 生活》是一款连续熬穿七天肝出来的校园模拟游戏，顺便也是我们 CS-306 Operating Systems 的 Final Project。

你将在游戏里扮演一位名叫「大一新生」的神秘角色，从迎新周开始，在自由的 7 周或 24 周里认识性格各异、能力也完全不一样的同学和教授。

平时可以跟他们一起去大渔湾干饭、抢课、卷 GPA、做科研、打电竞、当主播，或者靠几件装备把精力条玩成电表倒转，把校园日常过成一场酣畅淋漓的卫戌协议。

玩着玩着，你还会逐渐发现「傲慢、强欲、怠惰、虚饰、暴食、愤怒、嫉妒」七条神秘 IF 线的真相。略微借用了一些《Re:从零开始的异世界生活》的 IF 线概念，不过剧情还是比较现实的，毕竟期末周的 DDL 有时候比异世界还吓人，事到如今请大家都去看 Re0 IF 线好吗。

一句话概括玩法，大概是 **模拟人生 + 轻爬塔肉鸽叠层 + 轻剧情多结局**。

想快速爽一局可以开 **7 周速通**，想从大一迎新一路打到大三上可以就选 **24 周完整模式**；7 周通关后的存档还能直接顺延进 24 周接着玩。

### 下载与运行

[打开网页版](https://re-dku.guyong.site/)就能玩，手机和电脑都可以。存档和图库保存在当前浏览器里。

Android 版可以从 [Releases](https://github.com/guyong1449/Re0-DKU-Campus-Life/releases) 下载 APK。也可以用 Flutter 3.32.8 运行源码。

```sh
cd flutter_app
flutter pub get
flutter run
```

### 捏人、照片识别与教授角色包

网页版内置 27 个学科的 239 位教授。选课时点「指定教授」就能搜姓名或学科。也可以去「人物 → 教授」查找老师，发一封游戏内邮件。等你们认识或上过课，老师才会出现在人物列表里。

开局或者玩到一半，随时都能进捏人工作室。发色、肤色、眼睛、上衣、领口、书包 6 个部位可以分开调色，发型、胡须、眼镜和穿搭随便换，角色卡的「主色 / 辅色 / 高光」三色板也能用 360° 色环自己挑。

也可以导入照片或立绘，裁出 `1:1` 头像和 `3:4` 半身像。网页版在本地分析图片，用游戏里的发型、衣服和配色绘制小人。Android 还支持人脸定位和特征检测。原图偏黄或太暗时，可以先用自动白平衡、灰白吸管和曝光微调校色。

人物簿里的同学和教授全都能改，改好的角色也能打包成 `.campuspack` 分享给朋友。

我们还按 DKU 官方师资目录整理了一套分专业角色包仓库 [dku-faculty-campuspacks](https://github.com/guyong1449/dku-faculty-campuspacks)，收了 239 位教研人员，拆成 27 个专业的 `.campuspack`（带头像、半身立绘和生成好的小人）。下载并解压后，在游戏里进「人物 → 批量图库 → 导入角色包」，选对应专业的 `.campuspack` 就能直接导入。

<p align="center">
  <img src="docs/images/character-studio.jpg" width="340" alt="捏人界面的穿搭选项">
</p>

### 87 个校园场景、76 种动画与图片导出

从 IB、AB、图书馆、CCTE/CCTW、教授办公室、体育馆到大渔湾和宿舍客厅，游戏里一共做了 **87 个校园场景** 和 **76 种角色动画**，撑起几百个校园事件，中间还会穿插抢课、找东西、试音、实验室核对这些小互动。

打开休息厅之后，场景、同屏人物（最多拉 3 位伙伴，旁边还会随机溜达校园小猫）、动作、表情和小人特效都能分开单选，想拉哪位教授或同学去哪个角落摆拍都行。

打出来的场景画面和结局都能直接导出成 PNG 图片，支持单张卡片、长图和批量导出，留作纪念或者发群里整活都很方便。

<p align="center">
  <img src="docs/images/scene-workshop.jpg" width="340" alt="场景与动画工坊">
</p>

### 轻肉鸽叠层与电表倒转

每周商店能买装备、锁货留到下周，还能凑不同道具的羁绊。

连续在任务板做行动会叠起 `Combo`（连击），连击越高，`Spark`（灵感暴击）的触发率、收益倍率和精力返还就越高；`Spark` 本身也带保底，连续没触发或者精力见底时概率都会往上抬，一旦暴击不仅当次收益翻倍，还必掉一件道具。

等后期装备和 `Combo` 把 `Spark` 概率堆过 `100%`，多出来的部分会按 `1:1` 转成额外倍率；再配上回精力装备，干一次活返还的精力比扣掉的还多，精力条就直接开始倒转。

### 20 个结局、七条 IF 线与并发设计

游戏里一共写了 20 个结局，包括 9 条常规路线（GPA、多教授科研、社交、兼职、恋爱等）和 11 条隐藏 IF 与彩蛋路线（涵盖七条 IF 线，以及电竞、直播、旅行、AI 等结局）。每局打完都会生成一张能切表情的结局海报和完整生涯报告，平时也支持本地自动存档和 Android 备份导入导出。

作为 CS-306 操作系统课程项目，游戏把工作分成四类。主 isolate 处理输入和渲染，常驻的 `ClockIrqIsolate` 每秒发来一次计时消息。每次提交操作时，`SchedulerWorker` 在存档副本上计算结果，随后 `StorageWorker` 写入存档。两个 worker 都按需启动，保存成功后界面才显示新结果。

网页版在每次行动结算后自动保存。换设备时，在原设备首页点「导出存档」，把 JSON 文件传到新设备，再点「导入存档」。导入会替换当前浏览器的全部存档和游戏设置。自定义立绘请单独导出为 `.campuspack` 角色包。

<a id="english"></a>
## English

You're right, but *DKU Life from Zero* is an offline campus life simulation game built with Flutter over seven straight sleepless nights, and also our CS-306 Operating Systems Final Project.

You play as a mysterious character named "Freshman," starting from Orientation Week and spending 7 or 24 free-form weeks getting to know classmates and professors with distinct personalities and perks.

Grab meals at Dayu Bay, fight for courses, grind GPA, do research, play esports, start streaming, or stack gear until your Energy bar literally runs backward.

Along the way, your choices gradually uncover the truth behind seven hidden IF routes: Pride, Greed, Sloth, Vainglory, Gluttony, Wrath, and Envy. They borrow a bit from *Re:ZERO*'s IF stories, though the writing stays grounded in campus reality, where finals-week deadlines can hit harder than any fantasy curse (seriously, please go read the *Re:ZERO* IF routes).

In short, it's **life sim + light roguelike build-stacking + branching endings**. Pick the **7-week sprint** for a quick run or the **24-week campaign** from Orientation to Junior Fall, and any finished 7-week save can carry straight into 24-week mode.

### Download & Run

[Play in your browser](https://re-dku.guyong.site/) on desktop or mobile. Saves and portraits stay in this browser.

Download the latest Android APK from [Releases](https://github.com/guyong1449/Re0-DKU-Campus-Life/releases), or run the source with Flutter 3.32.8.

```sh
cd flutter_app
flutter pub get
flutter run
```

### Character Studio, Photo Import & Faculty Packs

The web edition includes 239 faculty members across 27 disciplines. Search by name or subject when assigning a course instructor, or open **People → Faculty** to send an in-game email. Professors join your contacts once you meet them or attend their class.

Open the Character Studio at the start or anytime mid-run to tune hair, skin, eyes, top, collar, and bag colors independently alongside hairstyles, facial hair, glasses, outfits, and a 3-color card theme (`Primary / Accent / Glow`) with a 360° color wheel.

Import a photo or illustration and crop a `1:1` avatar and a `3:4` bust. The web edition analyzes the image locally and draws a sprite using the game's hairstyles, outfits, and colors. Android also supports automatic face and feature detection. If the source photo is too warm or dark, you can fix it first with Auto White Balance, a gray/white eyedropper, and exposure tuning.

Every classmate and professor in the roster can be customized or exported as a `.campuspack` bundle. We also put together a separate faculty pack repo at [dku-faculty-campuspacks](https://github.com/guyong1449/dku-faculty-campuspacks) covering 239 DKU faculty members across 27 disciplines as ready-to-import `.campuspack` files, loadable via **Contacts → Portrait Library → Import Portrait Pack**.

### 87 Scenes, 76 Animations & Image Export

Across IB, AB, Library, CCTE/CCTW, faculty offices, the gym, dorm lounges, and Dayu Bay, the game packs **87 campus scenes** and **76 character animations** driving hundreds of events alongside mini-interactions like course registration, item hunts, auditions, and lab checks.

In the Lounge Studio, you can pick **Scenes, Cast (up to 3 partners + roaming campus cats), Actions, Moods, and Chibi FX** independently to stage any photo op you want.

Unlocked scene moments and endings can also be exported straight to PNG images as cards, long posters, or batch exports for easy sharing.

### Light Roguelike Builds & Infinite Energy Loops

Shop weekly for gear, lock items for next week, and trigger synergies. Chaining Task Board actions builds **`Combo`**, which raises **`Spark`** trigger rate, reward multipliers, and Energy refunds. **`Spark`** also has miss-streak pity and low-Energy comeback bonuses, doubling gains and guaranteeing an item drop whenever it lands.

Once gear and `Combo` push Spark chance past `100%`, overflow converts `1:1` into extra multiplier; paired with Energy-refund items, late-game builds give back more Energy than they spend.

### 20 Endings, Seven IF Routes and Concurrency

The game features 20 endings in total: 9 standard routes (GPA, multi-professor research, social, part-time gigs, romance) and 11 hidden IF and easter-egg routes (all seven IF lines plus esports, streaming, travel, and AI). Each run wraps up with an expression-switchable ending poster and full career report, backed by local auto-save and Android backup import/export.

The main Dart isolate handles input and rendering. A resident `ClockIrqIsolate` sends a timer message every second. When you submit a choice, `SchedulerWorker` calculates the outcome on a copy of your game. Then `StorageWorker` saves it. Both workers run on demand. The UI shows the new result once the save succeeds.

The web edition saves each action in the current browser. To switch devices, choose **Export saves** on the home screen, transfer the JSON file, then choose **Import saves** on the new device. Importing replaces all saves and game settings in this browser. Export custom portraits separately as a `.campuspack` file.

## 美术立绘与开源参考署名 · Credits & References

- **角色立绘（わたおきば / Wataokiba）**：[主页](https://wataokiba.net/) · [使用条款](https://wataokiba.net/%E5%88%A9%E7%94%A8%E8%A6%8F%E7%B4%84/) · [署名明细](flutter_app/assets/ui/WATAOKIBA-credits.txt) · [立绘对照表](docs/WATAOKIBA-portraits.md)
- **教授角色包仓库**：[dku-faculty-campuspacks](https://github.com/guyong1449/dku-faculty-campuspacks)（239 位官方师资 · 27 个专业 `.campuspack`）
- **音频与字体**：[音频署名](flutter_app/assets/audio/CREDITS.md) · [Noto Serif SC / CampusTitle 许可](flutter_app/assets/fonts/CampusTitle-OFL.txt)
- **开源与校园资料**：[Flutter Casual Games Toolkit](https://github.com/flutter/games/blob/main/templates/card/README.md) · [DKU AMCS 专业要求](https://ugstudies.dukekunshan.edu.cn/majors/applied-mathematics-and-computational-sciences-with-tracks-in-computer-science-and-mathematics/) · [DKU Hub](https://dkuhub.dku.edu.cn/) · [DKU 学分与 PE 政策](https://ugstudies.dukekunshan.edu.cn/academic-policies-and-procedures/)
- **仓库文档**：[WATAOKIBA 立绘对照](docs/WATAOKIBA-portraits.md) · [场景动画与表情索引](docs/场景动画与人物表情索引.md) · [历史归档](docs/archive/)
