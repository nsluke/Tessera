class_name ResourcePool
extends RefCounted
## Tracks player's current resources in Vulcan mode

var pentacles: int = 0
var diamonds: int = 0
var leaves: int = 0
var coins: int = 0


func add(type: BagData.ResourceType, amount: int) -> void:
	match type:
		BagData.ResourceType.PENTACLES:
			pentacles += amount
		BagData.ResourceType.DIAMONDS:
			diamonds += amount
		BagData.ResourceType.LEAVES:
			leaves += amount
		BagData.ResourceType.COINS:
			coins += amount


func spend(type: BagData.ResourceType, amount: int) -> bool:
	var current := get_amount(type)
	if current < amount:
		return false

	match type:
		BagData.ResourceType.PENTACLES:
			pentacles -= amount
		BagData.ResourceType.DIAMONDS:
			diamonds -= amount
		BagData.ResourceType.LEAVES:
			leaves -= amount
		BagData.ResourceType.COINS:
			coins -= amount

	return true


func get_amount(type: BagData.ResourceType) -> int:
	match type:
		BagData.ResourceType.PENTACLES:
			return pentacles
		BagData.ResourceType.DIAMONDS:
			return diamonds
		BagData.ResourceType.LEAVES:
			return leaves
		BagData.ResourceType.COINS:
			return coins
		_:
			return 0


func can_afford(type: BagData.ResourceType, amount: int) -> bool:
	return get_amount(type) >= amount


func can_afford_cost(cost: Dictionary) -> bool:
	for type in cost:
		if not can_afford(type, cost[type]):
			return false
	return true


func spend_cost(cost: Dictionary) -> bool:
	if not can_afford_cost(cost):
		return false

	for type in cost:
		spend(type, cost[type])
	return true


func reset() -> void:
	pentacles = 0
	diamonds = 0
	leaves = 0
	coins = 0


func to_dict() -> Dictionary:
	return {
		BagData.ResourceType.PENTACLES: pentacles,
		BagData.ResourceType.DIAMONDS: diamonds,
		BagData.ResourceType.LEAVES: leaves,
		BagData.ResourceType.COINS: coins
	}
