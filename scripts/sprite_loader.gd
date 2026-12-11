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
			var processed: Texture2D = _sanitize_and_trim_texture(res as Texture2D)
			_cache[sprite_id] = processed
			return processed
	_cache[sprite_id] = null
	return null


static func _is_near_white_bg(c: Color) -> bool:
	return c.a > 0.90 and c.r >= 0.90 and c.g >= 0.90 and c.b >= 0.90 and (maxf(c.r, maxf(c.g, c.b)) - minf(c.r, minf(c.g, c.b))) <= 0.08


static func _is_near_white_bytes(r: int, g: int, b: int, a: int) -> bool:
	return a > 230 and r >= 230 and g >= 230 and b >= 230 and (maxi(r, maxi(g, b)) - mini(r, mini(g, b))) <= 20


static func _sanitize_and_trim_texture(tex: Texture2D) -> Texture2D:
	var img: Image = tex.get_image()
	if img == null or img.is_empty():
		return tex
	if img.is_compressed():
		if img.decompress() != OK:
			return tex
	if img.get_format() != Image.FORMAT_RGBA8:
		img.convert(Image.FORMAT_RGBA8)
	var w: int = img.get_width()
	var h: int = img.get_height()
	if w <= 2 or h <= 2:
		return tex

	var modified: bool = false
	var corner_pts: Array[Vector2i] = [
		Vector2i(0, 0),
		Vector2i(w - 1, 0),
		Vector2i(0, h - 1),
		Vector2i(w - 1, h - 1),
	]

	var white_corners: int = 0
	for cp in corner_pts:
		if _is_near_white_bg(img.get_pixel(cp.x, cp.y)):
			white_corners += 1

	# Strip border-connected near-white background only when >= 3 corners look like an unkeyed white sheet
	if white_corners >= 3:
		var raw: PackedByteArray = img.get_data()
		var visited := PackedByteArray()
		visited.resize(w * h)
		var qx: Array[int] = []
		var qy: Array[int] = []

		for x in range(w):
			var top_idx: int = x
			var ti4: int = top_idx * 4
			if visited[top_idx] == 0 and _is_near_white_bytes(raw[ti4], raw[ti4 + 1], raw[ti4 + 2], raw[ti4 + 3]):
				visited[top_idx] = 1
				qx.append(x)
				qy.append(0)
			var bot_idx: int = (h - 1) * w + x
			var bi4: int = bot_idx * 4
			if visited[bot_idx] == 0 and _is_near_white_bytes(raw[bi4], raw[bi4 + 1], raw[bi4 + 2], raw[bi4 + 3]):
				visited[bot_idx] = 1
				qx.append(x)
				qy.append(h - 1)
		for y in range(1, h - 1):
			var l_idx: int = y * w
			var li4: int = l_idx * 4
			if visited[l_idx] == 0 and _is_near_white_bytes(raw[li4], raw[li4 + 1], raw[li4 + 2], raw[li4 + 3]):
				visited[l_idx] = 1
				qx.append(0)
				qy.append(y)
			var r_idx: int = y * w + (w - 1)
			var ri4: int = r_idx * 4
			if visited[r_idx] == 0 and _is_near_white_bytes(raw[ri4], raw[ri4 + 1], raw[ri4 + 2], raw[ri4 + 3]):
				visited[r_idx] = 1
				qx.append(w - 1)
				qy.append(y)

		while not qx.is_empty():
			var cx: int = int(qx.pop_back())
			var cy: int = int(qy.pop_back())
			var c4: int = (cy * w + cx) * 4
			raw[c4 + 3] = 0
			for d in range(4):
				var nx: int = cx + (1 if d == 0 else (-1 if d == 1 else 0))
				var ny: int = cy + (1 if d == 2 else (-1 if d == 3 else 0))
				if nx < 0 or nx >= w or ny < 0 or ny >= h:
					continue
				var nidx: int = ny * w + nx
				if visited[nidx] != 0:
					continue
				visited[nidx] = 1
				var n4: int = nidx * 4
				var nr: int = raw[n4]
				var ng: int = raw[n4 + 1]
				var nb: int = raw[n4 + 2]
				var na: int = raw[n4 + 3]
				if _is_near_white_bytes(nr, ng, nb, na):
					qx.append(nx)
					qy.append(ny)
				elif na > 51 and mini(nr, mini(ng, nb)) >= 209 and (maxi(nr, maxi(ng, nb)) - mini(nr, mini(ng, nb))) <= 31:
					raw[n4 + 3] = int(na >> 2)

		img = Image.create_from_data(w, h, false, Image.FORMAT_RGBA8, raw)
		modified = true

	var used: Rect2i = img.get_used_rect()
	if used.size.x == w and used.size.y == h:
		var has_corner_dust: bool = false
		for cp in corner_pts:
			var ca: float = img.get_pixel(cp.x, cp.y).a
			if ca > 0.0 and ca <= 0.07:
				has_corner_dust = true
				break
		if has_corner_dust:
			var raw_clean: PackedByteArray = img.get_data()
			var idx_a: int = 3
			var raw_len: int = raw_clean.size()
			while idx_a < raw_len:
				if raw_clean[idx_a] <= 16:
					raw_clean[idx_a] = 0
				idx_a += 4
			img = Image.create_from_data(w, h, false, Image.FORMAT_RGBA8, raw_clean)
			modified = true
			used = img.get_used_rect()

	if used.has_area():
		var x0: int = maxi(0, used.position.x - 2)
		var y0: int = maxi(0, used.position.y - 2)
		var x1: int = mini(w, used.end.x + 2)
		var y1: int = mini(h, used.end.y + 2)
		var padded := Rect2i(x0, y0, x1 - x0, y1 - y0)
		if padded.size.x < w or padded.size.y < h:
			img = img.get_region(padded)
			modified = true

	if modified:
		return ImageTexture.create_from_image(img)
	return tex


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
