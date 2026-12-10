class_name GuideAdvisor
extends VBoxContainer

signal highlight_toggled(active: bool)
signal open_missions_requested
signal open_core_upgrade_requested
signal expanded_changed(expanded: bool)

var _expanded: bool = true
var _active_tab: String = "guide" # "guide" or "codex"
var _codex_category: String = "resources" # "resources", "buildings", "squad"
var _selected_codex_index: int = 0
var _codex_data: Dictionary = {}
var _highlight_active: bool = false

var _mini_button: Button = null
var _mini_portrait: LyraPortrait = null
var _card_panel: PanelContainer = null
var _header_portrait: LyraPortrait = null
var _step_badge_label: Label = null
var _guide_tab_btn: Button = null
var _codex_tab_btn: Button = null
var _guide_container: VBoxContainer = null
var _codex_container: VBoxContainer = null

var _obj_title_label: Label = null
var _obj_progress_label: Label = null
var _gather_label: Label = null
var _build_label: Label = null
var _reward_label: Label = null
var _highlight_btn: Button = null
var _core_upgrade_btn: Button = null
var _missions_btn: Button = null

var _codex_res_btn: Button = null
var _codex_bldg_btn: Button = null
var _codex_squad_btn: Button = null
var _codex_list_vbox: VBoxContainer = null
var _codex_detail_title: Label = null
var _codex_detail_body: Label = null


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_constant_override("separation", 6)
	_build_ui()
	set_expanded(_expanded, true)


func get_interactive_controls() -> Array[Control]:
	var list: Array[Control] = []
	if _mini_button != null and is_instance_valid(_mini_button):
		list.append(_mini_button)
	if _card_panel != null and is_instance_valid(_card_panel):
		list.append(_card_panel)
	return list


func configure_codex(codex_cfg: Dictionary) -> void:
	_codex_data = codex_cfg.duplicate(true) if codex_cfg != null else {}
	if _codex_list_vbox != null and is_instance_valid(_codex_list_vbox):
		_refresh_codex_list()


func is_expanded() -> bool:
	return _expanded


func set_expanded(expanded: bool, silent: bool = false) -> void:
	_expanded = expanded
	if _mini_button != null and is_instance_valid(_mini_button):
		_mini_button.visible = not _expanded
	if _card_panel != null and is_instance_valid(_card_panel):
		_card_panel.visible = _expanded
	if _expanded and _mini_portrait != null and is_instance_valid(_mini_portrait):
		_mini_portrait.set_badge(false)
	if not silent:
		expanded_changed.emit(_expanded)


func set_highlight_active(active: bool) -> void:
	_highlight_active = active
	if _highlight_btn != null and is_instance_valid(_highlight_btn):
		_highlight_btn.set_pressed_no_signal(_highlight_active)
		_highlight_btn.text = "Highlighting ON" if _highlight_active else "Highlight Target"


func set_new_step_badge(active: bool) -> void:
	if _mini_portrait != null and is_instance_valid(_mini_portrait):
		_mini_portrait.set_badge(active and not _expanded)


func update_guidance(
	mission_code: String,
	mission_title: String,
	step_idx: int,
	total_steps: int,
	obj_label: String,
	progress_text: String,
	gather_text: String,
	build_text: String,
	reward_text: String,
	mood: String = "happy",
	show_core_shortcut: bool = false
) -> void:
	if _header_portrait != null and is_instance_valid(_header_portrait):
		_header_portrait.set_mood(mood)
	if _mini_portrait != null and is_instance_valid(_mini_portrait):
		_mini_portrait.set_mood(mood)
	if _step_badge_label != null and is_instance_valid(_step_badge_label):
		if total_steps > 1:
			_step_badge_label.text = "%s • Step %d/%d — %s" % [mission_code, clampi(step_idx + 1, 1, total_steps), total_steps, mission_title]
		else:
			_step_badge_label.text = "%s — %s" % [mission_code, mission_title]
	if _obj_title_label != null and is_instance_valid(_obj_title_label):
		_obj_title_label.text = obj_label
	if _obj_progress_label != null and is_instance_valid(_obj_progress_label):
		_obj_progress_label.text = progress_text
	if _gather_label != null and is_instance_valid(_gather_label):
		_gather_label.text = "GATHER: %s" % gather_text
	if _build_label != null and is_instance_valid(_build_label):
		_build_label.text = "BUILD / ACT: %s" % build_text
	if _reward_label != null and is_instance_valid(_reward_label):
		_reward_label.text = "UNLOCKS: %s" % reward_text
	if _core_upgrade_btn != null and is_instance_valid(_core_upgrade_btn):
		_core_upgrade_btn.visible = show_core_shortcut


