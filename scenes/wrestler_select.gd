extends Control

var _wrestlers: Array[WrestlerData] = []
var _selected_index: int = 0
var _detail_name: Label
var _detail_tagline: Label
var _detail_desc: Label
var _detail_stats: RichTextLabel
var _detail_moves: RichTextLabel
var _portrait_panel: PanelContainer
var _portrait_letter: Label
var _start_btn: Button
var _card_buttons: Array[Button] = []


func _ready() -> void:
	_wrestlers = WrestlerData.get_playable_wrestlers()
	_build_ui()
	_select_wrestler(0)


func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.color = Color("#141218")
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	# subtle top stripe
	var stripe := ColorRect.new()
	stripe.color = Color("#f2c94c")
	stripe.anchor_right = 1.0
	stripe.offset_bottom = 4
	add_child(stripe)

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 50)
	margin.add_theme_constant_override("margin_right", 50)
	margin.add_theme_constant_override("margin_top", 30)
	margin.add_theme_constant_override("margin_bottom", 30)
	add_child(margin)

	var root_v := VBoxContainer.new()
	root_v.add_theme_constant_override("separation", 18)
	margin.add_child(root_v)

	# Header
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 20)
	root_v.add_child(header)

	var back_btn := Button.new()
	back_btn.text = "< BACK"
	back_btn.custom_minimum_size = Vector2(100, 40)
	_style_secondary_button(back_btn)
	back_btn.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/main_menu.tscn"))
	header.add_child(back_btn)

	var title_box := VBoxContainer.new()
	title_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title_box)

	var eyebrow := Label.new()
	eyebrow.text = "CHOOSE YOUR FIGHTER"
	eyebrow.add_theme_font_size_override("font_size", 14)
	eyebrow.add_theme_color_override("font_color", Color("#f2c94c"))
	vbox_add(title_box, eyebrow)

	var title := Label.new()
	title.text = "WRESTLER SELECT"
	title.add_theme_font_size_override("font_size", 42)
	title.add_theme_color_override("font_color", Color("#f5f0e8"))
	vbox_add(title_box, title)

	# Main content
	var content := HBoxContainer.new()
	content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 30)
	root_v.add_child(content)

	# Left: wrestler list
	var left := VBoxContainer.new()
	left.custom_minimum_size = Vector2(420, 0)
	left.add_theme_constant_override("separation", 12)
	content.add_child(left)

	for i in range(_wrestlers.size()):
		var w := _wrestlers[i]
		var btn := _make_wrestler_button(w, i)
		left.add_child(btn)
		_card_buttons.append(btn)

	# Right: detail panel
	var right_panel := PanelContainer.new()
	right_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color("#1b1822")
	panel_style.border_color = Color("#3a3444")
	panel_style.border_width_left = 2
	panel_style.border_width_top = 2
	panel_style.border_width_right = 2
	panel_style.border_width_bottom = 2
	panel_style.corner_radius_top_left = 8
	panel_style.corner_radius_top_right = 8
	panel_style.corner_radius_bottom_left = 8
	panel_style.corner_radius_bottom_right = 8
	panel_style.content_margin_left = 28
	panel_style.content_margin_right = 28
	panel_style.content_margin_top = 24
	panel_style.content_margin_bottom = 24
	right_panel.add_theme_stylebox_override("panel", panel_style)
	content.add_child(right_panel)

	var right_v := VBoxContainer.new()
	right_v.add_theme_constant_override("separation", 12)
	right_panel.add_child(right_v)

	# Portrait + name row
	var name_row := HBoxContainer.new()
	name_row.add_theme_constant_override("separation", 18)
	right_v.add_child(name_row)

	_portrait_panel = PanelContainer.new()
	_portrait_panel.custom_minimum_size = Vector2(110, 110)
	var portrait_style := StyleBoxFlat.new()
	portrait_style.bg_color = Color("#5a2a2a")
	portrait_style.corner_radius_top_left = 8
	portrait_style.corner_radius_top_right = 8
	portrait_style.corner_radius_bottom_left = 8
	portrait_style.corner_radius_bottom_right = 8
	_portrait_panel.add_theme_stylebox_override("panel", portrait_style)
	name_row.add_child(_portrait_panel)

	var portrait_center := CenterContainer.new()
	portrait_center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_portrait_panel.add_child(portrait_center)

	_portrait_letter = Label.new()
	_portrait_letter.text = "B"
	_portrait_letter.add_theme_font_size_override("font_size", 52)
	_portrait_letter.add_theme_color_override("font_color", Color("#f5f0e8"))
	portrait_center.add_child(_portrait_letter)

	var name_box := VBoxContainer.new()
	name_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_box.alignment = BoxContainer.ALIGNMENT_CENTER
	name_row.add_child(name_box)

	_detail_name = Label.new()
	_detail_name.text = "NAME"
	_detail_name.add_theme_font_size_override("font_size", 36)
	_detail_name.add_theme_color_override("font_color", Color("#f5f0e8"))
	_detail_name.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	name_box.add_child(_detail_name)

	_detail_tagline = Label.new()
	_detail_tagline.text = "Tagline"
	_detail_tagline.add_theme_font_size_override("font_size", 18)
	_detail_tagline.add_theme_color_override("font_color", Color("#f2c94c"))
	_detail_tagline.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	name_box.add_child(_detail_tagline)

	_detail_desc = Label.new()
	_detail_desc.text = "Description"
	_detail_desc.add_theme_font_size_override("font_size", 16)
	_detail_desc.add_theme_color_override("font_color", Color("#d8d0c4"))
	_detail_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	right_v.add_child(_detail_desc)

	var divider := HSeparator.new()
	right_v.add_child(divider)

	_detail_stats = RichTextLabel.new()
	_detail_stats.bbcode_enabled = true
	_detail_stats.fit_content = true
	_detail_stats.scroll_active = false
	_detail_stats.add_theme_font_size_override("normal_font_size", 16)
	_detail_stats.add_theme_color_override("default_color", Color("#e6ddd0"))
	right_v.add_child(_detail_stats)

	_detail_moves = RichTextLabel.new()
	_detail_moves.bbcode_enabled = true
	_detail_moves.fit_content = true
	_detail_moves.scroll_active = false
	_detail_moves.add_theme_font_size_override("normal_font_size", 16)
	_detail_moves.add_theme_color_override("default_color", Color("#e6ddd0"))
	right_v.add_child(_detail_moves)

	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_v.add_child(spacer)

	_start_btn = Button.new()
	_start_btn.text = "START CAREER"
	_start_btn.custom_minimum_size = Vector2(260, 52)
	_start_btn.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_style_primary_button(_start_btn)
	_start_btn.pressed.connect(_on_start_career)
	right_v.add_child(_start_btn)


