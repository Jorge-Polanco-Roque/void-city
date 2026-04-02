extends Node

signal inventory_changed

# Item database
var item_db := {
	"potion": {"name": "POTION", "desc": "Restores 30 HP", "type": "heal", "value": 30, "icon": "+"},
	"hyper_potion": {"name": "HYPER POTION", "desc": "Restores 80 HP", "type": "heal", "value": 80, "icon": "++"},
	"void_shard": {"name": "VOID SHARD", "desc": "A fragment of the void. Boosts attack by 10 in battle", "type": "buff_atk", "value": 10, "icon": "*"},
	"neural_dampener": {"name": "NEURAL DAMPENER", "desc": "Reduces enemy damage for 2 turns", "type": "buff_def", "value": 2, "icon": "#"},
	"nano_kit": {"name": "NANO KIT", "desc": "Full HP restore", "type": "heal", "value": 999, "icon": "!"},
	"data_chip": {"name": "DATA CHIP", "desc": "Contains encrypted intel. Key item", "type": "key", "value": 0, "icon": "?"},
	"expired_ramen": {"name": "EXPIRED RAMEN", "desc": "Restores 10 HP. Questionable.", "type": "heal", "value": 10, "icon": "~"},
	"dream_dust": {"name": "DREAM DUST", "desc": "Puts enemy to sleep for 2 turns. They cannot attack.", "type": "sleep", "value": 2, "icon": "zzZ"},
}

# Player inventory: {"item_id": count}
var items := {}

func _ready() -> void:
	add_to_group("inventory")
	# Start with some items
	_load_from_save()

func _load_from_save() -> void:
	var data = SaveManager.save_data
	if data.has("inventory"):
		items = data["inventory"]
	else:
		items = {"potion": 1}

func save_inventory() -> void:
	SaveManager.save_data["inventory"] = items.duplicate()

func add_item(item_id: String, count: int = 1) -> void:
	if item_db.has(item_id):
		items[item_id] = items.get(item_id, 0) + count
		inventory_changed.emit()

func remove_item(item_id: String, count: int = 1) -> bool:
	if items.get(item_id, 0) >= count:
		items[item_id] -= count
		if items[item_id] <= 0:
			items.erase(item_id)
		inventory_changed.emit()
		return true
	return false

func has_item(item_id: String) -> bool:
	return items.get(item_id, 0) > 0

func get_item_count(item_id: String) -> int:
	return items.get(item_id, 0)

func get_item_list() -> Array:
	var list := []
	for item_id in items:
		if items[item_id] > 0 and item_db.has(item_id):
			list.append({"id": item_id, "count": items[item_id], "data": item_db[item_id]})
	return list
