class_name MainMenuOverlay
extends ColorRect

signal campaign_continue_requested
signal campaign_new_requested
signal campaign_missions_requested
signal normal_start_requested(biome_id: String)
signal survival_start_requested(biome_id: String)
signal open_settings_requested

const BIOME_IDS: Array[String] = [
	"timber_forest",
	"cinder_ridge",
	"iron_wastes",
	"silver_peaks",
	"ash_desert",
	"glacial_ridge",
]

const BIOME_NAMES: Dictionary = {
	"timber_forest": "Timber Forest",
	"cinder_ridge": "Cinder Ridge",
	"iron_wastes": "Iron Wastes",
	"silver_peaks": "Silver Peaks",
	"ash_desert": "Ash Desert",
	"glacial_ridge": "Glacial Ridge",
}

var _normal_biome_idx: int = 0
var _survival_biome_idx: int = 0

var _campaign_status_label: Label = null
var _continue_btn: Button = null
var _missions_btn: Button = null
var _new_campaign_btn: Button = null

var _normal_biome_btn: Button = null
var _normal_stats_label: Label = null
var _normal_start_btn: Button = null

var _survival_biome_btn: Button = null
var _survival_stats_label: Label = null
var _survival_start_btn: Button = null

var _settings_btn: Button = null
var _portrait_lyra_rect: TextureRect = null
var _portrait_vane_rect: TextureRect = null
var _portrait_enemy_rect: TextureRect = null


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_STOP
	color = Color("#0D0E12", 0.95)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_ui()


