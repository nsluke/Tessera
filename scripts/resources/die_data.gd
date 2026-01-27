class_name DieData
extends Resource
## Resource defining a die type (d4, d6, d8, d10, d12, d20)

@export var faces: int = 6
@export var texture: Texture2D
@export var color: Color = Color.WHITE


func roll(rng: RandomNumberGenerator) -> int:
	return rng.randi_range(1, faces)
