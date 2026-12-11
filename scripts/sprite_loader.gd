class_name SpriteAtlasHelper
extends RefCounted

const SPRITES_DIR: String = "res://assets/sprites/"
const MANIFEST_PATH: String = "res://data/sprite_manifest.json"
static var _cache: Dictionary = {}
static var _manifest: Dictionary = {}
static var _manifest_loaded: bool = false


static func get_sprite_texture(sprite_id: String) -> Texture2D:
	if _cache.has(sprite_id):
		var cached: Variant = _cache[sprite_id]
		return cached as Texture2D if cached is Texture2D else null
	var path: String = SPRITES_DIR + sprite_id + ".png"
	if ResourceLoader.exists(path):
		var res: Resource = ResourceLoader.load(path)
		if res is Texture2D:
			_cache[sprite_id] = res
			return res as Texture2D
	_cache[sprite_id] = null
	return null


static func _ensure_manifest() -> void:
	if _manifest_loaded:
		return
	_manifest_loaded = true
	_manifest = {}
	if not FileAccess.file_exists(MANIFEST_PATH):
		return
	var f: FileAccess = FileAccess.open(MANIFEST_PATH, FileAccess.READ)
	if f == null:
		return
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	if parsed is Dictionary:
		var sprites_raw: Variant = (parsed as Dictionary).get("sprites", {})
		if sprites_raw is Dictionary:
			_manifest = sprites_raw as Dictionary


## Returns {size: Vector2, pivot: Vector2, footprint: Vector2, variants: int}; empty when the id is not in the manifest.
static func get_sprite_def(sprite_id: String) -> Dictionary:
	_ensure_manifest()
	var raw: Variant = _manifest.get(sprite_id, null)
	if not (raw is Dictionary):
		return {}
	var d: Dictionary = raw as Dictionary
	var size_arr: Array = d.get("size", [0, 0]) as Array if d.get("size", null) is Array else [0, 0]
	var piv_arr: Array = d.get("pivot", [0, 0]) as Array if d.get("pivot", null) is Array else [0, 0]
	var fp_arr: Array = d.get("footprint", [0, 0]) as Array if d.get("footprint", null) is Array else [0, 0]
	if size_arr.size() < 2 or piv_arr.size() < 2 or fp_arr.size() < 2:
		return {}
	return {
		"size": Vector2(float(size_arr[0]), float(size_arr[1])),
		"pivot": Vector2(float(piv_arr[0]), float(piv_arr[1])),
		"footprint": Vector2(float(fp_arr[0]), float(fp_arr[1])),
		"variants": maxi(1, int(d.get("variants", 1))),
	}


## Picks <id>_<n> for multi-variant sprites when that PNG exists, else the base id.
static func resolve_variant_id(sprite_id: String, variant_seed: int = 0) -> String:
	var def: Dictionary = get_sprite_def(sprite_id)
	var variants: int = int(def.get("variants", 1)) if not def.is_empty() else 1
	if variants > 1:
		var vid: String = "%s_%d" % [sprite_id, (absi(variant_seed) % variants) + 1]
		if get_sprite_texture(vid) != null:
			return vid
	return sprite_id


static func has_sprite(sprite_id: String, variant_seed: int = 0) -> bool:
	return get_sprite_texture(resolve_variant_id(sprite_id, variant_seed)) != null


## Draws a manifest sprite so its pivot lands on `at`. Returns false (nothing drawn) when no PNG exists.
static func draw_sprite(
	canvas: CanvasItem,
	sprite_id: String,
	at: Vector2,
	scale_factor: float = 1.0,
	tint: Color = Color.WHITE,
	variant_seed: int = 0
) -> bool:
	if canvas == null or not is_instance_valid(canvas):
		return false
	var tex: Texture2D = get_sprite_texture(resolve_variant_id(sprite_id, variant_seed))
	if tex == null:
		return false
	var def: Dictionary = get_sprite_def(sprite_id)
	var tex_size: Vector2 = tex.get_size()
	var size: Vector2 = tex_size
	var pivot: Vector2 = Vector2(size.x * 0.5, size.y)
	if not def.is_empty():
		var def_size: Vector2 = def["size"] as Vector2
		if def_size.x > 0.0 and def_size.y > 0.0:
			size = def_size
			pivot = def["pivot"] as Vector2
			if tex_size.x > 0.0 and tex_size.y > 0.0:
				var tex_ar: float = tex_size.x / tex_size.y
				var def_ar: float = size.x / size.y
				if absf(tex_ar - def_ar) > 0.06 * def_ar:
					var piv_ratio := Vector2(pivot.x / size.x, pivot.y / size.y)
					if size.y * tex_ar > size.x * 1.25:
						size = Vector2(size.x, size.x / tex_ar)
					else:
						size = Vector2(size.y * tex_ar, size.y)
					pivot = Vector2(size.x * piv_ratio.x, size.y * piv_ratio.y)
	var s: float = maxf(0.05, scale_factor)
	canvas.draw_texture_rect(tex, Rect2(at - pivot * s, size * s), false, tint)
	return true
