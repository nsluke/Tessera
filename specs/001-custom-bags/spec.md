# Feature Specification: Custom Bags

**Feature Branch**: `001-custom-bags`
**Created**: 2026-01-26
**Status**: Draft
**Constitution**: v1.0.0

## Overview

Custom Bags transform Tessera from a single game mode into a platform for multiple distinct dice games. Each bag defines its own dice composition, tray size, scoring mechanics, resources, and win conditions.

**First Implementation**: Vulcan - a dice-building mode where players upgrade die faces to collect resources.

---

## User Scenarios & Testing

### User Story 1 - Bag Selection (Priority: P1)

A player chooses which bag to play at the start of a run, understanding that each bag offers a fundamentally different game experience.

**Why this priority**: Without bag selection, custom bags can't be played.

**Independent Test**: Start game, see bag options, select Vulcan, confirm game loads with Vulcan rules.

**Acceptance Scenarios**:

1. **Given** the bag selection screen, **When** I view available bags, **Then** I see Standard, Yahtzee (all_d6), and Vulcan with descriptions
2. **Given** bag options displayed, **When** I select Vulcan, **Then** the game starts with Vulcan's rules (3 dice, resource-based scoring)
3. **Given** bag options displayed, **When** I hover/click a bag, **Then** I see a summary of its unique mechanics

---

### User Story 2 - Vulcan Core Loop (Priority: P1)

A player plays the Vulcan dice-building mode: roll 3 dice, collect resources, upgrade dice, meet Pentacle targets.

**Why this priority**: This IS the new game mode. Core loop must work.

**Independent Test**: Play one Vulcan subround - roll, collect resources, upgrade a die face, meet Pentacle target.

**Acceptance Scenarios**:

1. **Given** a new Vulcan game, **When** it starts, **Then** I have 3 d6 dice in tray, each face showing "1" of a resource type
2. **Given** dice in tray, **When** I roll, **Then** each die shows a resource (Pentacles, Diamonds, Leaves, or Coins) with a value
3. **Given** a roll result, **When** I score, **Then** resources are added to my totals and dice return to bag
4. **Given** I've used all 6 hands, **When** subround ends, **Then** I win if Pentacles >= target, else lose
5. **Given** any point in Vulcan, **When** I open shop, **Then** I can buy upgrades and new dice (shop always accessible)

---

### User Story 3 - Die Face Upgrades (Priority: P1)

A player spends collected resources to upgrade individual die faces, changing resource type or increasing value.

**Why this priority**: Upgrades are the core progression mechanic of Vulcan.

**Independent Test**: Collect Diamonds, open shop, upgrade one face of a die from "1 Leaves" to "1 Pentacles".

**Acceptance Scenarios**:

1. **Given** the upgrade shop, **When** I select a die, **Then** I see all 6 faces and their current values
2. **Given** a face selected, **When** I choose "Change Type", **Then** I can pick a new resource type (costs vary by type)
3. **Given** a face selected, **When** I choose "Increase Value", **Then** the face value increases by 1 (e.g., 1→2)
4. **Given** insufficient resources, **When** I try to upgrade, **Then** the upgrade is blocked with clear feedback

---

### User Story 4 - Buy New Dice (Priority: P2)

A player purchases additional dice to add to their Vulcan bag, increasing the pool they draw from.

**Why this priority**: Bag expansion is secondary to face upgrades but adds strategic depth.

**Independent Test**: Buy a 4th die, observe it enters the bag rotation.

**Acceptance Scenarios**:

1. **Given** the shop, **When** I purchase a new die, **Then** it's added to my bag with default faces (all "1")
2. **Given** 4+ dice in bag, **When** I draw, **Then** I still draw exactly 3 (tray size unchanged)
3. **Given** dice in graveyard and empty bag, **When** I need to draw, **Then** graveyard shuffles back (same cycling as Standard)

---

