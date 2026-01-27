# Data Model: Custom Bags (Vulcan Mode)

**Feature**: 001-custom-bags
**Date**: 2026-01-26

## Entity Overview

```
BagData (extended)
    ├── game_mode: GameMode enum
    ├── tray_size: int
    ├── scoring_type: ScoringType enum
    └── mode_config: Dictionary (mode-specific settings)

VulcanDieData extends Resource
    └── faces: Array[DieFace] (6 faces)

DieFace extends Resource
    ├── resource_type: ResourceType enum
    └── value: int

ResourcePool
    ├── pentacles: int
    ├── diamonds: int
    ├── leaves: int
    └── coins: int
```

---

## Enums

### GameMode
```gdscript
enum GameMode {
    STANDARD,   # Original Tessera: (Sum - Lowest) × Multiplier scoring
    YAHTZEE,    # Category-based scoring (existing all_d6 mode)
    VULCAN      # Resource collection + die face upgrades
}
```

### ScoringType
```gdscript
enum ScoringType {
    HAND_TYPES,     # Standard: detect pairs, straights, etc.
    CATEGORIES,     # Yahtzee: fill category slots
    RESOURCES       # Vulcan: collect resource types
}
```

### ResourceType
```gdscript
enum ResourceType {
    PENTACLES,  # Win condition resource (like "score")
    DIAMONDS,   # Upgrade currency
    LEAVES,     # Upgrade currency
    COINS       # Upgrade currency (same name as Standard coins but separate)
}
```

---

## Entities

### BagData (Extended)

Current fields preserved:
- `id: String`
- `name: String`
- `description: String`
- `icon: String`
- `dice_config: Dictionary` (faces → count)
- `unlocked: bool`

New fields:
- `game_mode: GameMode` - Which game rules to use (default: STANDARD)
- `tray_size: int` - How many dice in hand (default: 7)
- `hands_per_subround: int` - Scoring attempts (default: 3)
- `discards_per_subround: int` - Discard actions (default: 2)
- `rerolls_per_subround: int` - Reroll actions (default: 2)
- `scoring_type: ScoringType` - How to calculate score
- `shop_always_open: bool` - Can access shop anytime (default: false)
- `mode_config: Dictionary` - Mode-specific settings (e.g., Vulcan target curve)

**Vulcan mode_config example**:
```gdscript
{
    "starting_target": 5,
    "target_increment": 3,  # 5 → 8 → 11 → ...
    "resource_types": [ResourceType.PENTACLES, ResourceType.DIAMONDS, ResourceType.LEAVES, ResourceType.COINS],
    "win_resource": ResourceType.PENTACLES
}
```

---

### VulcanDieData

A die specifically for Vulcan mode with individually tracked faces.

**Fields**:
- `faces: Array[DieFace]` - Exactly 6 faces
- `id: String` - Unique identifier for this die instance

**Methods**:
- `roll(rng: RandomNumberGenerator) -> DieFace` - Return random face
- `get_face(index: int) -> DieFace` - Get specific face (0-5)
- `set_face(index: int, face: DieFace)` - Update a face (for upgrades)

**Default state** (new die):
All 6 faces start as value 1, distributed across resource types:
- Face 0: 1 Pentacle
- Face 1: 1 Pentacle
- Face 2: 1 Diamond
- Face 3: 1 Diamond
- Face 4: 1 Leaves
- Face 5: 1 Coins

(Distribution TBD through playtesting)

---

### DieFace

A single face of a Vulcan die.

**Fields**:
- `resource_type: ResourceType` - Which resource this face yields
- `value: int` - How much of that resource (minimum 1)

**Immutable after creation** - upgrades create new DieFace instances.

---

### ResourcePool

Tracks player's current resources in Vulcan mode.

**Fields**:
- `pentacles: int` - Win condition resource
- `diamonds: int` - Upgrade currency
- `leaves: int` - Upgrade currency
- `coins: int` - Upgrade currency

**Methods**:
- `add(type: ResourceType, amount: int)` - Gain resources from roll
- `spend(type: ResourceType, amount: int) -> bool` - Spend if possible, return success
- `get(type: ResourceType) -> int` - Get current amount
- `reset()` - Clear all (for new subround/game)

---

### FaceUpgrade

Represents a purchasable upgrade in the Vulcan shop.

**Fields**:
- `upgrade_type: UpgradeType` - CHANGE_TYPE or INCREASE_VALUE
- `target_die_index: int` - Which die (0-2 initially, grows with purchases)
- `target_face_index: int` - Which face (0-5)
- `new_resource_type: ResourceType` - For CHANGE_TYPE upgrades
- `cost: Dictionary` - ResourceType → amount required

**UpgradeType enum**:
```gdscript
enum UpgradeType {
    CHANGE_TYPE,    # Change resource type (e.g., Leaves → Pentacles)
    INCREASE_VALUE  # Increase value by 1 (e.g., 1 → 2)
}
```

**Cost examples** (TBD through playtesting):
- Change to Pentacles: 3 Diamonds
- Change to Diamonds: 2 Leaves
- Change to Leaves: 2 Coins
- Change to Coins: 2 Diamonds
- Increase value: 2 of same resource type

---

## State Transitions

### Vulcan Game Flow

```
START
  ↓
[DRAW] → Fill tray to 3 dice from bag
  ↓
[ROLL] → Roll all dice, show faces
  ↓
[COLLECT] → Add face resources to ResourcePool
  ↓
[SHOP_AVAILABLE] → Player can open shop anytime
  ↓
[SCORE] → Dice return to bag, hands_remaining--
  ↓
hands_remaining > 0? → Yes → [DRAW]
  ↓ No
pentacles >= target? → Yes → [ADVANCE_SUBROUND]
  ↓ No
[GAME_OVER]
```

### Die Face Upgrade Flow

```
[SHOP_OPEN]
  ↓
Select die → Show 6 faces
  ↓
Select face → Show upgrade options
  ↓
Select upgrade → Check cost against ResourcePool
  ↓
Can afford? → Yes → Deduct resources, apply upgrade
  ↓ No
Show "insufficient resources"
```

---

## Relationships

```
BagData 1───* VulcanDieData (when game_mode == VULCAN)
VulcanDieData 1───6 DieFace
ResourcePool 1───1 VulcanManager (per game session)
FaceUpgrade *───1 VulcanDieData (target)
FaceUpgrade *───1 DieFace (target face)
```

---

## Migration Notes

**Existing BagData instances** (Standard, Yahtzee/Boxcars):
- Add `game_mode = GameMode.STANDARD` (default)
- Add `tray_size = 7` (existing behavior)
- Add `scoring_type = ScoringType.HAND_TYPES`
- Yahtzee detection moves from `id == "all_d6"` check to `game_mode == GameMode.YAHTZEE`

**GameManager**:
- Check `GameConfig.selected_bag.game_mode` to determine which logic to use
- Delegate to VulcanManager when mode is VULCAN
- Keep existing Standard/Yahtzee logic intact
