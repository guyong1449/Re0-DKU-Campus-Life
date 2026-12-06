# Flutter App 全面平衡、事件机制简化、Bug 修复与 UI 优化重构计划（V2）

工作目录：`.worktrees/game-routes/flutter_app`
总体要求：
- 保留所有中文原意，把所有缺失/漏翻/不统一的英文部分补全为地道、自然的英文。
- 逐项落地以下 6 大模块全部修复与重构方案，补充必要的回归测试。
- 最终确保 `dart analyze`（0 error / 0 warning / 0 info）与全量 `flutter test` 全部通过。

---

## 模块 A：代码与编译 Bug 修复

1. **修复 `part of` 错误导入与 lint**
   - `lib/domain/engine/campus_approved_events.dart:3`：将 `import 'campus_local_outings.dart';` 改为 `import 'campus_catalog.dart';`，修复 `import_of_non_library` 及 `campusRotatingOuting` / `campusOutingChoice` / `campusSeasonalOutingId` 未定义编译错误。
   - `lib/ui/widgets/campus_footprints.dart:21`：为单行 `if` 加上大括号，消除 lint 提示。

2. **修复 `approved` 风险选项结算逻辑**
   - `lib/ui/campus_pages.dart`（约 3278-3292 行）与 `lib/domain/engine/campus_approved_events.dart`：
     - 将 `choiceMeetsStatRequirements(draft, choice)` 校验移到 `resolveDialogueRisk(...)` 之前，防止未满足前置条件时提前消耗 `networkRescueUsed:<nodeId>`。
     - 完善 `approved` 风险选项的 `nearMiss` 与 `miss` 结算：正确更新 `riskSuccessCount` / `riskNearMissCount` / `riskMissCount`、`consecutiveNegativeEvents`，消耗 `tailwindRiskChecks` 和 `WeeklyClassBuff.practice`，区分 `nearMiss` 与 `miss` 的结算体验。

---

## 模块 B：数值平衡与边界漏洞修复

3. **统一精力上限为 `146`**
   - `lib/domain/models/campus_run.dart:_restoredEnergy` 与 `lib/domain/engine/campus_engine.dart:resolveEnergySafety` 的 `.clamp(0, 130)` 统一改为 `.clamp(0, 146)`，与 `CampusRun.energy` setter 及 `energyMaxForRun` 对齐，并补存档读档回归测试。

4. **对齐 `approvedCampusEvents` 的精力消耗与新版 0–100 精力体系**
   - 检查 `campus_approved_event_data.dart` 与 `campus_engine.dart:performAction` 中触发 `approved` 事件时将 `actionCost` 置为 `0` 仅扣 1–2 点精力的问题，结合现有单测与平衡性模拟测试（`roguelike_balance_simulation_test.dart`、`campus_shop_and_event_presentation_test.dart` 等）合理对齐精力消耗与收益尺度，防止白嫖行动槽或无限拖周。

5. **协调教授好感刻度与 `social_circle` 成就**
   - 协调 `campus_approved_events.dart`（`profCoffee` / `profLunch`）与 `campus_weekly_class.dart`（`WeeklyClassBuff.ask`）中 `professor:<name>` 的 `familiarityPoints` 增量，使其与 `CampusNetworkNode` 的 10 点升级阈值匹配，并确保 `social_circle` 成就统计合理。

6. **调整普通打工任务卡连击金钱奖励刻度**
   - `lib/domain/engine/campus_task_board.dart`：调整 `weekly_work` 的连击金钱奖励刻度，使其与打工单次收益（45–90 元）及其他任务卡属性连击奖励量级匹配。

7. **修复《不可解》结局下界漏洞**
   - `lib/domain/engine/campus_requirements.dart`：`final strugglingAcademic = run.academic >= 40 && run.academic <= 58;` 改为 `final strugglingAcademic = run.academic <= 58;`。

8. **修复 24 周主线后期（第 19–24 周）锚点、人脉转介与微波炉回溯**
   - `lib/domain/engine/campus_extra_events.dart`：放开 `_weeklyExtraEvents` 对 `_drawRouteAnchor` 在 24 周主线第 18 周后的硬截断限制，并妥善处理最后一周升至 Lv3 时 `networkReferralDueWeek` 被 clamp 回当前周导致转介丢失的边界。
   - `_activeAnchorRoutes(run)` 中补齐暴食 IF（`'gluttony'`，检查 `gluttonyCount` / `imitationCount`）。

9. **修复每周上课耗尽精力时的结周边界**
   - `lib/domain/engine/campus_weekly_class.dart`：处理 `settle` 扣完精力后 `run.energy <= 0` 的边界情况，避免玩家滞留在 0 精力状态，并验证 `campus_weekly_class_test.dart`。

