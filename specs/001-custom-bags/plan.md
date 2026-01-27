# Implementation Plan: Custom Bags (Vulcan Mode)

**Branch**: `001-custom-bags` | **Date**: 2026-01-26 | **Spec**: [spec.md](./spec.md)
**Input**: Feature specification from `/specs/001-custom-bags/spec.md`

## Summary

Extend the bag system to support fundamentally different game modes. First implementation: Vulcan, a dice-building mode where players upgrade die faces to collect resources and meet Pentacle targets.

**Key Changes**:

1. Extend BagData to define game mode, tray size, and scoring type
2. Create Vulcan-specific resources (VulcanDie, DieFace, ResourcePool)
3. Create VulcanGameManager or mode-aware GameManager
4. Build Vulcan shop UI for face upgrades
5. Update HUD to show 4 resource types

## Technical Context

**Language/Version**: GDScript (Godot 4.x stable)
**Primary Dependencies**: Godot Engine built-ins only
**Storage**: N/A (all state in memory during run)
**Testing**: Manual playtesting (per constitution)
**Target Platform**: Desktop (Windows, Mac, Linux), 1920x1080
**Project Type**: Single Godot project
**Performance Goals**: 60 fps, instant UI response
**Constraints**: Seedable RNG for all randomness
**Scale/Scope**: Single-player, single-session runs

## Constitution Check

*GATE: Must pass before implementation. Per Constitution v1.0.0:*

| Principle | Status | Notes |
|-----------|--------|-------|
| I. Gameplay Discovery First | ✅ PASS | Vulcan is exploratory - many Open Questions to answer through play |
| II. Rapid Iteration | ✅ PASS | Plan builds minimal playable Vulcan first, then iterate |
| III. Playable Simplicity | ✅ PASS | Extends existing patterns (GameManager states, BagData), no new abstractions |

**Technical Constraints**:
- [x] GDScript only
- [x] Godot 4.x stable
- [x] Seedable RNG
- [x] SignalBus for events
- [x] State machine for flow

**No violations requiring justification.**

## Project Structure

### Documentation (this feature)

```text
specs/001-custom-bags/
├── plan.md              # This file
├── data-model.md        # Entity definitions
└── tasks.md             # Implementation tasks (via /speckit.tasks)
```

### Source Code (Godot project)

```text
scripts/
├── resources/
│   ├── bag_data.gd          # MODIFY: Add game_mode, tray_size, scoring_type
│   ├── vulcan_die_data.gd   # NEW: Die with 6 tracked faces
│   ├── die_face.gd          # NEW: Resource type + value
│   └── resource_pool.gd     # NEW: Track 4 resource types
├── managers/
│   ├── game_manager.gd      # MODIFY: Mode-aware logic, delegate to mode handlers
│   └── vulcan_manager.gd    # NEW: Vulcan-specific game logic
├── components/
│   ├── vulcan_shop.gd       # NEW: Face upgrade UI
│   ├── vulcan_hud.gd        # NEW: 4-resource display
│   ├── vulcan_die.gd        # NEW: Die component showing resource faces
│   └── face_upgrade_panel.gd # NEW: UI to select face and upgrade
├── main/
│   └── bag_selection.gd     # MODIFY: Add Vulcan bag option
└── globals/
    └── game_config.gd       # MODIFY: Store game mode

scenes/
├── components/
│   ├── vulcan_die.tscn      # NEW
│   ├── vulcan_shop.tscn     # NEW
│   ├── vulcan_hud.tscn      # NEW
│   └── face_upgrade_panel.tscn # NEW
└── main/
    └── vulcan_game.tscn     # NEW: Vulcan game scene (or modify main_game.tscn)
```

**Structure Decision**: Extend existing Godot structure. Vulcan-specific components are prefixed with `vulcan_` to keep them separate from Standard mode components. This allows parallel development without breaking existing gameplay.

## Implementation Approach

Per Constitution Principle II (Rapid Iteration), implementation is split into playable milestones:

### Milestone 1: Playable Vulcan Prototype
Get the core loop working with placeholder UI:
- BagData extended with `game_mode` enum
- VulcanDie with 6 faces, each face has resource_type + value
- Basic roll → collect resources → check target flow
- Hardcoded upgrade costs (no shop yet, just debug buttons)

**Playable checkpoint**: Can roll 3 dice, see resources collected, win/lose based on Pentacles.

### Milestone 2: Face Upgrade Shop
- VulcanShop UI for upgrading faces
- Change type and increase value upgrades
- Resource spending

**Playable checkpoint**: Can roll, collect, upgrade, roll again, feel progression.

### Milestone 3: Buy New Dice + Polish
- Purchase new dice for bag
- Bag cycling (draw 3 from larger pool)
- Target escalation
- Full Vulcan HUD

**Playable checkpoint**: Complete Vulcan run possible.

### Milestone 4: Bag Selection Integration
- Vulcan appears in bag selection
- Clean mode switching between Standard/Yahtzee/Vulcan

**Playable checkpoint**: Full game with 3 playable bags.

## Complexity Tracking

> No violations - no entries needed.

## Open Questions (to resolve through playtesting)

These are explicitly NOT specified upfront, per Constitution Principle I:

1. Starting die face distribution (identical vs varied)
2. Upgrade costs for each resource type
3. Target scaling curve (5 → 8 → 12 → ?)
4. New die purchase cost
5. 6 hands per subround - right number?

## Next Steps

Run `/speckit.tasks` to generate the task list from this plan.
