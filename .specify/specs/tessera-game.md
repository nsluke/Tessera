# Specification: Tessera

**Status**: Active Development
**Last Updated**: 2026-01-26
**Constitution**: v1.0.0

## Overview

Tessera is a 2D roguelike deck-builder where players use a bag of polyhedral dice instead of cards. The core hook: your lowest die becomes your score multiplier, creating tension between high rolls and consistent hands.

**Core Fantasy**: Chase big numbers while managing risk. Build combos with artifacts. Survive 28 escalating rounds.

**Inspiration**: Balatro (roguelike deck-builder structure, artifact synergies) + Yahtzee (dice scoring, hand types)

---

## Clarifications

### Session 2026-01-26
- Q: What happens when the player wins (completes all 28 subrounds)? → A: Simple text overlay for win/loss (meta-progression planned for future)

---

## User Scenarios & Testing

### User Story 1 - Core Gameplay Loop (Priority: P1)

A player draws dice, manipulates them, and scores to beat escalating targets across 7 rounds.

**Why this priority**: This IS the game. Without a functional scoring loop, nothing else matters.

**Independent Test**: Start game, complete one subround by scoring enough points to beat the target.

**Acceptance Scenarios**:

1. **Given** a new game, **When** I start, **Then** I have 7 dice in my tray, 3 hands, 2 discards, 2 rerolls
2. **Given** dice in my tray, **When** I click Score, **Then** my score is calculated using (Sum - Lowest) × (Lowest + Hand Bonus)
3. **Given** a round score >= target, **When** I complete scoring, **Then** I advance to the shop and next subround
4. **Given** I run out of hands before reaching target, **When** my last hand is scored, **Then** the game ends

---

### User Story 2 - Dice Manipulation (Priority: P1)

A player uses Discards and Rerolls to improve their hand before scoring.

**Why this priority**: Manipulation is where strategy lives. Without it, the game is pure luck.

**Independent Test**: Use Discard to swap bad dice, use Reroll to fix a single die, then score.

**Acceptance Scenarios**:

1. **Given** I have discards remaining, **When** I select dice and click Discard, **Then** selected dice move to graveyard, new dice are drawn and rolled
2. **Given** I have rerolls remaining, **When** I select exactly 1 die and click Reroll, **Then** that die is re-rolled in place
3. **Given** I have 0 discards remaining, **When** I try to discard, **Then** the action is blocked
4. **Given** I select more than 1 die, **When** I try to reroll, **Then** the action is blocked (reroll requires exactly 1)

---

### User Story 3 - Shop & Artifacts (Priority: P2)

After beating a subround target, a player visits a shop to spend coins on artifacts that modify future gameplay.

**Why this priority**: Progression and build variety. Makes runs feel different.

**Independent Test**: Beat a subround, buy an artifact from the shop, see its effect apply in the next subround.

**Acceptance Scenarios**:

1. **Given** I beat the target score, **When** I complete the subround, **Then** I earn coins (base 10 + score bonus)
2. **Given** the shop is open, **When** I view artifacts, **Then** I see 5 purchasable options with names, descriptions, costs
3. **Given** I have enough coins, **When** I purchase an artifact, **Then** coins are deducted and artifact is added to my inventory
4. **Given** I own a resource artifact (+1 reroll), **When** I start a new subround, **Then** I have 3 rerolls instead of 2

---

### User Story 4 - Bag Management (Priority: P2)

A player's dice cycle from Bag → Tray → Graveyard → Bag, and they can view what remains.

**Why this priority**: Strategic depth. Knowing what dice are left informs discard decisions.

**Independent Test**: Play multiple hands, view bag contents, observe dice cycling back when bag empties.

**Acceptance Scenarios**:

1. **Given** dice are scored, **When** they leave the tray, **Then** they move to the graveyard
2. **Given** the bag is empty and I need dice, **When** I draw, **Then** graveyard shuffles back into bag
3. **Given** any game state, **When** I click View Bag, **Then** I see remaining dice counts by type

---

### User Story 5 - Yahtzee Mode (Priority: P3)

When selecting the "all d6" bag, the game switches to Yahtzee-style category scoring.

**Why this priority**: Alternate mode for variety. Not core to the main experience.

**Independent Test**: Select all_d6 bag, play through scoring with category selection.

**Acceptance Scenarios**:

1. **Given** I select the all_d6 bag, **When** the game starts, **Then** Yahtzee mode activates with category selector
2. **Given** I score in Yahtzee mode, **When** I submit dice, **Then** I must choose a category (Ones, Full House, etc.)
3. **Given** a category is filled, **When** I try to select it again, **Then** it is unavailable

---

### Edge Cases