func _build_ui() -> void:
	var scroll := ScrollContainer.new()
	scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)

	var margin := MarginContainer.new()
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margin.size_flags_vertical = Control.SIZE_EXPAND_FILL
	margin.add_theme_constant_override("margin_left", 36)
	margin.add_theme_constant_override("margin_right", 36)
	margin.add_theme_constant_override("margin_top", 24)
	margin.add_theme_constant_override("margin_bottom", 24)
	scroll.add_child(margin)

	var root_vbox := VBoxContainer.new()
	root_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_vbox.add_theme_constant_override("separation", 20)
	margin.add_child(root_vbox)

	# Header bar
	var hdr := HBoxContainer.new()
	hdr.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr.add_theme_constant_override("separation", 16)
	root_vbox.add_child(hdr)

	var title_box := VBoxContainer.new()
	title_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr.add_child(title_box)

	var title_lbl := Label.new()
	title_lbl.text = "LEVIATHAN"
	title_lbl.add_theme_font_size_override("font_size", 42)
	title_lbl.add_theme_color_override("font_color", Color("#F4EFE6"))
	title_box.add_child(title_lbl)

	var sub_lbl := Label.new()
	sub_lbl.text = "IRON CRUSADE • MOBILE FORTRESS COMMAND"
	sub_lbl.add_theme_font_size_override("font_size", 14)
	sub_lbl.add_theme_color_override("font_color", Color("#C88A6B"))
	title_box.add_child(sub_lbl)

	_settings_btn = _make_button("AUDIO & SETTINGS", Color("#252932"), Color("#F4EFE6"), Color("#C88A6B"))
	_settings_btn.custom_minimum_size = Vector2(210.0, 50.0)
	_settings_btn.pressed.connect(func() -> void:
		AudioManager.play_sfx("ui_click")
		open_settings_requested.emit()
	)
	hdr.add_child(_settings_btn)

	# Mode cards row
	var cards_row := HBoxContainer.new()
	cards_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cards_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cards_row.add_theme_constant_override("separation", 18)
	root_vbox.add_child(cards_row)

	# --- Card 1: Campaign Mode ---
	var camp_card := _make_mode_card(cards_row, "CAMPAIGN MODE", "Story Missions • Carry-Over Walker", Color("#C88A6B"))
	var portraits_row := HBoxContainer.new()
	portraits_row.add_theme_constant_override("separation", 10)
	camp_card.add_child(portraits_row)

	_portrait_lyra_rect = _add_portrait_slot(portraits_row, "portrait_lyra", "LYRA", Color("#C88A6B"))
	_portrait_vane_rect = _add_portrait_slot(portraits_row, "portrait_lord_vane", "VANE", Color("#E86A2C"))
	_portrait_enemy_rect = _add_portrait_slot(portraits_row, "enemy_commander_portrait_alt", "WARDEN", Color("#C95A5A"))

	var camp_desc := Label.new()
	camp_desc.text = "Command the walking fortress across 6 biomes. Soldiers, heroes, buildings, weapons & Titan tier carry over."
	camp_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	camp_desc.add_theme_font_size_override("font_size", 13)
	camp_desc.add_theme_color_override("font_color", Color("#D8D0C4"))
	camp_card.add_child(camp_desc)

	_campaign_status_label = Label.new()
	_campaign_status_label.text = "Chapter Progress: Mission 1 • 0/5 Stars"
	_campaign_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_campaign_status_label.add_theme_font_size_override("font_size", 13)
	_campaign_status_label.add_theme_color_override("font_color", Color("#5BC8D6"))
	camp_card.add_child(_campaign_status_label)

	var camp_spacer := Control.new()
	camp_spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	camp_card.add_child(camp_spacer)

	_continue_btn = _make_button("CONTINUE CAMPAIGN", Color("#C88A6B"), Color("#141518"), Color("#F4EFE6"))
	_continue_btn.custom_minimum_size = Vector2(0.0, 46.0)
	_continue_btn.pressed.connect(func() -> void:
		AudioManager.play_sfx("ui_click")
		campaign_continue_requested.emit()
	)
	camp_card.add_child(_continue_btn)

	var camp_sub_row := HBoxContainer.new()
	camp_sub_row.add_theme_constant_override("separation", 10)
	camp_card.add_child(camp_sub_row)

	_missions_btn = _make_button("MISSIONS", Color("#22262E"), Color("#F4EFE6"), Color("#C88A6B"))
	_missions_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_missions_btn.custom_minimum_size = Vector2(0.0, 42.0)
	_missions_btn.pressed.connect(func() -> void:
		AudioManager.play_sfx("ui_click")
		campaign_missions_requested.emit()
	)
	camp_sub_row.add_child(_missions_btn)

	_new_campaign_btn = _make_button("NEW CAMPAIGN", Color("#22262E"), Color("#F4EFE6"), Color("#C88A6B"))
	_new_campaign_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_new_campaign_btn.custom_minimum_size = Vector2(0.0, 42.0)
	_new_campaign_btn.pressed.connect(func() -> void:
		AudioManager.play_sfx("ui_click")
		campaign_new_requested.emit()
	)
	camp_sub_row.add_child(_new_campaign_btn)

	# --- Card 2: Normal Skirmish ---
	var norm_card := _make_mode_card(cards_row, "NORMAL MODE", "Balanced Fortress & Titan Skirmish", Color("#5BC8D6"))
	var norm_desc := Label.new()
	norm_desc.text = "Standard balanced economy and AI pacing. Breach the enemy fortress and destroy the Rival War Titan to claim victory."
	norm_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	norm_desc.add_theme_font_size_override("font_size", 13)
	norm_desc.add_theme_color_override("font_color", Color("#D8D0C4"))
	norm_card.add_child(norm_desc)

	_normal_biome_btn = _make_button("BIOME: Timber Forest", Color("#22262E"), Color("#F4EFE6"), Color("#5BC8D6"))
	_normal_biome_btn.custom_minimum_size = Vector2(0.0, 42.0)
	_normal_biome_btn.pressed.connect(func() -> void:
		AudioManager.play_sfx("ui_click")
		_normal_biome_idx = (_normal_biome_idx + 1) % BIOME_IDS.size()
		_update_biome_labels()
	)
	norm_card.add_child(_normal_biome_btn)

	_normal_stats_label = Label.new()
	_normal_stats_label.text = "Skirmish Wins: 0 / 0"
	_normal_stats_label.add_theme_font_size_override("font_size", 13)
	_normal_stats_label.add_theme_color_override("font_color", Color("#5BC8D6"))
	norm_card.add_child(_normal_stats_label)

	var norm_spacer := Control.new()
	norm_spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	norm_card.add_child(norm_spacer)

	_normal_start_btn = _make_button("LAUNCH SKIRMISH", Color("#5BC8D6"), Color("#141518"), Color("#F4EFE6"))
	_normal_start_btn.custom_minimum_size = Vector2(0.0, 48.0)
	_normal_start_btn.pressed.connect(func() -> void:
		AudioManager.play_sfx("wave_horn", 0.85)
		normal_start_requested.emit(BIOME_IDS[_normal_biome_idx])
	)
	norm_card.add_child(_normal_start_btn)

	# --- Card 3: Survival Mode ---
	var surv_card := _make_mode_card(cards_row, "SURVIVAL MODE", "Endless Escalating Siege Waves", Color("#E86A2C"))
	var surv_desc := Label.new()
	surv_desc.text = "Stand your ground against endless escalating waves, siege engines, supply drops, and Boss Warlords every 3 waves."
	surv_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	surv_desc.add_theme_font_size_override("font_size", 13)
	surv_desc.add_theme_color_override("font_color", Color("#D8D0C4"))
	surv_card.add_child(surv_desc)

	_survival_biome_btn = _make_button("BIOME: Timber Forest", Color("#22262E"), Color("#F4EFE6"), Color("#E86A2C"))
	_survival_biome_btn.custom_minimum_size = Vector2(0.0, 42.0)
	_survival_biome_btn.pressed.connect(func() -> void:
		AudioManager.play_sfx("ui_click")
		_survival_biome_idx = (_survival_biome_idx + 1) % BIOME_IDS.size()
		_update_biome_labels()
	)
	surv_card.add_child(_survival_biome_btn)

	_survival_stats_label = Label.new()
	_survival_stats_label.text = "Best Wave: 0  •  High Score: 0"
	_survival_stats_label.add_theme_font_size_override("font_size", 13)
	_survival_stats_label.add_theme_color_override("font_color", Color("#E86A2C"))
	surv_card.add_child(_survival_stats_label)

	var surv_spacer := Control.new()
	surv_spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	surv_card.add_child(surv_spacer)

	_survival_start_btn = _make_button("START SURVIVAL", Color("#E86A2C"), Color("#141518"), Color("#F4EFE6"))
	_survival_start_btn.custom_minimum_size = Vector2(0.0, 48.0)
	_survival_start_btn.pressed.connect(func() -> void:
		AudioManager.play_sfx("wave_horn", 1.0)
		survival_start_requested.emit(BIOME_IDS[_survival_biome_idx])
	)
	surv_card.add_child(_survival_start_btn)

	_update_biome_labels()