func _build_ui() -> void:
	# 1. Minimized Avatar Button (compact portrait pill)
	_mini_button = Button.new()
	_mini_button.name = "LyraMiniButton"
	_mini_button.custom_minimum_size = Vector2(78, 88)
	_mini_button.size_flags_horizontal = Control.SIZE_SHRINK_END
	_mini_button.focus_mode = Control.FOCUS_NONE
	_style_button(_mini_button, false)
	_mini_button.pressed.connect(func() -> void:
		AudioManager.play_sfx("ui_click")
		set_expanded(true)
	)
	add_child(_mini_button)

	var mini_vbox := VBoxContainer.new()
	mini_vbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mini_vbox.offset_left = 5.0
	mini_vbox.offset_top = 5.0
	mini_vbox.offset_right = -5.0
	mini_vbox.offset_bottom = -4.0
	mini_vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mini_vbox.add_theme_constant_override("separation", 2)
	_mini_button.add_child(mini_vbox)

	_mini_portrait = LyraPortrait.new()
	_mini_portrait.custom_minimum_size = Vector2(64, 62)
	_mini_portrait.size_flags_vertical = Control.SIZE_EXPAND_FILL
	mini_vbox.add_child(_mini_portrait)

	var mini_lbl := Label.new()
	mini_lbl.text = "LYRA"
	mini_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mini_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mini_lbl.add_theme_font_size_override("font_size", 11)
	mini_lbl.add_theme_color_override("font_color", Color("#C88A6B"))
	mini_vbox.add_child(mini_lbl)

	# 2. Expanded Advisor Card
	_card_panel = PanelContainer.new()
	_card_panel.name = "LyraCardPanel"
	_card_panel.custom_minimum_size = Vector2(382, 0)
	_card_panel.size_flags_horizontal = Control.SIZE_SHRINK_END
	_card_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	var card_style := StyleBoxFlat.new()
	card_style.bg_color = Color("#141518", 0.94)
	card_style.border_color = Color("#C88A6B", 0.9)
	card_style.set_border_width_all(2)
	card_style.set_corner_radius_all(8)
	card_style.content_margin_left = 12.0
	card_style.content_margin_right = 12.0
	card_style.content_margin_top = 10.0
	card_style.content_margin_bottom = 10.0
	_card_panel.add_theme_stylebox_override("panel", card_style)
	add_child(_card_panel)

	var root_vbox := VBoxContainer.new()
	root_vbox.add_theme_constant_override("separation", 8)
	_card_panel.add_child(root_vbox)

	# Header Row: Portrait + Name/Mission + Minimize Button
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 10)
	root_vbox.add_child(header)

	_header_portrait = LyraPortrait.new()
	_header_portrait.custom_minimum_size = Vector2(58, 58)
	header.add_child(_header_portrait)

	var head_text := VBoxContainer.new()
	head_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head_text.add_theme_constant_override("separation", 2)
	header.add_child(head_text)

	var name_lbl := Label.new()
	name_lbl.text = "NAVIGATOR LYRA"
	name_lbl.add_theme_font_size_override("font_size", 16)
	name_lbl.add_theme_color_override("font_color", Color("#C88A6B"))
	head_text.add_child(name_lbl)

	_step_badge_label = Label.new()
	_step_badge_label.text = "M1 • Step 1/5 — First Smoke & Timber"
	_step_badge_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_step_badge_label.add_theme_font_size_override("font_size", 12)
	_step_badge_label.add_theme_color_override("font_color", Color("#F4EFE6", 0.88))
	head_text.add_child(_step_badge_label)

	var min_btn := Button.new()
	min_btn.text = "—"
	min_btn.custom_minimum_size = Vector2(36, 36)
	min_btn.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	min_btn.focus_mode = Control.FOCUS_NONE
	_style_button(min_btn, false, 16)
	min_btn.pressed.connect(func() -> void:
		AudioManager.play_sfx("ui_click")
		set_expanded(false)
	)
	header.add_child(min_btn)

	# Tabs Row: Mission Guide vs How to Build & Earn (Codex)
	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 6)
	root_vbox.add_child(tabs)

	_guide_tab_btn = Button.new()
	_guide_tab_btn.text = "Mission Guide"
	_guide_tab_btn.toggle_mode = true
	_guide_tab_btn.custom_minimum_size = Vector2(0, 34)
	_guide_tab_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_guide_tab_btn.focus_mode = Control.FOCUS_NONE
	_style_button(_guide_tab_btn, true, 13)
	_guide_tab_btn.pressed.connect(func() -> void:
		AudioManager.play_sfx("ui_click")
		_set_tab("guide")
	)
	tabs.add_child(_guide_tab_btn)

	_codex_tab_btn = Button.new()
	_codex_tab_btn.text = "How to Build & Earn"
	_codex_tab_btn.toggle_mode = true
	_codex_tab_btn.custom_minimum_size = Vector2(0, 34)
	_codex_tab_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_codex_tab_btn.focus_mode = Control.FOCUS_NONE
	_style_button(_codex_tab_btn, true, 13)
	_codex_tab_btn.pressed.connect(func() -> void:
		AudioManager.play_sfx("ui_click")
		_set_tab("codex")
	)
	tabs.add_child(_codex_tab_btn)

	# TAB 1: Mission Guide Container
	_guide_container = VBoxContainer.new()
	_guide_container.add_theme_constant_override("separation", 6)
	root_vbox.add_child(_guide_container)

	var obj_box := PanelContainer.new()
	var obj_style := StyleBoxFlat.new()
	obj_style.bg_color = Color("#1B1E24", 0.95)
	obj_style.border_color = Color("#C88A6B", 0.5)
	obj_style.set_border_width_all(1)
	obj_style.set_corner_radius_all(6)
	obj_style.content_margin_left = 10.0
	obj_style.content_margin_right = 10.0
	obj_style.content_margin_top = 6.0
	obj_style.content_margin_bottom = 6.0
	obj_box.add_theme_stylebox_override("panel", obj_style)
	_guide_container.add_child(obj_box)

	var obj_row := HBoxContainer.new()
	obj_row.add_theme_constant_override("separation", 8)
	obj_box.add_child(obj_row)

	_obj_title_label = Label.new()
	_obj_title_label.text = "Gather Lumber"
	_obj_title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_obj_title_label.add_theme_font_size_override("font_size", 14)
	_obj_title_label.add_theme_color_override("font_color", Color("#F4EFE6"))
	obj_row.add_child(_obj_title_label)

	_obj_progress_label = Label.new()
	_obj_progress_label.text = "0 / 20"
	_obj_progress_label.add_theme_font_size_override("font_size", 14)
	_obj_progress_label.add_theme_color_override("font_color", Color("#C88A6B"))
	obj_row.add_child(_obj_progress_label)

	_gather_label = _make_guide_line(Color("#F4EFE6", 0.94))
	_build_label = _make_guide_line(Color("#F4EFE6", 0.94))
	_reward_label = _make_guide_line(Color("#C88A6B", 0.98))
	_guide_container.add_child(_gather_label)
	_guide_container.add_child(_build_label)
	_guide_container.add_child(_reward_label)

	var action_row := HBoxContainer.new()
	action_row.add_theme_constant_override("separation", 6)
	_guide_container.add_child(action_row)

	_highlight_btn = Button.new()
	_highlight_btn.text = "Highlight Target"
	_highlight_btn.toggle_mode = true
	_highlight_btn.custom_minimum_size = Vector2(0, 38)
	_highlight_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_highlight_btn.focus_mode = Control.FOCUS_NONE
	_style_button(_highlight_btn, true, 13)
	_highlight_btn.toggled.connect(func(on: bool) -> void:
		AudioManager.play_sfx("ui_click")
		_highlight_active = on
		_highlight_btn.text = "Highlighting ON" if on else "Highlight Target"
		highlight_toggled.emit(on)
	)
	action_row.add_child(_highlight_btn)

	_core_upgrade_btn = Button.new()
	_core_upgrade_btn.text = "Core T3"
	_core_upgrade_btn.visible = false
	_core_upgrade_btn.custom_minimum_size = Vector2(78, 38)
	_core_upgrade_btn.focus_mode = Control.FOCUS_NONE
	_style_button(_core_upgrade_btn, false, 13)
	_core_upgrade_btn.pressed.connect(func() -> void:
		AudioManager.play_sfx("ui_click")
		open_core_upgrade_requested.emit()
	)
	action_row.add_child(_core_upgrade_btn)

	_missions_btn = Button.new()
	_missions_btn.text = "Missions"
	_missions_btn.custom_minimum_size = Vector2(92, 38)
	_missions_btn.focus_mode = Control.FOCUS_NONE
	_style_button(_missions_btn, false, 13)
	_missions_btn.pressed.connect(func() -> void:
		AudioManager.play_sfx("ui_click")
		open_missions_requested.emit()
	)
	action_row.add_child(_missions_btn)

	# TAB 2: "How to Build & Earn" Codex Container
	_codex_container = VBoxContainer.new()
	_codex_container.visible = false
	_codex_container.add_theme_constant_override("separation", 6)
	root_vbox.add_child(_codex_container)

	var cat_row := HBoxContainer.new()
	cat_row.add_theme_constant_override("separation", 5)
	_codex_container.add_child(cat_row)

	_codex_res_btn = _make_cat_button("Resources", "resources")
	_codex_bldg_btn = _make_cat_button("Buildings", "buildings")
	_codex_squad_btn = _make_cat_button("Squad", "squad")
	cat_row.add_child(_codex_res_btn)
	cat_row.add_child(_codex_bldg_btn)
	cat_row.add_child(_codex_squad_btn)

	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(354, 154)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_codex_container.add_child(scroll)

	_codex_list_vbox = VBoxContainer.new()
	_codex_list_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_codex_list_vbox.add_theme_constant_override("separation", 4)
	scroll.add_child(_codex_list_vbox)

	var detail_panel := PanelContainer.new()
	detail_panel.add_theme_stylebox_override("panel", obj_style)
	_codex_container.add_child(detail_panel)

	var detail_vbox := VBoxContainer.new()
	detail_vbox.add_theme_constant_override("separation", 3)
	detail_panel.add_child(detail_vbox)

	_codex_detail_title = Label.new()
	_codex_detail_title.text = "Select an entry above"
	_codex_detail_title.add_theme_font_size_override("font_size", 13)
	_codex_detail_title.add_theme_color_override("font_color", Color("#C88A6B"))
	detail_vbox.add_child(_codex_detail_title)

	_codex_detail_body = Label.new()
	_codex_detail_body.text = "Tap any resource, building, or unit to inspect its recipe, unlock requirement, and tactical role."
	_codex_detail_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_codex_detail_body.add_theme_font_size_override("font_size", 12)
	_codex_detail_body.add_theme_color_override("font_color", Color("#F4EFE6", 0.92))
	detail_vbox.add_child(_codex_detail_body)

	_set_tab("guide")


