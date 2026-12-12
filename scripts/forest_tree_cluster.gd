class_name ForestTreeCluster
extends Node2D
## Data holder for a small grove. Each tree is rendered by its own Y-sorted TerrainProp sibling so
## soldiers, workers and the Titan walk in front of / behind individual trunks.

var _trees: Array[Dictionary] = []
var _colors: Dictionary = {}
var _harvest_colors: Dictionary = {}
var _tree_hp_max: float = 36.0


func _ready() -> void:
	set_process(false)


func _exit_tree() -> void:
	# NOTE: obstacle ids belong to the sector registry (cleared on load_sector), so only free the props here.
	for tree in _trees:
		var prop_raw: Variant = tree.get("prop", null)
		if prop_raw is TerrainProp and is_instance_valid(prop_raw):
			(prop_raw as TerrainProp).queue_free()


func setup(
	trees: Array[Dictionary],
	colors: Dictionary,
	lumber_per_tree: int = 20,
	harvest_colors: Dictionary = {},
	tree_sprite_id: String = "pine_tree"
) -> void:
	for old in _trees:
		var old_prop: Variant = old.get("prop", null)
		if old_prop is TerrainProp and is_instance_valid(old_prop):
			(old_prop as TerrainProp).queue_free()
	_trees.clear()
	_colors = colors
	_harvest_colors = harvest_colors

	var kind_cfg: Dictionary = TerrainPhysics.get_kind_cfg("tree")
	_tree_hp_max = maxf(1.0, float(kind_cfg.get("hp", 36.0)))
	var base_rx: float = float(kind_cfg.get("rx", 13.0))
	var base_ry: float = float(kind_cfg.get("ry", 7.0))
	var parent_node: Node = get_parent()

	var idx: int = 0
	for entry in trees:
		var item: Dictionary = entry.duplicate()
		item["lumber_remaining"] = maxi(1, lumber_per_tree)
		item["max_lumber"] = maxi(1, lumber_per_tree)
		item["claimed_by"] = 0
		item["choppers"] = 0
		item["hp"] = _tree_hp_max
		item["prop"] = null
		item["obs_id"] = -1
		var offset: Vector2 = item["offset"] as Vector2
		var s: float = float(item["scale"])
		if parent_node != null:
			var prop := TerrainProp.new()
			prop.position = position + offset
			parent_node.add_child(prop)
			prop.setup_tree(s, colors, harvest_colors, idx + int(absf(position.x)), tree_sprite_id)
			item["prop"] = prop
		item["obs_id"] = TerrainPhysics.register("tree", global_position + offset, base_rx * s, base_ry * s)
		_trees.append(item)
		idx += 1


func _tree_prop(tree_index: int) -> TerrainProp:
	if tree_index < 0 or tree_index >= _trees.size():
		return null
	var raw: Variant = _trees[tree_index].get("prop", null)
	if raw is TerrainProp and is_instance_valid(raw):
		return raw as TerrainProp
	return null


func _mark_stump(tree_index: int) -> void:
	var tree: Dictionary = _trees[tree_index]
	tree["claimed_by"] = 0
	tree["choppers"] = 0
	var oid: int = int(tree.get("obs_id", -1))
	if oid >= 0:
		TerrainPhysics.set_alive(oid, false)
	var prop: TerrainProp = _tree_prop(tree_index)
	if prop != null:
		prop.set_state("stump")


func has_harvestable_trees() -> bool:
	for tree in _trees:
		if int(tree["lumber_remaining"]) > 0:
			return true
	return false


func is_tree_harvestable(tree_index: int) -> bool:
	if tree_index < 0 or tree_index >= _trees.size():
		return false
	return int(_trees[tree_index]["lumber_remaining"]) > 0


func get_tree_count() -> int:
	return _trees.size()


func get_tree_world_pos(tree_index: int) -> Vector2:
	if tree_index < 0 or tree_index >= _trees.size():
		return global_position
	return to_global(_trees[tree_index]["offset"] as Vector2)


func get_tree_scale(tree_index: int) -> float:
	if tree_index < 0 or tree_index >= _trees.size():
		return 1.0
	return float(_trees[tree_index]["scale"])


func get_tree_footprint(tree_index: int) -> Vector2:
	var s: float = get_tree_scale(tree_index)
	var kc: Dictionary = TerrainPhysics.get_kind_cfg("tree")
	return Vector2(float(kc.get("rx", 13.0)) * s, float(kc.get("ry", 7.0)) * s)