func refresh_state(summary: Dictionary) -> void:
	var has_save: bool = bool(summary.get("has_campaign_save", false))
	var completed: int = int(summary.get("completed_missions", 0))
	var active_mission: String = str(summary.get("active_mission_name", "First Smoke & Timber"))
	if _continue_btn != null:
		_continue_btn.disabled = not has_save
		_continue_btn.text = ("CONTINUE: %s" % active_mission) if has_save else "NO AUTOSAVE FOUND"
	if _campaign_status_label != null:
		_campaign_status_label.text = "Completed Missions: %d/5  •  Active: %s" % [completed, active_mission]

	var rec_raw: Variant = summary.get("mode_records", {})
	var rec: Dictionary = rec_raw if rec_raw is Dictionary else SaveManager.get_mode_records()
	if _normal_stats_label != null:
		_normal_stats_label.text = "Skirmish Wins: %d / %d" % [int(rec.get("normal_wins", 0)), int(rec.get("normal_games", 0))]
	if _survival_stats_label != null:
		_survival_stats_label.text = "Best Wave: %d  •  High Score: %d" % [int(rec.get("survival_best_wave", 0)), int(rec.get("survival_high_score", 0))]

	_refresh_portraits()
	_update_biome_labels()


func _refresh_portraits() -> void:
	for pair in [
		[_portrait_lyra_rect, "portrait_lyra"],
		[_portrait_vane_rect, "portrait_lord_vane"],
		[_portrait_enemy_rect, "enemy_commander_portrait_alt"],
	]:
		var rect: TextureRect = pair[0] as TextureRect
		var sid: String = str(pair[1])
		if rect != null and is_instance_valid(rect):
			rect.texture = SpriteAtlasHelper.get_sprite_texture(sid)


