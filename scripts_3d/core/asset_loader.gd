extends Node

## ResourceLoader.exists() guard for .glb models, .png sprites, and realistic audio clips.

var _glb_cache: Dictionary = {}
var _tex_cache: Dictionary = {}
var _audio_cache: Dictionary = {}

const AUDIO_ALIASES: Dictionary = {
	"titan_engine_loop": "titan_engine",
	"sawmill_loop": "sawmill_chop",
	"anchor_slam": "anchor_drop",
	"harpoon_launch": "harpoon_fire",
	"ui_click": "ui_click_metal",
	"leg_step": "titan_step_heavy",
}


func load_glb(model_id_or_path: String) -> PackedScene:
	var path: String = _resolve_model_path(model_id_or_path)
	if path.is_empty():
		return null
	if _glb_cache.has(path):
		return _glb_cache[path] as PackedScene
	if ResourceLoader.exists(path):
		var res: Resource = ResourceLoader.load(path)
		if res is PackedScene:
			_glb_cache[path] = res
			return res as PackedScene
	_glb_cache[path] = null
	return null


func has_glb(model_id_or_path: String) -> bool:
	var path: String = _resolve_model_path(model_id_or_path)
	return not path.is_empty() and ResourceLoader.exists(path)


func load_texture(sprite_id_or_path: String) -> Texture2D:
	var path: String = _resolve_sprite_path(sprite_id_or_path)
	if path.is_empty():
		return null
	if _tex_cache.has(path):
		return _tex_cache[path] as Texture2D
	if ResourceLoader.exists(path):
		var res: Resource = ResourceLoader.load(path)
		if res is Texture2D:
			_tex_cache[path] = res
			return res as Texture2D
	_tex_cache[path] = null
	return null


func load_audio(clip_id_or_path: String) -> AudioStream:
	var key: String = clip_id_or_path.strip_edges()
	if key.is_empty():
		return null
	if _audio_cache.has(key):
		return _audio_cache[key] as AudioStream
	var resolved_path: String = _resolve_audio_path(key)
	if not resolved_path.is_empty() and ResourceLoader.exists(resolved_path):
		var res: Resource = ResourceLoader.load(resolved_path)
		if res is AudioStream:
			_audio_cache[key] = res
			return res as AudioStream
	_audio_cache[key] = null
	return null


func clear_caches() -> void:
	_glb_cache.clear()
	_tex_cache.clear()
	_audio_cache.clear()


func _resolve_model_path(id_or_path: String) -> String:
	var s: String = id_or_path.strip_edges()
	if s.is_empty():
		return ""
	if s.begins_with("res://"):
		return s
	var clean: String = s.to_lower()
	if not clean.ends_with(".glb"):
		clean += ".glb"
	return Constants3D.MODELS_DIR + clean


func _resolve_sprite_path(id_or_path: String) -> String:
	var s: String = id_or_path.strip_edges()
	if s.is_empty():
		return ""
	if s.begins_with("res://"):
		return s
	var clean: String = s.to_lower()
	var direct: String = Constants3D.SPRITES_DIR + (clean if clean.ends_with(".png") else clean + ".png")
	if ResourceLoader.exists(direct):
		return direct
	var manifest: Dictionary = DataRegistry.get_json("sprite_manifest")
	var sprites: Variant = manifest.get("sprites", {})
	if sprites is Dictionary and (sprites as Dictionary).has(clean):
		var entry: Variant = (sprites as Dictionary).get(clean, {})
		if entry is Dictionary and (entry as Dictionary).has("file"):
			return Constants3D.SPRITES_DIR + str((entry as Dictionary).get("file", ""))
	return direct


func _resolve_audio_path(id_or_path: String) -> String:
	if id_or_path.begins_with("res://"):
		return id_or_path if ResourceLoader.exists(id_or_path) else ""
	var clean: String = id_or_path.to_lower()
	for ext in [".ogg", ".wav", ".mp3"]:
		var candidate: String = Constants3D.AUDIO_DIR + (clean if clean.ends_with(ext) else clean + ext)
		if ResourceLoader.exists(candidate):
			return candidate
	if AUDIO_ALIASES.has(clean):
		var alias_id: String = str(AUDIO_ALIASES[clean])
		for ext in [".ogg", ".wav", ".mp3"]:
			var alias_path: String = Constants3D.AUDIO_DIR + alias_id + ext
			if ResourceLoader.exists(alias_path):
				return alias_path
	return ""
