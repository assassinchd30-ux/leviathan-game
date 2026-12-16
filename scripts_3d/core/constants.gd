class_name Constants3D
extends RefCounted

## Global 2D-to-3D scale conversion: 40 px = 1.0 meter.
const PX_TO_METERS: float = 0.025

## Offline game mode identifiers.
const MODE_CAMPAIGN: String = "campaign"
const MODE_NORMAL: String = "normal"
const MODE_SURVIVAL: String = "survival"
const MODE_RIVAL_DUEL: String = "rival_duel"

const ALL_OFFLINE_MODES: Array[String] = [
	MODE_CAMPAIGN,
	MODE_NORMAL,
	MODE_SURVIVAL,
	MODE_RIVAL_DUEL,
]

const BIOMES: Array[String] = [
	"timber_forest",
	"cinder_ridge",
	"iron_wastes",
	"silver_peaks",
	"ash_desert",
	"glacial_ridge",
]

## Core 3D scene paths.
const APP_ROOT_SCENE: String = "res://scenes_3d/AppRoot.tscn"
const MAIN_MENU_SCENE: String = "res://scenes_3d/MainMenu3D.tscn"
const BATTLE_SESSION_SCENE: String = "res://scenes_3d/BattleSession3D.tscn"

## Asset directories.
const MODELS_DIR: String = "res://assets/models/"
const SPRITES_DIR: String = "res://assets/sprites/"
const AUDIO_DIR: String = "res://assets/audio/"
const DATA_DIR: String = "res://data/"


static func px_to_meters(px: float) -> float:
	return px * PX_TO_METERS


static func vec2_px_to_vec3(pos_px: Vector2, y_meters: float = 0.0) -> Vector3:
	return Vector3(pos_px.x * PX_TO_METERS, y_meters, pos_px.y * PX_TO_METERS)