func _update_biome_labels() -> void:
	if _normal_biome_btn != null:
		var nb_id: String = BIOME_IDS[_normal_biome_idx]
		_normal_biome_btn.text = "BIOME: %s  ▸" % str(BIOME_NAMES.get(nb_id, nb_id))
	if _survival_biome_btn != null:
		var sb_id: String = BIOME_IDS[_survival_biome_idx]
		_survival_biome_btn.text = "BIOME: %s  ▸" % str(BIOME_NAMES.get(sb_id, sb_id))


func _make_mode_card(parent: Node, title_text: String, sub_text: String, accent: Color) -> VBoxContainer:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	panel.custom_minimum_size = Vector2(280.0, 380.0)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("#181A20", 0.96)
	sb.border_color = accent
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(8)
	sb.content_margin_left = 18
	sb.content_margin_right = 18
	sb.content_margin_top = 16
	sb.content_margin_bottom = 16
	panel.add_theme_stylebox_override("panel", sb)
	parent.add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_theme_constant_override("separation", 12)
	panel.add_child(vbox)

	var t_lbl := Label.new()
	t_lbl.text = title_text
	t_lbl.add_theme_font_size_override("font_size", 22)
	t_lbl.add_theme_color_override("font_color", Color("#F4EFE6"))
	vbox.add_child(t_lbl)

	var s_lbl := Label.new()
	s_lbl.text = sub_text
	s_lbl.add_theme_font_size_override("font_size", 12)
	s_lbl.add_theme_color_override("font_color", accent)
	vbox.add_child(s_lbl)

	var div := ColorRect.new()
	div.color = Color(accent, 0.35)
	div.custom_minimum_size = Vector2(0.0, 2.0)
	vbox.add_child(div)
	return vbox


func _add_portrait_slot(parent: Node, sprite_id: String, caption: String, border_col: Color) -> TextureRect:
	var box := VBoxContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_theme_constant_override("separation", 3)
	parent.add_child(box)

	var frame := PanelContainer.new()
	frame.custom_minimum_size = Vector2(68.0, 68.0)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("#111318")
	sb.border_color = border_col
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(6)
	frame.add_theme_stylebox_override("panel", sb)
	box.add_child(frame)

	var tex_rect := TextureRect.new()
	tex_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tex_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tex_rect.texture = SpriteAtlasHelper.get_sprite_texture(sprite_id)
	frame.add_child(tex_rect)

	var lbl := Label.new()
	lbl.text = caption
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.add_theme_font_size_override("font_size", 10)
	lbl.add_theme_color_override("font_color", Color("#D8D0C4"))
	box.add_child(lbl)
	return tex_rect


func _make_button(label_text: String, bg: Color, fg: Color, border: Color) -> Button:
	var btn := Button.new()
	btn.text = label_text
	btn.add_theme_font_size_override("font_size", 14)
	btn.add_theme_color_override("font_color", fg)
	btn.add_theme_color_override("font_hover_color", fg)
	btn.add_theme_color_override("font_pressed_color", fg)
	btn.add_theme_color_override("font_disabled_color", Color("#6A6D75"))

	var n_sb := StyleBoxFlat.new()
	n_sb.bg_color = bg
	n_sb.border_color = border
	n_sb.set_border_width_all(2)
	n_sb.set_corner_radius_all(6)
	btn.add_theme_stylebox_override("normal", n_sb)

	var h_sb := n_sb.duplicate() as StyleBoxFlat
	h_sb.bg_color = bg.lightened(0.12)
	btn.add_theme_stylebox_override("hover", h_sb)

	var d_sb := n_sb.duplicate() as StyleBoxFlat
	d_sb.bg_color = Color("#1C1E24")
	d_sb.border_color = Color("#454852")
	btn.add_theme_stylebox_override("disabled", d_sb)
	return btn
