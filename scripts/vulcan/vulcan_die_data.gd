class_name VulcanDieData
extends Resource
## A die specifically for Vulcan mode with 6 individually tracked faces

var id: String = ""
var faces: Array[DieFace] = []


static func create_default(die_id: String = "") -> VulcanDieData:
	## Create a new die with default face distribution:
	## 2 Pentacles, 2 Diamonds, 1 Leaves, 1 Coins (all value 1)
	var die := VulcanDieData.new()
	die.id = die_id if die_id != "" else str(randi())

	# Default distribution - 2 Pentacles, 2 Diamonds, 1 Leaves, 1 Coins
	die.faces.append(DieFace.create(BagData.ResourceType.PENTACLES, 1))
	die.faces.append(DieFace.create(BagData.ResourceType.PENTACLES, 1))
	die.faces.append(DieFace.create(BagData.ResourceType.DIAMONDS, 1))
	die.faces.append(DieFace.create(BagData.ResourceType.DIAMONDS, 1))
	die.faces.append(DieFace.create(BagData.ResourceType.LEAVES, 1))
	die.faces.append(DieFace.create(BagData.ResourceType.COINS, 1))

	return die


func roll(rng: RandomNumberGenerator) -> DieFace:
	## Roll the die and return the face that comes up
	var index := rng.randi_range(0, 5)
	return faces[index]


func get_face(index: int) -> DieFace:
	if index < 0 or index >= faces.size():
		return null
	return faces[index]


func set_face(index: int, new_face: DieFace) -> void:
	if index >= 0 and index < faces.size():
		faces[index] = new_face


func upgrade_face_type(index: int, new_type: BagData.ResourceType) -> void:
	## Change a face's resource type (keeps same value)
	var face := get_face(index)
	if face:
		faces[index] = DieFace.create(new_type, face.value)


func upgrade_face_value(index: int) -> void:
	## Increase a face's value by 1
	var face := get_face(index)
	if face:
		faces[index] = DieFace.create(face.resource_type, face.value + 1)


func get_faces_summary() -> String:
	var parts: Array[String] = []
	for i in range(faces.size()):
		parts.append("%d: %s" % [i + 1, faces[i].get_display_text()])
	return "\n".join(parts)


func count_resource_faces(type: BagData.ResourceType) -> int:
	var count := 0
	for face in faces:
		if face.resource_type == type:
			count += 1
	return count


func get_total_resource_value(type: BagData.ResourceType) -> int:
	var total := 0
	for face in faces:
		if face.resource_type == type:
			total += face.value
	return total