func _make_guide_line(col: Color) -> Label:
	var lbl := Label.new()
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl.add_theme_font_size_override("font_size", 12)
	lbl.add_theme_color_override("font_color", col)
	return lbl


func _make_cat_button(title: String, cat_key: String) -> Button:
	var btn := Button.new()
	btn.text = title
	btn.toggle_mode = true
	btn.custom_minimum_size = Vector2(0, 30)
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.focus_mode = Control.FOCUS_NONE
	_style_button(btn, true, 12)
	btn.pressed.connect(func() -> void:
		AudioManager.play_sfx("ui_click")
		_codex_category = cat_key
		_selected_codex_index = 0
		_refresh_codex_list()
	)
	return btn


func _set_tab(tab: String) -> void:
	_active_tab = tab
	if _guide_tab_btn != null and is_instance_valid(_guide_tab_btn):
		_guide_tab_btn.set_pressed_no_signal(tab == "guide")
	if _codex_tab_btn != null and is_instance_valid(_codex_tab_btn):
		_codex_tab_btn.set_pressed_no_signal(tab == "codex")
	if _guide_container != null and is_instance_valid(_guide_container):
		_guide_container.visible = (tab == "guide")
	if _codex_container != null and is_instance_valid(_codex_container):
		_codex_container.visible = (tab == "codex")
	if tab == "codex":
		_refresh_codex_list()