func _make_wrestler_button(w: WrestlerData, index: int) -> Button:
	var btn := Button.new()
	btn.text = "  %s\n  [ %s ]" % [w.display_name, w.archetype.replace("_", " ").to_upper()]
	btn.custom_minimum_size = Vector2(400, 74)
	btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
	btn.add_theme_font_size_override("font_size", 18)
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.pressed.connect(func(): _select_wrestler(index))
	return btn


func _select_wrestler(index: int) -> void:
	_selected_index = clampi(index, 0, _wrestlers.size() - 1)
	var w := _wrestlers[_selected_index]

	_detail_name.text = w.display_name
	_detail_tagline.text = '"%s"' % w.tagline
	_detail_desc.text = w.description
	_portrait_letter.text = w.display_name.trim_prefix('"').left(1)

	var portrait_style := StyleBoxFlat.new()
	portrait_style.bg_color = w.portrait_color
	portrait_style.corner_radius_top_left = 8
	portrait_style.corner_radius_top_right = 8
	portrait_style.corner_radius_bottom_left = 8
	portrait_style.corner_radius_bottom_right = 8
	portrait_style.border_color = w.color
	portrait_style.border_width_left = 2
	portrait_style.border_width_top = 2
	portrait_style.border_width_right = 2
	portrait_style.border_width_bottom = 2
	_portrait_panel.add_theme_stylebox_override("panel", portrait_style)
	_portrait_letter.add_theme_color_override("font_color", w.color.lightened(0.4))

	# Stats
	var stats_text := "[b]STATS[/b]\n"
	stats_text += "Condition: [color=#f2a6a6]%d[/color]    Stamina: [color=#7fd4ff]%d[/color]    Starting Momentum: [color=#f2c94c]%d[/color]    Starting Heat: [color=#ffd36a]%d[/color]\n\n" % [w.max_condition, w.max_stamina, w.starting_momentum, w.starting_heat]
	stats_text += "[b]Strengths:[/b] [color=#8bcb6e]%s[/color]\n" % ", ".join(w.strengths)
	stats_text += "[b]Weaknesses:[/b] [color=#e8a0a0]%s[/color]" % ", ".join(w.weaknesses)
	_detail_stats.text = stats_text

	# Signature / finisher
	var sig_id := CardDB.get_signature_id(w.archetype)
	var fin_id := CardDB.get_finisher_id(w.archetype)
	var sig := CardDB.get_card(sig_id)
	var fin := CardDB.get_card(fin_id)
	var moves_text := "\n[b]SIGNATURE[/b]\n"
	if sig:
		moves_text += "[color=#f2c94c]%s[/color] — %s\n" % [sig.card_name, sig.description]
	else:
		moves_text += "—\n"
	moves_text += "\n[b]FINISHER[/b]\n"
	if fin:
		moves_text += "[color=#ff6b9d]%s[/color] — %s\n" % [fin.card_name, fin.description]
	else:
		moves_text += "—\n"
	_detail_moves.text = moves_text

	# Update button styles
	for i in range(_card_buttons.size()):
		var btn := _card_buttons[i]
		var ww := _wrestlers[i]
		var is_sel := i == _selected_index
		var style := StyleBoxFlat.new()
		style.corner_radius_top_left = 6
		style.corner_radius_top_right = 6
		style.corner_radius_bottom_left = 6
		style.corner_radius_bottom_right = 6
		style.content_margin_left = 16
		style.content_margin_right = 16
		style.content_margin_top = 10
		style.content_margin_bottom = 10
		style.border_width_left = 4
		style.border_color = ww.color if is_sel else Color("#3a3444")
		style.bg_color = Color(ww.portrait_color, 0.55) if is_sel else Color("#1b1822")
		btn.add_theme_stylebox_override("normal", style)
		btn.add_theme_stylebox_override("hover", style)
		btn.add_theme_stylebox_override("pressed", style)
		btn.add_theme_stylebox_override("focus", style)
		btn.add_theme_color_override("font_color", Color("#f5f0e8") if is_sel else Color("#cfc6ba"))
		btn.add_theme_color_override("font_hover_color", Color("#f5f0e8"))
		btn.add_theme_color_override("font_pressed_color", Color("#f5f0e8"))
		btn.add_theme_color_override("font_focus_color", Color("#f5f0e8"))

	# Update start button color
	_style_primary_button(_start_btn, w.color)


