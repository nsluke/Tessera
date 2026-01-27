# Tasks: Custom Bags (Vulcan Mode)

**Input**: Design documents from `/specs/001-custom-bags/`
**Prerequisites**: plan.md, spec.md, data-model.md

**Tests**: Not required (per constitution - manual playtesting only)

**Organization**: Tasks follow plan milestones, mapping to user stories for playable checkpoints.

## Format: `[ID] [P?] [Story?] Description`

- **[P]**: Can run in parallel (different files, no dependencies)
- **[Story]**: Which user story this task belongs to (e.g., US1, US2, US3)
- Include exact file paths in descriptions

---

## Phase 1: Setup (Enums & BagData Extension)

**Purpose**: Extend core data structures to support multiple game modes

- [ ] T001 [P] Add GameMode, ScoringType, ResourceType enums in scripts/resources/bag_data.gd
- [ ] T002 [P] Add game_mode, tray_size, hands/discards/rerolls_per_subround, scoring_type, shop_always_open, mode_config fields to BagData in scripts/resources/bag_data.gd
- [ ] T003 Update existing Standard bag definition with default game_mode=STANDARD in scripts/main/bag_selection.gd
- [ ] T004 Update existing Yahtzee bag to use game_mode=YAHTZEE instead of id check in scripts/main/bag_selection.gd

**Checkpoint**: Existing game still works, BagData now supports mode configuration

---

## Phase 2: Foundational (Vulcan Resources)

**Purpose**: Create Vulcan-specific data types - BLOCKS all Vulcan implementation

**⚠️ CRITICAL**: No Vulcan gameplay can be built until these resources exist

- [ ] T005 [P] Create DieFace resource (resource_type, value) in scripts/resources/die_face.gd
- [ ] T006 [P] Create ResourcePool class (pentacles, diamonds, leaves, coins, add/spend/get methods) in scripts/resources/resource_pool.gd
- [ ] T007 Create VulcanDieData resource (faces array, roll method, get/set_face) in scripts/resources/vulcan_die_data.gd (depends on T005)
- [ ] T008 Add Vulcan bag definition to bag_selection.gd with game_mode=VULCAN, tray_size=3, hands=6, discards=0, rerolls=0

