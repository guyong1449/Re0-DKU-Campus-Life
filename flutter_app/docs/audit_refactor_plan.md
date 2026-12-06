# Flutter App 全面重构与修复任务清单

工作目录：`.worktrees/game-routes/flutter_app`
总体要求：保留所有中文原意，把所有缺失/漏翻/不统一的英文部分补全为地道、自然的英文，落地以下全部修复与重构方案，补充必要的回归测试，最终确保 `dart analyze`（0 issues）与全量 `flutter test` 通过。

---

## 一、代码与编译 Bug 修复

1. **修复 `part of` 错误导入与 lint**
   - `lib/domain/engine/campus_approved_events.dart:3`：将 `import 'campus_local_outings.dart';` 改为 `import 'campus_catalog.dart';`，修复 `import_of_non_library` 以及 `campusRotatingOuting` / `campusOutingChoice` / `campusSeasonalOutingId` 未定义错误。
   - `lib/ui/widgets/campus_footprints.dart:21`：给单行 `if` 加上大括号，消除 `curly_braces_in_flow_control_structures` lint 提示。

2. **修复 `approved` 风险选项结算逻辑**
   - `lib/ui/campus_pages.dart`（约 3278-3292 行）与 `lib/domain/engine/campus_approved_events.dart`：
     - 将 `choiceMeetsStatRequirements(draft, choice)` 校验移到 `resolveDialogueRisk(...)` 之前，防止未满足前置条件时提前修改 `networkRescueUsed:<nodeId>`。
     - 完善 `approved` 风险选项的 `nearMiss` 与 `miss` 结算：
       - 正确更新 `riskSuccessCount` / `riskNearMissCount` / `riskMissCount` 与 `consecutiveNegativeEvents`。
       - 正确消耗 `tailwindRiskChecks` 和 `WeeklyClassBuff.practice`。
       - 区分 `nearMiss` 与 `miss` 体验与结算（不要把 `nearMiss` 直接当作完全失败）。

---

## 二、数值 Bug 与体系平衡

3. **统一精力上限为 `146`**
   - `lib/domain/models/campus_run.dart`：`_restoredEnergy` 中的 `.clamp(0, 130)` 改为 `.clamp(0, 146)`。
   - `lib/domain/engine/campus_engine.dart`：`resolveEnergySafety` 中的 `.clamp(0, 130)` 改为 `.clamp(0, 146)`。
   - 确保存档/读档不再静默吞掉 `energyMax` 成就带来的 131–146 精力上限，并补充回归测试。

4. **对齐 `approvedCampusEvents` 的精力消耗与新版 0–100 精力体系**
   - 检查 `lib/domain/engine/campus_approved_event_data.dart` 与 `lib/domain/engine/campus_engine.dart:performAction` 中触发 `approved` 事件时将 `actionCost` 置为 `0`、仅扣 1–2 点精力（甚至倒加精力）的问题。
   - 结合现有单测与平衡性模拟测试（`roguelike_balance_simulation_test.dart`、`campus_shop_and_event_presentation_test.dart` 等）合理对齐 `approved` 事件的精力消耗与收益尺度，防止白嫖行动槽或无限拖延周结算。

5. **协调教授好感刻度与 `social_circle` 成就**
   - 协调 `lib/domain/engine/campus_approved_events.dart`（`profCoffee` / `profLunch`）与 `lib/domain/engine/campus_weekly_class.dart`（`WeeklyClassBuff.ask`）中对 `professor:<name>` 节点写入的 `familiarityPoints` 增量，使其与 `CampusNetworkNode` 的 10 点升级阈值匹配。
   - 检查 `lib/domain/engine/campus_achievement_engine.dart` 中 `social_circle` 的统计口径，避免仅靠大量 Lv0 教授节点刷人数。

6. **调整普通打工任务卡连击金钱奖励刻度**
   - `lib/domain/engine/campus_task_board.dart`：调整 `weekly_work` 的连击金钱奖励刻度，使其与打工单次收益（45–90 元）及其他任务卡的属性连击奖励量级匹配，并同步更新/验证任务板测试。

---

## 三、遗漏的边界情况

7. **修复《不可解》结局下界漏洞**
   - `lib/domain/engine/campus_requirements.dart`：`final strugglingAcademic = run.academic >= 40 && run.academic <= 58;` 改为 `final strugglingAcademic = run.academic <= 58;`，防止 `< 40` 分玩家错误掉入 `college_daily_life`。

8. **修复 24 周主线后期（第 19–24 周）锚点、人脉转介与微波炉回溯**
   - `lib/domain/engine/campus_extra_events.dart`：放开 `_weeklyExtraEvents` 中 `_drawRouteAnchor` 在 24 周主线第 18 周后的硬截断限制，使第 19–24 周也能正常触发 Lv3 人脉转介、首次 `canteen_microwave_rewind` 与路线锚点事件。
   - `lib/domain/engine/campus_social.dart`：妥善处理最后一周升至 Lv3 时 `networkReferralDueWeek` 被 clamp 回当前周导致转介丢失的边界。

9. **修复每周上课耗尽精力时的结周边界**
   - `lib/domain/engine/campus_weekly_class.dart`：处理 `settle` 扣完精力后 `run.energy <= 0` 的边界情况，避免玩家滞留在 0 精力状态，与精力驱动周循环保持一致，并验证 `campus_weekly_class_test.dart`。

