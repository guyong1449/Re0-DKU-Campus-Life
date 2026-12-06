# Flutter App 全新单轨重构与平衡方案（V3 · 零旧版兼容包袱）

工作目录：`.worktrees/game-routes/flutter_app`
核心原则：
1. **完全按新版单轨设计，不考虑任何旧版本存档/字段/逻辑兼容**——直接清理历史死代码、旧双轨补丁和废弃字段，建立单一真理来源（Single Source of Truth）。
2. **中英文全部说自然人话**——杜绝“耗精”“胜率”等生硬缩略词；中文自然流畅，所有缺失/漏翻的英文全部补齐为地道英文。
3. **高触发、低摩擦的事件与数值体验**——计算类专业共享、日常兜底、软权重倾斜替代硬屏蔽、通用多 Tag 扩容。
4. 最终验收：`dart analyze`（0 issues）+ 全量 `flutter test` 通过。

---

## 一、编译错误与底层代码清理（彻底去旧）

1. **修复编译错误与 lint**
   - `lib/domain/engine/campus_approved_events.dart:3`：`import 'campus_local_outings.dart';` → `import 'campus_catalog.dart';`。
   - `lib/ui/widgets/campus_footprints.dart:21`：单行 `if` 补大括号。

2. **彻底清除旧版死代码与废弃字段**
   - 删除 `lib/domain/engine/campus_requirements.dart` 中整段 `legacyRoguelikeEndingCatalog` 死代码。
   - 删除 `lib/domain/engine/campus_social.dart` 中废弃的 `multiCrushFlags` 计数器。
   - 清理 `lib/domain/models/campus_run.dart:_restoredEnergy` 中的旧版 4–8 AP 兼容分支与 130 截断，统一按新版 `0..146` 精力范围恢复（同步修正 `campus_engine.dart:resolveEnergySafety` 上限为 `146`）。
   - 清理 `lib/domain/engine/campus_extra_events.dart` 中历史白名单 `campusOrdinaryRandomEventIds` 的硬截断机制。
   - 更新 `flutter_app/README.md:35`，彻底移除已删除的 AVD 立绘与 `AVD-credits.txt` 描述，统一为 Wataokiba 立绘与 `WATAOKIBA-credits.txt`。

---

## 二、数值体系单轨统一与边界修复

3. **风险选项结算统一（`campus_pages.dart` + `campus_approved_events.dart`）**
   - 先执行 `choiceMeetsStatRequirements(draft, choice)`，通过后再调用 `resolveDialogueRisk`，避免失败时提前消耗 `networkRescueUsed`。
   - `approved` 风险选项走统一的结算统计：更新 `riskSuccessCount` / `riskNearMissCount` / `riskMissCount`、`consecutiveNegativeEvents`，消耗 `tailwindRiskChecks` 与 `WeeklyClassBuff.practice`，区分 `nearMiss`（部分收益/轻惩罚）与 `miss`（失败惩罚）。

4. **`approvedCampusEvents` 精力消耗与 0–100 新版体系统一**
   - 废除旧版 `1–2` 点微弱精力扣减与 `actionCost = 0` 白嫖补丁，按新版轻/重行动（`15 / 20` 精力基准）统一重标 `approvedCampusEvents` 的精力消耗与回复尺度，让触发事件与普通行动在精力节奏上完全一致，不再破坏周循环。

5. **教授好感、任务板奖励与成就数值对齐**
   - 教授好感（`profCoffee` / `profLunch` / `WeeklyClassBuff.ask`）统一对齐 `CampusNetworkNode` 10 点升级刻度，并修正 `social_circle` 成就按有效熟人（Lv ≥ 1）统计，防止用 Lv0 教授节点刷人数。
   - 调整 `campus_task_board.dart` 中 `weekly_work` 的连击金钱奖励（例如按连击给 `15 / 30 / 45` 元而非 `1 / 2 / 3` 元），与单次打工收益及其他任务卡属性点价值对称。
   - `campus_achievement_engine.dart` 中 `heartbeats` 成就彻底切到新版恋爱系统（读取 `run.romanceScore` / `run.crushTargets` 好感进度，不再依赖旧版 `relationships.points(CampusBond.romance)`）。
   - 统一 `careerShowcaseEvents` 计数器写入点，确保《用我的时间交换这个世界》结局判定路径清晰一致。

6. **边界漏洞全清**
   - `campus_requirements.dart`：`strugglingAcademic` 改为 `run.academic <= 58`（去掉 `>= 40` 下限，杜绝极低分掉进日常结局）。
   - `campus_weekly_class.dart`：
     - 统一使用 `CampusRoguelikeEngine.displayedWeek(sessionIndex, weekInSession)`（7 周快局为 `1..7`，24 周主线为 `[1,3,5,7]` / `[2,6]`）驱动课程阶段、场景（含 `poster`）与考测必掉；
     - 扣完精力后若 `run.energy <= 0`，按精力驱动周循环规则正确衔接结周。
   - `campus_extra_events.dart`：
     - 放开 24 周主线第 19–24 周的 `_drawRouteAnchor` 截断限制，并处理最后一周升至 Lv3 时人脉转介被吞的边界；
     - `_activeAnchorRoutes(run)` 补上 `'gluttony'`（检查 `gluttonyCount` / `imitationCount`）。

---

## 三、全新事件触发架构：计算类共享 + 软权重 + 多 Tag 扩容