**Checkpoint**: All Vulcan data types exist, Vulcan bag appears in selection (but doesn't play yet)

---

## Phase 3: User Story 2 - Vulcan Core Loop (Priority: P1) 🎯 MVP

**Goal**: Roll 3 dice, collect resources, win/lose based on Pentacles target

**Independent Test**: Start Vulcan, roll dice, see resources collected, complete 6 hands, win if pentacles >= 5

### Implementation for Vulcan Core Loop

- [ ] T009 [P] [US2] Create VulcanDie scene (displays resource icon + value) in scenes/components/vulcan_die.tscn and scripts/components/vulcan_die.gd
- [ ] T010 [P] [US2] Create VulcanHUD scene (4 resource counters, target display, hands remaining) in scenes/components/vulcan_hud.tscn and scripts/components/vulcan_hud.gd
- [ ] T011 [US2] Create VulcanManager (game loop: draw→roll→collect→score, win/lose check) in scripts/managers/vulcan_manager.gd
- [ ] T012 [US2] Create VulcanTray component (holds 3 VulcanDie instances) in scripts/components/vulcan_tray.gd
- [ ] T013 [US2] Create vulcan_game.tscn scene with VulcanManager, VulcanTray, VulcanHUD in scenes/main/vulcan_game.tscn
- [ ] T014 [US2] Wire bag_selection to load vulcan_game.tscn when Vulcan bag selected in scripts/main/bag_selection.gd
- [ ] T015 [US2] Add Roll and Score buttons to VulcanHUD, wire to VulcanManager actions

**Checkpoint**: Can play Vulcan core loop - roll 3 dice, collect resources, win/lose on Pentacles

---

## Phase 4: User Story 3 - Die Face Upgrades (Priority: P1)

**Goal**: Spend resources to upgrade individual die faces (change type or increase value)

**Independent Test**: Collect Diamonds, open shop, upgrade a face from "1 Leaves" to "1 Pentacles"

### Implementation for Die Face Upgrades

- [ ] T016 [P] [US3] Create FaceUpgradePanel scene (shows 6 faces of selected die, upgrade options) in scenes/components/face_upgrade_panel.tscn and scripts/components/face_upgrade_panel.gd
- [ ] T017 [P] [US3] Create VulcanShop scene (list of owned dice, open upgrade panel on click) in scenes/components/vulcan_shop.tscn and scripts/components/vulcan_shop.gd
- [ ] T018 [US3] Implement upgrade_face method in VulcanManager (deduct resources, update DieFace) in scripts/managers/vulcan_manager.gd
- [ ] T019 [US3] Add Shop button to VulcanHUD, wire to show/hide VulcanShop overlay
- [ ] T020 [US3] Implement change_resource_type upgrade in FaceUpgradePanel (cost: 3 of another resource)
- [ ] T021 [US3] Implement increase_value upgrade in FaceUpgradePanel (cost: 2 of same resource type)
- [ ] T022 [US3] Add visual feedback when upgrade applied (die face updates, resource pool decreases)

**Checkpoint**: Can upgrade die faces, feel progression between rolls

---

## Phase 5: User Story 4 - Buy New Dice (Priority: P2)

**Goal**: Purchase additional dice to expand the bag

**Independent Test**: Buy a 4th die, observe it enters bag rotation

### Implementation for Buy New Dice

- [ ] T023 [US4] Add "Buy New Die" option to VulcanShop with cost display in scripts/components/vulcan_shop.gd
- [ ] T024 [US4] Implement buy_die method in VulcanManager (create VulcanDieData with default faces, add to bag) in scripts/managers/vulcan_manager.gd
- [ ] T025 [US4] Implement bag cycling for Vulcan (draw 3 from larger pool, graveyard shuffle) in scripts/managers/vulcan_manager.gd
- [ ] T026 [US4] Update VulcanShop to show all owned dice (including new purchases) for upgrade selection

**Checkpoint**: Can buy dice, bag grows, still draw 3

---

## Phase 6: User Story 5 - Vulcan Target Progression (Priority: P2)

**Goal**: Pentacle targets escalate across subrounds

**Independent Test**: Beat target 5, see next target increase to 8

### Implementation for Target Progression

- [ ] T027 [US5] Implement target calculation in VulcanManager (5 → 8 → 11 → ... or configurable curve) in scripts/managers/vulcan_manager.gd
- [ ] T028 [US5] Add subround tracking (round/subround numbers) to VulcanManager
- [ ] T029 [US5] Update VulcanHUD to show current target and subround number
- [ ] T030 [US5] Implement advance_subround (reset hands, increase target, keep dice upgrades)
- [ ] T031 [US5] Implement game_over state (ran out of hands before target) with simple overlay

**Checkpoint**: Full Vulcan run possible with escalating difficulty

---

## Phase 7: User Story 1 - Bag Selection Integration (Priority: P1)

**Goal**: Clean bag selection with Vulcan as a distinct option

**Independent Test**: See Standard, Yahtzee, Vulcan in bag picker, each loads correct game

### Implementation for Bag Selection Integration

- [ ] T032 [US1] Update bag_card.gd to show game_mode indicator (Standard/Yahtzee/Vulcan) in scripts/components/bag_card.gd
- [ ] T033 [US1] Add Vulcan-specific description and icon to Vulcan bag definition
- [ ] T034 [US1] Ensure GameConfig stores selected bag and game_mode for reference in scripts/globals/game_config.gd
- [ ] T035 [US1] Add mode-specific tooltip explaining Vulcan mechanics on hover/selection

**Checkpoint**: Full game with 3 playable bags, clean mode switching

---

## Phase 8: Polish & Cross-Cutting Concerns

**Purpose**: Improvements that affect multiple user stories

- [ ] T036 [P] Add resource icons (Pentacle, Diamond, Leaf, Coin) as textures or unicode in assets/
- [ ] T037 [P] Add roll animation to VulcanDie (spin, settle on face)
- [ ] T038 Tune starting face distribution on dice (balance TBD through playtesting)
- [ ] T039 Tune upgrade costs (balance TBD through playtesting)
- [ ] T040 Tune target scaling curve (balance TBD through playtesting)
- [ ] T041 Add visual feedback when collecting resources (numbers fly to counters)
- [ ] T042 Ensure Vulcan uses seedable RNG for all randomness in scripts/managers/vulcan_manager.gd

---

## Dependencies & Execution Order

### Phase Dependencies

- **Phase 1 (Setup)**: No dependencies - start immediately
- **Phase 2 (Foundational)**: Depends on Phase 1 - BLOCKS all Vulcan gameplay
- **Phase 3 (US2 Core Loop)**: Depends on Phase 2 - **MVP TARGET**
- **Phase 4 (US3 Upgrades)**: Depends on Phase 3 (needs working dice to upgrade)
- **Phase 5 (US4 Buy Dice)**: Depends on Phase 4 (needs shop infrastructure)
- **Phase 6 (US5 Progression)**: Can parallel with Phase 5 after Phase 3
- **Phase 7 (US1 Integration)**: Depends on Phase 3 minimum, ideally after Phase 6
- **Phase 8 (Polish)**: Depends on all desired features being playable

### MVP Path (Fastest to Playable)

1. T001-T004 (Setup) → T005-T008 (Foundational) → T009-T015 (Core Loop)
2. **STOP AND PLAYTEST** - Is rolling dice and collecting resources fun?
3. If yes: Continue to T016-T022 (Upgrades)
4. **STOP AND PLAYTEST** - Do upgrades feel meaningful?
5. Continue based on what playtesting reveals

### Parallel Opportunities

Phase 2 parallel tasks:
```
T005 (DieFace) + T006 (ResourcePool) can run together
```

Phase 3 parallel tasks:
```
T009 (VulcanDie scene) + T010 (VulcanHUD scene) can run together
```

Phase 4 parallel tasks:
```
T016 (FaceUpgradePanel) + T017 (VulcanShop) can run together
```

---

## Task Summary

| Phase | User Story | Task Count | Parallel Tasks |
|-------|------------|------------|----------------|
| 1 Setup | - | 4 | 2 |
| 2 Foundational | - | 4 | 2 |
| 3 Core Loop | US2 | 7 | 2 |
| 4 Upgrades | US3 | 7 | 2 |
| 5 Buy Dice | US4 | 4 | 0 |
| 6 Progression | US5 | 5 | 0 |
| 7 Integration | US1 | 4 | 0 |
| 8 Polish | - | 7 | 2 |
| **Total** | | **42** | **10** |

**MVP Scope**: Phases 1-3 (15 tasks) = Playable Vulcan core loop

---

## Notes

- [P] tasks = different files, no dependencies
- [Story] label maps task to specific user story for traceability
- Per Constitution: playtest after each phase, iterate based on feel
- Balance values (costs, targets) are placeholders - tune through play
- Commit after each task or logical group to preserve working states