### User Story 5 - Vulcan Target Progression (Priority: P2)

Pentacle targets escalate across subrounds, creating increasing challenge.

**Why this priority**: Without progression, there's no tension or win condition.

**Independent Test**: Complete subround 1 (target 5), see subround 2 target increase (target 8).

**Acceptance Scenarios**:

1. **Given** subround 1, **When** I check target, **Then** it shows "5 Pentacles"
2. **Given** I beat the target, **When** next subround starts, **Then** target increases (5 → 8 → 12 → ...)
3. **Given** I don't reach target after 6 hands, **When** subround ends, **Then** game over

---

### Edge Cases

- **All faces same resource**: Valid state - player chose to specialize
- **No Pentacle faces**: Player can lose if they upgrade away all Pentacle production
- **Empty bag mid-draw**: Graveyard shuffles back (same as Standard mode)
- **0 resources of upgrade type**: Cannot purchase that upgrade - button disabled

---

## Requirements

### Functional Requirements - Bag System

- **FR-001**: BagData MUST support custom scoring modes (Standard, Yahtzee, Vulcan, future modes)
- **FR-002**: BagData MUST define: dice composition, tray size, scoring formula/mode, starting resources, win condition type
- **FR-003**: Game MUST load appropriate rules based on selected bag
- **FR-004**: Bag selection screen MUST show all available bags with descriptions

### Functional Requirements - Vulcan Mode

- **FR-010**: Vulcan MUST start with 3 d6 dice, each with 6 faces defaulting to "1" of assigned resource
- **FR-011**: Vulcan MUST track 4 resource types: Pentacles, Diamonds, Leaves, Coins
- **FR-012**: Vulcan MUST use Pentacles as win condition (target per subround)
- **FR-013**: Vulcan targets MUST escalate: 5 → 8 → 12 → ... (formula TBD through playtesting)
- **FR-014**: Vulcan MUST provide 6 hands per subround, 0 discards, 0 rerolls
- **FR-015**: Vulcan shop MUST be accessible at any time (not just between subrounds)

### Functional Requirements - Die Face System

- **FR-020**: Each die MUST track 6 individual faces with resource type and value
- **FR-021**: Face upgrades MUST support: change resource type, increase value
- **FR-022**: Upgrade costs MUST be paid in Diamonds, Leaves, or Coins (costs TBD)
- **FR-023**: Die purchase MUST add new die to bag with default faces

### Key Entities

- **BagData** (extended): Now includes scoring_mode, tray_size, resource_types, win_condition_type, starting_resources
- **VulcanDie**: A d6 with 6 individually-tracked faces, each having resource_type and value
- **DieFace**: Single face of a die with resource_type (enum) and value (int)
- **ResourcePool**: Player's current totals of Pentacles, Diamonds, Leaves, Coins
- **FaceUpgrade**: Shop item that modifies a specific face of a specific die

---

## Success Criteria

### Measurable Outcomes

- **SC-001**: Player understands Vulcan's unique rules within first subround
- **SC-002**: Face upgrade decisions feel meaningful (not obvious "always do X")
- **SC-003**: Vulcan feels like a different game, not just reskinned Standard
- **SC-004**: Resource economy is balanced (can't trivially max everything)
- **SC-005**: Losing feels recoverable with better upgrade choices next run

---

## Open Questions (for playtesting)

Per Constitution Principle I (Gameplay Discovery First), these will be answered through play:

1. **Target scaling**: Is 5 → 8 → 12 the right curve? Too easy/hard?
2. **Upgrade costs**: What's the right balance for Diamonds/Leaves/Coins costs?
3. **Starting faces**: Should all 3 dice start identical, or with variety?
4. **New die cost**: How expensive should adding a 4th die be?
5. **Shop timing**: Is "always accessible" too easy? Should there be a cost to open shop?
6. **6 hands**: Is 6 the right number? More = more forgiving, fewer = tighter.