func _refresh_codex_list() -> void:
	if _codex_res_btn != null and is_instance_valid(_codex_res_btn):
		_codex_res_btn.set_pressed_no_signal(_codex_category == "resources")
	if _codex_bldg_btn != null and is_instance_valid(_codex_bldg_btn):
		_codex_bldg_btn.set_pressed_no_signal(_codex_category == "buildings")
	if _codex_squad_btn != null and is_instance_valid(_codex_squad_btn):
		_codex_squad_btn.set_pressed_no_signal(_codex_category == "squad")

	if _codex_list_vbox == null or not is_instance_valid(_codex_list_vbox):
		return

	for child in _codex_list_vbox.get_children():
		if is_instance_valid(child):
			child.queue_free()

	var items_raw: Variant = _codex_data.get(_codex_category, [])
	var items: Array = items_raw if items_raw is Array else []
	if items.is_empty():
		if _codex_detail_title != null and is_instance_valid(_codex_detail_title):
			_codex_detail_title.text = "No Codex Entries"
		if _codex_detail_body != null and is_instance_valid(_codex_detail_body):
			_codex_detail_body.text = ""
		return

	_selected_codex_index = clampi(_selected_codex_index, 0, items.size() - 1)
	for i in range(items.size()):
		var entry_raw: Variant = items[i]
		var entry: Dictionary = entry_raw if entry_raw is Dictionary else {}
		var btn := Button.new()
		btn.text = str(entry.get("name", "Entry"))
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.toggle_mode = true
		btn.custom_minimum_size = Vector2(0, 30)
		btn.focus_mode = Control.FOCUS_NONE
		_style_button(btn, true, 12)
		btn.set_pressed_no_signal(i == _selected_codex_index)
		var captured_idx: int = i
		btn.pressed.connect(func() -> void:
			AudioManager.play_sfx("ui_click")
			_selected_codex_index = captured_idx
			_refresh_codex_list()
		)
		_codex_list_vbox.add_child(btn)

	var sel_raw: Variant = items[_selected_codex_index]
	var sel: Dictionary = sel_raw if sel_raw is Dictionary else {}
	if _codex_detail_title != null and is_instance_valid(_codex_detail_title):
		_codex_detail_title.text = str(sel.get("name", ""))
	if _codex_detail_body != null and is_instance_valid(_codex_detail_body):
		_codex_detail_body.text = "RECIPE: %s\nUNLOCK: %s\nROLE: %s" % [
			str(sel.get("recipe", "-")),
			str(sel.get("unlock", "-")),
			str(sel.get("role", "-")),
		]