func sync_depth_bands(player_split_y: float, behind_z: int, front_z: int, enemy_titan: EnemyTitan = null) -> void:
	for tree in _trees:
		var prop_raw: Variant = tree.get("prop", null)
		if not (prop_raw is TerrainProp) or not is_instance_valid(prop_raw):
			continue
		var prop: TerrainProp = prop_raw as TerrainProp
		var z: int = front_z if prop.global_position.y > player_split_y else behind_z
		if z == front_z and enemy_titan != null and is_instance_valid(enemy_titan):
			if absf(prop.global_position.x - enemy_titan.global_position.x) < enemy_titan.hull_half_width + 180.0 and prop.global_position.y <= enemy_titan.get_ysort_line_y():
				z = behind_z
		if prop.z_index != z:
			prop.z_index = z


func get_tree_claimed_by(tree_index: int) -> int:
	if tree_index < 0 or tree_index >= _trees.size():
		return 0
	return int(_trees[tree_index]["claimed_by"])


func claim_tree(tree_index: int, worker_id: int) -> void:
	if tree_index < 0 or tree_index >= _trees.size():
		return
	if int(_trees[tree_index]["claimed_by"]) == 0:
		_trees[tree_index]["claimed_by"] = worker_id


func release_claim(tree_index: int, worker_id: int) -> void:
	if tree_index < 0 or tree_index >= _trees.size():
		return
	if int(_trees[tree_index]["claimed_by"]) == worker_id:
		_trees[tree_index]["claimed_by"] = 0


func set_tree_chopping(tree_index: int, active: bool) -> void:
	if tree_index < 0 or tree_index >= _trees.size():
		return
	var current: int = int(_trees[tree_index]["choppers"])
	_trees[tree_index]["choppers"] = maxi(0, current + (1 if active else -1))
	var prop: TerrainProp = _tree_prop(tree_index)
	if prop != null and int(_trees[tree_index]["lumber_remaining"]) > 0:
		prop.set_chopping(active)


func harvest_tree(tree_index: int, amount: int) -> int:
	if tree_index < 0 or tree_index >= _trees.size():
		return 0
	var remaining: int = int(_trees[tree_index]["lumber_remaining"])
	if remaining <= 0:
		return 0

	var taken: int = mini(remaining, maxi(0, amount))
	remaining -= taken
	_trees[tree_index]["lumber_remaining"] = remaining
	if remaining <= 0:
		_mark_stump(tree_index)
	return taken


## Instantly fells a tree (Titan leg crush / ram / stomp). Returns the lumber that was still on it.
func fell_tree(tree_index: int) -> int:
	if tree_index < 0 or tree_index >= _trees.size():
		return 0
	var remaining: int = int(_trees[tree_index]["lumber_remaining"])
	if remaining <= 0:
		return 0
	_trees[tree_index]["lumber_remaining"] = 0
	_mark_stump(tree_index)
	return remaining


## Applies physical damage to one tree. Returns lumber dropped when it falls (0 otherwise).
func damage_tree(tree_index: int, dmg: float) -> int:
	if tree_index < 0 or tree_index >= _trees.size():
		return 0
	if int(_trees[tree_index]["lumber_remaining"]) <= 0:
		return 0
	var hp_left: float = float(_trees[tree_index].get("hp", _tree_hp_max)) - dmg
	_trees[tree_index]["hp"] = hp_left
	if hp_left <= 0.0:
		return fell_tree(tree_index)
	var prop: TerrainProp = _tree_prop(tree_index)
	if prop != null:
		prop.flash_hit()
	return 0


func serialize_lumber() -> Array:
	var out: Array = []
	for tree in _trees:
		out.append(int(tree["lumber_remaining"]))
	return out


func restore_lumber(values: Array) -> void:
	for i in range(_trees.size()):
		var max_l: int = int(_trees[i]["max_lumber"])
		var next_l: int = clampi(int(values[i]), 0, max_l) if i < values.size() else max_l
		_trees[i]["lumber_remaining"] = next_l
		_trees[i]["claimed_by"] = 0
		_trees[i]["choppers"] = 0
		_trees[i]["hp"] = _tree_hp_max
		var prop: TerrainProp = _tree_prop(i)
		var oid: int = int(_trees[i].get("obs_id", -1))
		if next_l <= 0:
			if prop != null:
				prop.set_state("stump")
			if oid >= 0:
				TerrainPhysics.set_alive(oid, false)
		else:
			if prop != null:
				prop.set_state("alive")
			if oid >= 0:
				TerrainPhysics.set_alive(oid, true)