- **Empty Bag + Empty Graveyard**: Cannot happen in normal play (28 dice, 7 in tray max). If it did, game would stall.
- **All dice same value**: Scores as Tessera (+20 bonus) - the jackpot hand.
- **No valid hand type**: Scores as High Roll (+0 bonus) - floor case.
- **Wild dice in hand detection**: Wild dice can fill gaps in straights or count as any value for sets.
- **Game end (win or loss)**: Display simple text overlay ("Victory!" / "Game Over"). Future: meta-progression with run stats.

---

## Requirements

### Functional Requirements - Core Loop

- **FR-001**: Game MUST support 7 rounds with 4 subrounds each (28 total)
- **FR-002**: Each subround MUST provide 3 hands, 2 discards, 2 rerolls (before artifact bonuses)
- **FR-003**: Tray MUST hold exactly 7 dice at start of each hand
- **FR-004**: Scoring MUST follow formula: (Sum - Lowest) × (Lowest + Hand Bonus)
- **FR-005**: Target scores MUST escalate: base 100, multiplied by round/subround progression

### Functional Requirements - Hand Types

- **FR-010**: System MUST detect 9 hand types: High Roll, Pair, Two Pair, Three of a Kind, Straight (5 sequential), Full House, Four of a Kind, Five of a Kind, Tessera (7 of a kind)
- **FR-011**: Hand bonuses MUST be: 0, 1, 2, 3, 4, 5, 7, 10, 20 respectively
- **FR-012**: Wild dice MUST count as any value for hand detection purposes

### Functional Requirements - Dice & Bag

- **FR-020**: Default bag MUST contain 28 dice: 4 each of d4, d6, d8, d10, d12, d20
- **FR-021**: Dice MUST cycle: Bag → Tray → Graveyard → Bag (when bag empties)
- **FR-022**: All randomness MUST use seedable RNG for future replay support

### Functional Requirements - Economy & Progression

- **FR-030**: Players MUST earn coins on subround completion (base 10 + score-based bonus)
- **FR-031**: Shop MUST appear after each subround completion
- **FR-032**: Shop MUST offer 5 artifacts from available pool
- **FR-033**: Artifacts MUST NOT be purchasable twice (removed from pool once owned)

### Functional Requirements - Artifacts

- **FR-040**: Passive artifacts MUST apply automatically (score multipliers, hand bonuses, coin generation)
- **FR-041**: Resource artifacts MUST add to starting resources each subround
- **FR-042**: Unique dice artifacts MUST add special dice to the bag with effects (wild, value mod, triggers)

### Key Entities

- **Die**: Polyhedral die with faces (4, 6, 8, 10, 12, 20), current rolled value, visual state
- **Bag**: Collection of undrawn dice, shuffled with seeded RNG
- **Tray**: Active hand of 7 dice being manipulated and scored
- **Graveyard**: Scored/discarded dice waiting to recycle
- **Artifact**: Purchasable upgrade with effect type (passive, resource, unique die), cost, rarity
- **Unique Die**: Special die with effects (wild, value modifier, trigger bonuses)

---

## Success Criteria

### Measurable Outcomes

- **SC-001**: Player can complete a full game (28 subrounds) in a single session
- **SC-002**: Core loop is understandable within first 2 subrounds without tutorial
- **SC-003**: Players can identify winning/losing strategies after 3-5 runs
- **SC-004**: Artifact choices create meaningfully different run experiences
- **SC-005**: Game feels satisfying when hitting big scores (visual/audio feedback)
- **SC-006**: Loss feels fair - player can identify what they could have done differently

---

## Current Implementation Status

### Completed
- Core game loop (draw, action, score, result states)
- Full scoring engine with 9 hand types + wild dice support
- Dice manipulation (discard, reroll) with resource tracking
- Shop system with 14+ artifacts (passive, resource, unique dice)
- Coin economy with subround rewards
- Artifact inventory display in HUD
- Bag/graveyard cycling with view popup
- Yahtzee alternate mode (all_d6 bag)
- State machine (GameManager) with 8 states
- Score preview and lowest die highlighting
- Animations for rolling, selection, scoring

### Not Yet Implemented
- Win/loss end screens with stats (current: simple text overlay; future: meta-progression system)
- Sound and music
- Seeded run UI (RNG infrastructure exists)
- Save/load system
- Tutorial or onboarding
- Balance tuning (artifact costs, target scaling)

---

## Open Questions (for playtesting)

These are design questions to answer through playing, not upfront decisions:

1. **Is the lowest-die-as-multiplier mechanic fun?** Does it create interesting tension or just feel punishing?
2. **Is the target scaling curve right?** Too easy = boring. Too hard = frustrating.
3. **Are artifacts impactful enough?** Do they change strategy or just provide marginal bonuses?
4. **Is 7 dice the right hand size?** More = more combos but slower. Fewer = faster but luck-dominated.
5. **Does the shop pace feel right?** Every subround may be too frequent. Every round may be too sparse.

These questions should be answered by building and playing, per Constitution Principle I (Gameplay Discovery First).
