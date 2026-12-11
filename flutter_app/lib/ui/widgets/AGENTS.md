# UI、场景小人与动画规范（`flutter_app/lib/ui/widgets/`）

## 游戏排版与视觉

- 中文标题和课表中的课程名使用项目内置的重黑宋体 `CampusTitle`（Noto Serif SC Black，字重 900）。课号和学分清晰对齐。周计划的动作名称和小结的明细用中等字重黑体。
- 每个条目单独成行，条目之间留出明显间距。交付前用手机窄屏（360 dp）和 1.3 倍字号检查中文长标题、换行、文字遮挡和底部按钮。
- 首页和结算的角色特效以胸口以上为界，同色系，结算单次播。

## 场景小人

- 以 `campus_person_sprite.dart` 和 `campus_sprite_wardrobe.dart` 的现有小人为造型基准。沿用圆点眼、小嘴、左侧后发、圆角梯形身体和动作坐标来组合新角色。
- 无臂小人，不需要任何手臂（包括短手臂），手就是小圆手。画师不得在角色与道具之间用世界坐标长线补胳膊。手部统一用 `CampusHandPose`、`handMotion` 和真实 `heldProp` / `onWorldGrip`；空手默认使用静止不动的 `CampusHandPose.rest` 露手。`heldProp` 已在角色的镜像坐标系，不能再按朝向翻一次。不要新增自由数字的 `gesture` 调用；迁移旧代码时区分身体动势和手势。同一地点与材质复用现有标准图层。
- 表情选择与脸部画法分开。场景用已有的 `CampusSpriteExpression` 表达剧情指定的情绪。只改背景、镜头或动作时沿用已确认的表情。眉毛、眼形和嘴形是共用画法。要加眉毛、改眉形、变更默认表情或扩大某种画法的适用范围，先列出现有表情和受影响的场景，等用户确认再改。
- 衣身外轮廓沿用衣服主色的色相：HSL 饱和度乘 0.72，明度最多下调 0.13，同时不超过原明度的 30%。很浅的衣服用同色系的浅灰边线，白连衣裙也遵循这一规则。
- 按场景和位置稳定组合路人的发型、发色、肤色、服色与领口。共用小人组件，路人只留基础表情和简单领口，减少发丝、腮红、包和衣服装饰。

## 场景注册、选角复用与演出

- 场景注册表（`campus_scene_registry.dart`）按稳定文案 ID 固定「场地、动作、单双人、角色职责」，不写死具体人物 ID；剧情触发时先经 `campusVisualTaskForDialogue` 剥离动作入口，再查场景表。
- 活动发生的 ID 用于状态和足迹，不用来猜画面。带周次、联系人或编号的动态活动创建时必须声明稳定 `sceneKey`。固定剧情、IF 阶段、里程碑、结局按精确 ID 查表；课程底图按 `content/campus_metadata/classroom_scenes/` 的课号配置，工作坊场地和场次从 `workshops/` 的同一份数据读取。
- 具体演员由 `campus_event_contact.dart` 统一解析，同一份 `CampusNpcStyle` 同时交给 `CampusLiveEventViewport` 和 `CampusDialogueOverlay`（`castResolved: true`），禁止在画师代码里重新选人。
- 角色 ID、昵称、外观与场景配色独立。肤色来自该角色名册或立绘的原配色，明确选过外观时用所选色板。首位心动对象的旧键 `crush` 和正式键 `crush_1` 读取同一份自定义外观。改昵称、换主角装扮或换场景灯光时，同一位配角的肤色保持一致。场景小人、对话头像、人脉和预览共用解析结果。
- 场景画法铁律：主配角一律走 `runner(..., friend: true)` 复用外部传入的 `npcStyle`；多出来的背景/围观/第三人一律走 `_drawCrowdMember` 或 `crowd:$_crowdSeed:<slot>` 路人库；禁止在 `campus_npc_style.dart` 以外硬编码 `CampusNpcStyle(<数字>, ...)`。
- 冻结历史补丁文件（`*_fix.dart` / `*_fixes.dart`），新改动统一回收到主模块；非单人场景回归测试须校验 `paintedResolvedPartnerCount > 0`，确保真实绘制了剧情配角。
- 专属演出保留，按稳定场景 ID 在 `scene_registry/authored_drawers.dart` 显式注册。普通前景不能重画或遮满底图。默认站定，显式路线才位移。人物离场的短剧播完停住，循环型演出才回到开头。所有场景统一走 `CampusSceneSpec.playback`（`pingPong` / `offscreenWrap` / `forward`）显式声明单一接口，禁止再通过 `activity`、`setting`、`interaction` 或 `playbackOverride` 做隐式默认推理，也禁止在结算分支对离场动画做快进截断（统一按 `primaryMotionMilliseconds` 完整播放）。游戏不读取系统减少动效偏好，截图测试可以显式冻结。
- 教室和房间的构图偏平面，透视收敛轻一些。室内墙角向里凹，门框、门洞、门板和窗沿同一面墙，桌椅配合房间风格。夜里亮灯的教室用室内照明表现空间，夜色留在门外和窗外。检查起始、移动和收尾时的人物，桌椅和电脑给脸及关键动作留出空间。
- `kunshan_parent_tutoring`（家教试讲）用该 ID 独立的住宅背景，保留门和桌子，开门能看见屋内。`crisis_rainy_door`（摔门而去）的旧演出参考是 `fb731ed` 的 `rainyHallwayDoor`：门是主要动势，打开时露出室外雨夜，搭档穿门离开，玩家追几步就停，门关上后停在末帧。

## 动画预览交付

- 活动、事件、场景和互动预览统一交付为可播放的 GIF；要求查看全部活动时，每个活动独立 GIF 并提供顺序播放入口。
- 从游戏实际画面录制，保留动作、节奏和结算；小游戏和选择类事件展示实际操作及结果。静态图标预览也导出为 GIF 并与实录区分；临时 PNG 交付前清理。
- 交付前逐项核对活动清单，确认 GIF 可播且含多个变化画面；旧提交演出参考先从 Git 查清提交、场景 ID 与入口并逐帧检查遮挡。
