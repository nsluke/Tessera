class_name DieFace
extends Resource
## A single face of a Vulcan die - has a resource type and value

var resource_type: BagData.ResourceType = BagData.ResourceType.PENTACLES
var value: int = 1


static func create(type: BagData.ResourceType, val: int = 1) -> DieFace:
	var face := DieFace.new()
	face.resource_type = type
	face.value = val
	return face


func get_display_text() -> String:
	var type_name := get_resource_name()
	return "%d %s" % [value, type_name]


func get_resource_name() -> String:
	match resource_type:
		BagData.ResourceType.PENTACLES:
			return "Pentacles"
		BagData.ResourceType.DIAMONDS:
			return "Diamonds"
		BagData.ResourceType.LEAVES:
			return "Leaves"
		BagData.ResourceType.COINS:
			return "Coins"
		_:
			return "Unknown"


func get_resource_icon() -> String:
	match resource_type:
		BagData.ResourceType.PENTACLES:
			return "⭐"
		BagData.ResourceType.DIAMONDS:
			return "💎"
		BagData.ResourceType.LEAVES:
			return "🍃"
		BagData.ResourceType.COINS:
			return "💵"
		_:
			return "?"


func duplicate_face() -> DieFace:
	return DieFace.create(resource_type, value)