10. **暴食 IF（`gluttony`）补入锚点加权集合**
    - `lib/domain/engine/campus_extra_events.dart`：在 `_activeAnchorRoutes(run)` 中补上：
      `if ((run.roguelikeCounters['gluttonyCount'] ?? 0) >= 1 || (run.roguelikeCounters['imitationCount'] ?? 0) >= 1) 'gluttony',`

---

## 四、恢复未触发事件、死机制与成就

11. **恢复 46 个被白名单锁死的 `CampusExtraEvent`（含 28 个专业专属事件）**
    - `lib/domain/engine/campus_extra_events.dart`：重构 `_cooldownCandidates`，不再仅用 28 个 ID 的 `campusOrdinaryRandomEventIds` 锁死其余 46 个非替换事件（含 28 个专业/跨专业事件及 `teammate_missing`、`lawson_professor` 等 18 个校园/日常/兼职事件）。
    - 保留 `isEligible(run)`、`matchesMajor(run)`、2.2x 专业权重和 `crossMajorEventWeightMultiplier` 跨专业装备加成，同时不把带 `anchorRouteIds` 的核心锚点事件误混入普通池。
    - 验证 `hotStreakActions`（来自 `teammate_missing`）、`steadyMindWeek`（来自 `lawson_professor` 及 R101）和 `crossMajorEventWeightPercent` 装备词条恢复正常触发。

12. **修复 `heartbeats`（心动时刻）成就永远卡在 0 的问题**
    - `lib/domain/engine/campus_achievement_engine.dart`：将 `heartbeats` 进度改为兼容新版 Roguelike 恋爱进度（综合 `run.relationships.points(CampusBond.romance)`、`run.romanceScore` 以及 `run.crushTargets` 的 `familiarityPoints`），确保新版能正常解锁 5 级成就并享受 `socialRisk` 永久奖励。

13. **清理/接通遗留计数器**
    - 统一 `careerShowcaseEvents`（在合适的职业/展示事件中递增，或与 `_hasCareerOrShowcaseEvent` 逻辑统一）。
    - 清理废弃的 `if_lust` 遗留计数器 `multiCrushFlags`（确认无测试依赖后移除）。

---

## 五、前后新旧版本统一与中英文完整翻译

14. **每周上课系统适配 24 周主线**
    - `lib/domain/engine/campus_weekly_class.dart`：在 24 周主线模式下使用 `CampusRoguelikeEngine.displayedWeek(run.sessionIndex, run.weekInSession)`（`[1,3,5,7]` / `[2,6]`）驱动课程里程碑、场景（`poster`）、动作（`present`/`ask`）和期中/结课 `_exam(run)` 必掉逻辑；7 周快局保持 `run.weekInSession`（`1..7`）。

15. **IF 剧情文案的 7 周 / 24 周跨度中英文适配**
    - `lib/domain/engine/campus_if_catalog.dart`：对 `stage1/2/3` 中英文里硬编码的“第七周 / 这七周 / 七周”以及“seventh-week / seven weeks / Seven weeks”按 `run.campaignWeeks` 做跨度适配（复用或抽离 `campus_r101_endings.dart` 的跨度适配函数）。

16. **新旧结局表统一、补齐海报金句与 5 个分支结局的英文翻译**
    - `lib/domain/engine/campus_requirements.dart`：如无外部/测试引用，移除已废弃的 `legacyRoguelikeEndingCatalog` 死代码。
    - `lib/domain/engine/campus_r101_endings.dart`：
      - 为 `roguelikeEndingCatalog` 全部 20 个结局补齐凝练的 `posterQuoteZh` 和地道英文 `posterQuoteEn`。
      - 为 5 个中文分支结局独白补齐对应的地道英文独白，并在 `r101EndingFor` 中同步替换 `monologueEn`：
        - `_slothStreamMonologueEn`（刷切片/挂直播分支）
        - `_slothSleepMonologueEn`（午觉嗜睡分支）
        - `_vaingloryBMonologueEn`（学术注水/体面汇报分支）
        - `_galaxyStreamerMonologueEn`（自己开播分支）
        - `_wandererLightMonologueEn`（轻装穷游分支）
      - 确保中英文分支独白都经过 `_adaptCampaignSpanZh` / `_adaptCampaignSpanEn` 跨度适配。

17. **补全 11 个遗漏成就的地道英文标题**
    - `lib/domain/engine/campus_achievement_engine.dart` 的 `campusAchievementTitleEn` 补全：
      - `'academic_evergreen' => 'Academic Evergreen'`
      - `'code_sleepless' => 'Sleepless Code'`
      - `'full_stack_generalist' => 'Full-Stack Generalist'`
      - `'dayuwan_regular' => 'Dayu Bay Regular'`
      - `'shop_regular' => 'Campus Store Regular'`
      - `'dorm_mushroom' => 'Dorm Hermit'`
      - `'treasure_bag' => 'Treasure Bag'`
      - `'parallel_self' => 'Parallel Selves'`
      - `'rare_collector' => 'Rare Collector'`
      - `'gear_catalog' => 'Gear Catalog'`
      - `'heartbeats' => 'Heartbeats'`

18. **更新过时文档**
    - `flutter_app/README.md:35`：将已删除的 AVD 造型和 `assets/ui/AVD-credits.txt` 描述更新为当前的 Wataokiba 立绘系统与 `assets/ui/WATAOKIBA-credits.txt`。