7. **专业池简化（告别 15 专业硬切分）**
   - **计算与数理共享池（`computingCluster = {'amcs', 'ds', 'comp_design'}`）**：
     - 所有 CS / Math / DS / 计算设计相关事件（`amcs_solver_divergence`、`amcs_counterexample`、`ds_label_leakage`、`ds_missing_data_audit`、`design_user_misclick`、`parametric_model_fail`、`interactive_installation`、`signature_topic_collision` 等）统一归入该共享池。
     - **选课穿透**：任何专业只要选修/修完 `CS*` / `DATA*` / `MATH*` 课程，即自动享受计算类事件池匹配。
   - **其他专业**：以丰富的通用校园日常事件为主；其余专业风味事件不再做硬隔离，改为**软权重倾斜**（本专业/本大类权重 `2.5x`，跨专业仍按 `1.0x` 基础权重可触发，仅对极少数强实验器材事件保留自然科学大类限制）。

8. **移除历史白名单与多余硬门控**
   - 恢复全部 46 个原本被 `campusOrdinaryRandomEventIds` 锁死的事件（同时确保 `teammate_missing` 的 `hotStreakActions`、`lawson_professor` 的 `steadyMindWeek` 及 `crossMajorEventWeightPercent` 装备词条全部生效）。
   - **只保留强剧情因果前置**（如 `canteen_microwave_rewind` 需已有 `regret:*`，IF Stage 2/3 需前序阶段）。
   - 解除 `_advancedResearchEventIds`（`api_quota_midnight`、`ai_fake_library`、`ai_bluff_report`、`ev_outlier`、`ev_midnight_dm`、`encrypted_usb` 等）与 `_campusExperienceEventIds` 的 0% 硬屏蔽，改为**满足相关经历/属性时权重 ×2**。
   - 人脉 Lv3 转介（如 `senior_group_meeting_invite`、`esports_scrim_invite`、`dayuwan_sunset_bike`）改为**下周必出保底捷径**，平时普通池达标后也可自然刷到。

9. **多 Tag 扩容**
   - 为高频校园/计算/科研/协作事件补充相近维度的通用语义标签与路线关联，把原本“1 个窄事件绑 1 个窄 tag”的孤岛打通，让玩家顺着大致方向游玩就能高频触发连贯事件并推进对应路线。

---

## 四、自然口语文案、UI 交互优化与全量英文补全

10. **全面去生硬缩略词（全库统一用自然日常中文 + 地道英文）**
    - 统一把“耗精”改为“少花 X 点精力 / 消耗 X 点精力”，把“胜率”改为“成功率”：
      - `WeeklyClassBuff.notes`：`笔记趁热 · 下 ${remaining} 次上课/科研收益 +15%` / `Fresh notes · +15% gain on next ${remaining} study/research actions`
      - `WeeklyClassBuff.practice`：`实验手感 · 下次科研少花 4 点精力，成功率 +6%` / `Lab flow · Next research costs 4 less energy, +6% success`
      - `WeeklyClassBuff.ask`：`教授眼熟 · 本周学业/科研成功率 +8%` / `Faculty rapport · +8% success on academic/research checks this week`

11. **对话风险选项 UI 与道具侧边栏重构（`lib/ui/widgets/campus_dialogue_overlay.dart`）**
    - 统一选项标题与附属信息字号层次，增加间距避免挤压。
    - 风险胶囊文案由 `人际 54%` 改为 **`成功率 · 人际 54%`**（英文：`Success · Social 54%`）。
    - 移除选项下方孤立的 `[图标 +20%]` 小方块，重构为清晰的**道具加成侧边栏 / 功能标签条**：明确显示道具图标 + 名称 + **`成功率 +20%`**（英文：`+20% success`）及激活状态，保留 `ValueKey('reveal-risk-${choice.choiceId}')` 以兼容测试。

12. **小人默认表情、图层位置与配色收口**
    - 核对并收口 `campus_sprite_expression.dart`、`theme.dart`、`campus_pages.dart`：默认平静表情去掉眉毛、采用简洁眼型；小人放立绘左侧独立图层不挤压；保留现有回血规则，将食堂、约饭、休整以及学业/技能/人际/金钱/精力五维色值清晰区分开。

13. **IF 跨度适配、新版结局海报金句与英文翻译全补齐**
    - `campus_if_catalog.dart`：对 `stage1/2/3` 中英文硬编码的“七周/第七周/seven weeks/seventh-week”按 `run.campaignWeeks` 自动适配为 24 周。
    - `campus_r101_endings.dart`：
      - 为全部 20 个新版结局补齐凝练的 `posterQuoteZh` 与地道 `posterQuoteEn`。
      - 为 5 个中文分支结局独白补齐对应地道英文（`_slothStreamMonologueEn`、`_slothSleepMonologueEn`、`_vaingloryBMonologueEn`、`_galaxyStreamerMonologueEn`、`_wandererLightMonologueEn`），并在 `r101EndingFor` 中同步替换 `monologueEn`。
    - `campus_achievement_engine.dart`：补全 11 个遗漏成就的地道英文标题（`Academic Evergreen`、`Sleepless Code`、`Full-Stack Generalist`、`Dayu Bay Regular`、`Campus Store Regular`、`Dorm Hermit`、`Treasure Bag`、`Parallel Selves`、`Rare Collector`、`Gear Catalog`、`Heartbeats`）。
