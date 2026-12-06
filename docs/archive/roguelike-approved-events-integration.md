# Roguelike 定稿接入清单

分支：`feat/roguelike-galgame-v3`。范围为定稿第二部分 40 条和随后追加的 6 条；另外 42 条日常文案及旧 R10.1 不在本轮覆盖范围。零新增外部依赖，未增加首页按钮或轮换槽位。

- 原文给了检定属性，没有为每个检定单独规定胜率。它们使用项目既有基础胜率与属性公式；临时洞察为 +20 个百分点，仍受引擎上限约束。失败文案也用于险些成功，未另编中文句子。这批选项以定稿数值替代普通行动基础扣费与收益，不重复计费；有课堂实操 Buff 时，科研选项保留定稿基础消耗，实际扣减按 −4 精力计算且最低到 0，技能检定仍加 6 个百分点；风险失败仍支付列明的成本，不发放成功收益。
- 触发时记录事件与实际场景；关闭后回到同一核心行动不会重抽，论文仍需完成选项才算通过前置。春联／端午沿用已有文案和校历。短周目会压缩节日窗口。
- 工作坊每类 3 个已有场地，每个 4 个变体；优先未见变体。收藏 → 校园足迹按四组收录。
- 泳池目前使用项目中已有的 `CampusSetting.pool`（项目没有名为 `poolDeck` 的枚举）。新增的展示键只组合现成背景与动作，没有新造资产。

| 文案 | 事件 ID | 场景 key | 主线触发 |
| --- | --- | --- | --- |
| 代码工作坊 | `workshop:code` | `workshop/code/<场地>/0…3`：computerClass / cubicles / digitalHub | 上课／学习 |
| 影像剪辑工作坊 | `workshop:film` | `workshop/film/<场地>/0…3`：hybridForum / mediaClass / screeningRoom | 校园生活／社团 |
| 访谈与口述工作坊 | `workshop:interview` | `workshop/interview/<场地>/0…3`：clubroom / mediaBooth / seminarRoom | 上课／学习 |
| 摄影评图工作坊 | `workshop:photo` | `workshop/photo/<场地>/0…3`：atrium / gallery / posterHall | 校园生活／社团 |
| 共读与译注工作坊 | `workshop:reading` | `workshop/reading/<场地>/0…3`：readingSteps / teaRoom / teamStudy | 上课／学习 |
| 科研方法工作坊 | `workshop:research` | `workshop/research/<场地>/0…3`：computerClass / digitalHub / teamStudy | 科研 |
| 中秋猜灯谜 | `festival:midAutumnRiddle` | `midAutumn` | 校园生活／社团，秋季第 2 周起 |
| 中秋分月饼 | `festival:mooncake` | `moonCake` | 社交／约饭或校园生活，秋季第 2 周起 |
| 万圣节刻南瓜 | `festival:halloweenPumpkin` | `pumpkinCarve` | 校园生活／社团，秋季第 4 周起 |
| 感恩节宿舍厨房 | `festival:thanksgivingKitchen` | `friendsgiving` | 社交／约饭或校园生活，秋季第 5 周起 |
| 跨年包饺子 | `festival:newYearDumpling` | `newYearTable` | 社交／约饭或校园生活，秋季第 6 周起 |
| 寒假收尾返校 | `festival:winterReturn` | `winterBreak` | 校园生活／社团，春季第 1 周起 |
| 世界地球日 | `festival:earthDay` | `earthDay` | 校园生活／社团，春季第 3 周起 |
| 春游草坪野餐 | `festival:springPicnic` | `springPicnic` | 校园生活／社团，春季第 2 周起 |
| 五一周边短途 | `festival:mayDayTrip` | `mayDay` | 校园生活／社团，春季第 4 周起 |
| 国庆留校慢节奏 | `festival:nationalDay` | `nationalDay` | 校园生活／社团，秋季第 3 周起 |
| 画廊导览 | `outing:galleryTour` | `galleryTalk` | 校园生活／社团 |
| 昆曲体验 | `outing:kunquOpera` | `kunquWalk` | 校园生活／社团 |
| 剧场后台走台 | `outing:theatreBackstage` | `theatreNight` | 校园生活／社团 |
| 校园播客录播 | `outing:podcastLive` | `podcastLive` | 校园生活／社团 |
| 校园花园散步 | `outing:gardenWalk` | `gardenClub` | 校园生活／社团 |
| 多元文化节 | `outing:cultureFest` | `cultureBooth` | 校园生活／社团 |
| 快递站抬物资 | `outing:parcelKit` | `parcelKit` | 社交／约饭 |
| 大渔湾桌游局 | `outing:bayBoardGame` | `bayBoardGame` | 社交／约饭 |
| 湖畔夜跑 | `outing:nightRun` | `track` | 校园生活／社团 |
| 上纽前滩交流 | `outing:nyuQiantan` | `nyuQiantan` | 校园生活／社团 |
| 西浦杯校际赛 | `outing:xjtluCup` | `xjtluCup` | 校园生活／社团 |
| 武大访学 | `outing:wuhanCherry` | `wuhanVisit` | 校园生活／社团 |
| 跨专业沙龙 | `acad:majorMixer` | `majorMixer` | 上课／学习 |
| 生态人文圆桌 | `acad:ecoHumanities` | `ecoHumanities` | 上课／学习 |
| 嘉宾讲座 | `acad:guestLecture` | `guestLecture` | 上课／学习 |
| 算法接力赛 | `acad:algoRelay` | `algoRelay` | 科研；算法／数模受专业或修课权重影响 |
| 数模竞赛冲刺 | `acad:mathModel` | `mathModel` | 科研；算法／数模受专业或修课权重影响 |
| 创客展摆摊 | `acad:makerShow` | `makerShow` | 科研；算法／数模受专业或修课权重影响 |
| 论文链 ① · 初稿动笔 | `acad:paperDraft` | `paperDraft` | 科研，已完成 2 次 |
| 论文链 ② · 投稿前夜 | `acad:paperSubmit` | `paperSubmit` | 科研，已完成 4 次且完成上一环 |
| 论文链 ③ · 审稿意见回复 | `acad:paperReply` | `paperReply` | 科研，已完成 6 次且完成上一环 |
| 论文链 ④ · 决定信 | `acad:paperDecision` | `paperDecision` | 科研，已完成 8 次且完成上一环 |
| 和教授喝咖啡 | `acad:profCoffee` | `profCoffee` | 上课／学习，绑定任课教授 |
| 教授午餐会 | `acad:profLunch` | `profLunch` | 社交／约饭，绑定任课教授 |
| 大渔湾披萨聚餐 | `outing:mammamiaPizza` | `mammamiaPizza` | 社交／约饭 |
| 烤鸡约饭 | `outing:goobneChicken` | `goobneChicken` | 社交／约饭 |
| 泳池游泳 | `outing:poolSwim` | `poolSwim` | 校园生活 |
| 琴房练琴 | `outing:pianoRoom` | `pianoPracticeRoom` | 校园生活／社团 |
| 电玩城放松 | `outing:arcadePlay` | `shoppingArcadePlay` | 校园生活／社团或社交／约饭 |
| 万圣节鬼屋探险 | `festival:hauntedHouse` | `halloween` | 校园生活／社团，秋季第 4 周起 |