---

## 模块 C：事件池平衡、计算类专业共享、放宽硬门控与多 Tag 扩容

10. **恢复被白名单锁死的 46 个 `CampusExtraEvent`（含 28 个专业事件）**
    - `lib/domain/engine/campus_extra_events.dart`：重构 `_cooldownCandidates`，不再仅限于 28 个 `campusOrdinaryRandomEventIds` 而锁死其余 46 个非替换事件（不把带 `anchorRouteIds` 的核心锚点事件误混入普通池），使 `teammate_missing`（`hotStreakActions`）、`lawson_professor`（`steadyMindWeek`）与 `crossMajorEventWeightPercent` 装备词条恢复生效。

11. **专业池重构：计算类专业共享 + 其他专业日常兜底 + 软权重倾斜**
    - 定义计算与数理共享专业组 `computingCluster = {'amcs', 'ds', 'comp_design'}`：
      - 将所有 CS / Math / DS / 计算设计相关事件（`amcs_solver_divergence`、`amcs_counterexample`、`ds_label_leakage`、`ds_missing_data_audit`、`design_user_misclick`、`parametric_model_fail`、`interactive_installation`、`signature_topic_collision` 等）统一改为 `computingCluster` 共享；
      - 支持**选课穿透**：即使玩家主修不是这三个专业，只要已选/修过 `CS*` / `DATA*` / `MATH*` 课程，也视为匹配计算类事件。
    - 对其余专业事件：不再把单专业事件做死锁隔离，除极少数强专业实验器材事件可保留自然科学大类外，其余专业事件改为**软权重倾斜**（本专业/本大类 2.5x 权重，跨专业仍可按较低基础权重触发），保证非科学/非计算专业玩家以丰富的通用日常事件为主、同时有更多机会体验多样化事件。

12. **大幅简化前置门控，改为“软加权 + 保底捷径”**
    - 保留真正有剧情因果的硬门槛（如 `canteen_microwave_rewind` 需先有 `regret:*`，IF Stage 2/3 需前序阶段）。
    - 解除 `_advancedResearchEventIds` 中通用校园/科技事件（如 `api_quota_midnight`、`ai_fake_library`、`ai_bluff_report`、`ev_outlier`、`ev_midnight_dm`、`encrypted_usb` 等）以及 `_campusExperienceEventIds` 的一刀切屏蔽：只要不是强前置剧情，允许正常进入候选池，当玩家具备对应科研/协作经历或高属性时改为**权重 ×2** 倾斜，而非 0% 屏蔽。
    - 人脉 Lv3 转介（如 `senior_group_meeting_invite`、`esports_scrim_invite`、`dayuwan_sunset_bike` 等）改为**下周必出的保底捷径**，平时普通池在满足基本属性/经历后也可按基础权重自然刷到。
    - 为事件补充更多相近维度的通用语义 Tag / 路线关联（避免 1 对 1 窄 tag 孤岛），让玩家按大致倾向游玩即可高频触发相关事件并顺畅推进对应路线。
    - 同步检查并更新 `campus_extra_events_test.dart`、`campus_prerequisite_experience_test.dart`、`roguelike_balance_simulation_test.dart` 等测试。

---

## 模块 D：成就与遗留计数器修复

13. **修复 `heartbeats`（心动时刻）成就永远卡在 0**
    - `lib/domain/engine/campus_achievement_engine.dart`：将 `heartbeats` 进度改为兼容新版 Roguelike 恋爱进度（综合 `run.relationships.points(CampusBond.romance)`、`run.romanceScore` 以及 `run.crushTargets` 的 `familiarityPoints`），确保新版能正常推进 5 级成就并激活 `socialRisk` 永久奖励。
14. **清理/接通遗留计数器**
    - 统一 `careerShowcaseEvents`（在合适的职业/展示事件中递增或与 `_hasCareerOrShowcaseEvent` 统一）；清理已废弃的 `if_lust` 遗留计数器 `multiCrushFlags`（确认无测试依赖后移除）。

---

## 模块 E：新旧版本统一与中英文完整翻译

15. **每周上课系统适配 24 周主线**
    - `lib/domain/engine/campus_weekly_class.dart`：24 周主线使用 `CampusRoguelikeEngine.displayedWeek(run.sessionIndex, run.weekInSession)` 驱动课程里程碑、场景（`poster`）、动作与 `_exam(run)` 必掉逻辑；7 周快局保持 `run.weekInSession`（`1..7`）。