func _style_button(btn: Button, is_toggle: bool, font_size: int = 14) -> void:
	btn.add_theme_font_size_override("font_size", font_size)
	btn.add_theme_color_override("font_color", Color("#F4EFE6"))
	btn.add_theme_color_override("font_hover_color", Color("#F4EFE6"))
	btn.add_theme_color_override("font_pressed_color", Color("#141518"))
	btn.add_theme_color_override("font_hover_pressed_color", Color("#141518"))

	var norm := StyleBoxFlat.new()
	norm.bg_color = Color("#181B20", 0.95)
	norm.border_color = Color("#C88A6B", 0.72)
	norm.set_border_width_all(1)
	norm.set_corner_radius_all(6)
	norm.content_margin_left = 8.0
	norm.content_margin_right = 8.0
	norm.content_margin_top = 4.0
	norm.content_margin_bottom = 4.0
	btn.add_theme_stylebox_override("normal", norm)

	var hov := norm.duplicate() as StyleBoxFlat
	hov.bg_color = Color("#262220", 0.98)
	hov.border_color = Color("#F4EFE6", 0.85)
	btn.add_theme_stylebox_override("hover", hov)

	var prs := norm.duplicate() as StyleBoxFlat
	prs.bg_color = Color("#C88A6B", 1.0)
	prs.border_color = Color("#F4EFE6", 1.0)
	btn.add_theme_stylebox_override("pressed", prs)
	if is_toggle:
		btn.add_theme_stylebox_override("hover_pressed", prs)