## 修改文件

- 内容与触发：`campus_approved_event_data.dart`、`campus_approved_events.dart`、`campus_dialogue_engine.dart`、`campus_engine.dart`、`campus_local_outings.dart`、`campus_weekly_class.dart`。
- 主线与收藏：`main.dart`、`campus_pages.dart`、`campus_achievement_items_page.dart`、`campus_footprints.dart`、`campus_event_contact.dart`。
- 动画与结算：`campus_event_scene.dart`、`campus_scene_live.dart`、`campus_scene_registry.dart`、`campus_choreography.dart`、`campus_time_staging.dart`、`campus_person_sprite.dart`、`campus_sprite_expression.dart`、`campus_ambient_actor.dart`、`campus_mini_walk.dart`、`campus_dialogue_overlay.dart`、`campus_task_board.dart`。
- 测试：`campus_approved_events_test.dart`、`campus_animation_pacing_test.dart`、`campus_dialogue_motion_test.dart`、`campus_weekly_class_test.dart`、`localization_test.dart`。

## 动画与数值修复

- 眨眼只覆盖眼部绘制，不替换嘴型。难过和疲惫分开；同伴跟随成功、险胜、失手反馈。结算后人物的呼吸、眨眼与环境效果继续。
- 带方向的动作正向播放，循环交界轻淡出再开始；运动在画面外回到另一侧。第 1、2、3 次及以后分别按 1.0×、1.5×、2.0×，覆盖实时循环、结算反应和过场；系统开启减少动画时保持精简。
- 提交选项时立即撤掉概率和旧选项；父页面的结算优先，风险属性统一显示「技能 / Skill」。
- 科研实操折扣和技能检定加成都先应用，再扣一次课堂 Buff。社交成就只提高人际检定；资金检定以实际余额计，每 ¥10 折 1 点、上限 100 点。火花帮助更新为 ×1.5 / ×1.8 / ×2.2 / ×2.6，叠加上限 ×3.0。开场课按课程累计足迹和动画倍速。

## 覆盖结果

- `flutter analyze --no-pub`：0 问题。
- 256 局核心行动模拟：0 死锁，触发 46/46 条新事件；模拟路线经过 70/72 个工作坊变体。逐主题轮播测试另外穷举并通过全部 72/72 个变体。
- 中文正文、选项和结果与定稿比对，未新增中文剧情句。切换、结算和收藏预览在 360dp × 1.3 字体缩放运行回归测试。
- 本次未打包、重签或安装 APK。
