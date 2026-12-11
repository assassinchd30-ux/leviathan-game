class_name SpriteAtlasHelper
extends RefCounted

const SPRITES_DIR: String = "res://assets/sprites/"
static var _cache: Dictionary = {}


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