func _on_start_career() -> void:
	var w := _wrestlers[_selected_index]
	GameState.start_new_run(w, GameState.chosen_seed)
	GameState.chosen_seed = -1
	GameState.checkpoint()
	get_tree().change_scene_to_file("res://scenes/run_map.tscn")


func _style_primary_button(btn: Button, accent: Color = Color("#f2c94c")) -> void:
	btn.add_theme_font_size_override("font_size", 20)
	btn.add_theme_color_override("font_color", Color("#141218"))
	btn.add_theme_color_override("font_hover_color", Color("#141218"))
	btn.add_theme_color_override("font_pressed_color", Color("#141218"))
	btn.add_theme_color_override("font_focus_color", Color("#141218"))
	var style := StyleBoxFlat.new()
	style.bg_color = accent
	style.corner_radius_top_left = 6
	style.corner_radius_top_right = 6
	style.corner_radius_bottom_left = 6
	style.corner_radius_bottom_right = 6
	style.content_margin_left = 20
	style.content_margin_right = 20
	style.content_margin_top = 12
	style.content_margin_bottom = 12
	btn.add_theme_stylebox_override("normal", style)
	var hover := style.duplicate() as StyleBoxFlat
	hover.bg_color = accent.lightened(0.15)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", hover)
	btn.add_theme_stylebox_override("focus", style)
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND


func _style_secondary_button(btn: Button) -> void:
	btn.add_theme_font_size_override("font_size", 14)
	btn.add_theme_color_override("font_color", Color("#d8d0c4"))
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#2a2632")
	style.corner_radius_top_left = 4
	style.corner_radius_top_right = 4
	style.corner_radius_bottom_left = 4
	style.corner_radius_bottom_right = 4
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 8
	style.content_margin_bottom = 8
	btn.add_theme_stylebox_override("normal", style)
	var hover := style.duplicate() as StyleBoxFlat
	hover.bg_color = Color("#3a3444")
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", hover)
	btn.add_theme_stylebox_override("focus", style)
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND


func vbox_add(parent: VBoxContainer, child: Node) -> void:
	parent.add_child(child)