16. **IF 剧情文案的 7 周 / 24 周跨度中英文适配**
    - `lib/domain/engine/campus_if_catalog.dart`：对 `stage1/2/3` 中英文里硬编码的“第七周 / 这七周 / 七周”与“seventh-week / seven weeks / Seven weeks”按 `run.campaignWeeks` 做跨度适配。
17. **新旧结局表统一、补齐海报金句与 5 个分支结局的英文翻译**
    - `lib/domain/engine/campus_requirements.dart`：如无外部/测试引用，移除已废弃的 `legacyRoguelikeEndingCatalog` 死代码。
    - `lib/domain/engine/campus_r101_endings.dart`：
      - 为 `roguelikeEndingCatalog` 全部 20 个结局补齐凝练的 `posterQuoteZh` 与地道英文 `posterQuoteEn`。
      - 为 5 个中文分支结局独白补齐地道英文版（`_slothStreamMonologueEn`、`_slothSleepMonologueEn`、`_vaingloryBMonologueEn`、`_galaxyStreamerMonologueEn`、`_wandererLightMonologueEn`），并在 `r101EndingFor` 中与中文 `monologue` 同步替换 `monologueEn` 且经过跨度适配。
18. **补全 11 个遗漏成就的地道英文标题**
    - `lib/domain/engine/campus_achievement_engine.dart:campusAchievementTitleEn` 补全：
      `'academic_evergreen' => 'Academic Evergreen'`、`'code_sleepless' => 'Sleepless Code'`、`'full_stack_generalist' => 'Full-Stack Generalist'`、`'dayuwan_regular' => 'Dayu Bay Regular'`、`'shop_regular' => 'Campus Store Regular'`、`'dorm_mushroom' => 'Dorm Hermit'`、`'treasure_bag' => 'Treasure Bag'`、`'parallel_self' => 'Parallel Selves'`、`'rare_collector' => 'Rare Collector'`、`'gear_catalog' => 'Gear Catalog'`、`'heartbeats' => 'Heartbeats'`。
19. **更新过时文档**
    - `flutter_app/README.md:35`：将已删除的 AVD 造型和 `AVD-credits.txt` 描述更新为当前 Wataokiba 立绘与 `WATAOKIBA-credits.txt`。

---

## 模块 F：事件选项 UI、概率标签、道具加成侧边栏与 Buff 文案优化

20. **优化风险选项卡片排版与概率标签（`lib/ui/widgets/campus_dialogue_overlay.dart`）**
    - 统一选项标题与辅助标签的字号层次、拉开间距避免视觉挤压。
    - 将风险胶囊中晦涩的 `人际 54%` 改为直观的 `成功率 · 人际 54%`（英文 `Success · Social 54%`），并保持语义标签与现有测试 Key（如 `ValueKey`）兼容。

21. **用清晰的“道具加成侧边栏 / 功能标签条”替换孤立的 `[图标 +20%]` 小方块（`lib/ui/widgets/campus_dialogue_overlay.dart`）**
    - 移除风险选项下方突兀孤立的 `TextButton.icon(..., label: Text('+20%'))` 小方块。
    - 重构为贴合选项右侧或专属侧边栏/功能标签条的形式，清晰展示可用道具（图标 + 名称 + `成功率 +20%` / `Boost +20%`），并给功能按钮加上明确标签与已启用状态反馈，同时保留 `ValueKey('reveal-risk-${choice.choiceId}')` 以兼容已有 widget 测试。

22. **优化 Buff 文案并核对小人/配色 UI 一致性**
    - `lib/domain/engine/campus_weekly_class.dart`：将生硬的 `实验手感 · 下次技能耗精 −4 · 胜率 +6%` 改为更自然直观的 `实验手感 · 下次科研耗精 −4，成功率 +6%`（英文 `Lab flow · Next research −4 energy, +6% success`），并统一 `笔记趁热` 与 `教授眼熟` 的文案，全部使用“成功率”替代“胜率”。
    - 顺带核对 `campus_sprite_expression.dart`、`theme.dart`、`campus_pages.dart` 中：小人默认平静表情是否已去掉多余眉毛并采用简洁眼型、小人是否位于立绘左侧独立图层不挤压、以及食堂/约饭/休整与学业/技能/人际/金钱/精力配色是否清晰区分；若有遗漏一并收口。

---

### 最终验收
- 运行 `dart analyze`，确保 0 issues。
- 运行 `flutter test`，确保全部单测与 widget 测试通过。
- 在最终回复中列出修改文件清单、核心重构点摘要以及 `dart analyze` 和 `flutter test` 的实测结果。
