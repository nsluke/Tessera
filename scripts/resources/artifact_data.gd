class_name ArtifactData
extends Resource
## Resource defining an artifact that can be purchased from the shop

enum EffectType {
	PASSIVE,   # Passive bonus (e.g., +1 to all d4 rolls)
	RESOURCE,  # Resource modifier (extra hands/discards/rerolls)
	DICE       # Adds a unique die to the player's bag
}

@export var id: String
@export var name: String
@export_multiline var description: String
@export var cost: int
@export_range(1, 3) var rarity: int = 1  # 1=common, 2=uncommon, 3=rare
@export var effect_type: EffectType
@export var effect_data: Dictionary  # Flexible effect parameters

# Effect data keys by type:
# PASSIVE:
#   "die_faces_bonus": {faces: int, bonus: int}  # +bonus to all dice with X faces
#   "hand_type_bonus": {hand_type: int, bonus: int}  # +bonus multiplier for hand type
#   "coins_per_subround": int  # Extra coins each subround
#   "score_multiplier": float  # Multiply final score by this
#
# RESOURCE:
#   "bonus_hands": int
#   "bonus_discards": int
#   "bonus_rerolls": int
#
# DICE:
#   "unique_die": UniqueDieData  # The unique die to add


func get_rarity_name() -> String:
	match rarity:
		1: return "Common"
		2: return "Uncommon"
		3: return "Rare"
		_: return "Unknown"


func get_rarity_color() -> Color:
	match rarity:
		1: return Color(0.7, 0.7, 0.7)  # Gray
		2: return Color(0.2, 0.8, 0.4)  # Green
		3: return Color(0.8, 0.6, 0.2)  # Gold
		_: return Color.WHITE
