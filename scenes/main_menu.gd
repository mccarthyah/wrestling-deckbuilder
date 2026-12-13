extends Control

var _how_to_panel: PanelContainer
var _seed: LineEdit


func _ready() -> void:
	_build_ui()


func _build_ui() -> void:
	# Background
	var bg := ColorRect.new()
	bg.color = Color("#141218")
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	# Decorative ring ropes (horizontal lines)
	var rope_container := Control.new()
	rope_container.set_anchors_preset(Control.PRESET_FULL_RECT)
	rope_container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(rope_container)
	for i in range(5):
		var rope := ColorRect.new()
		rope.color = Color(0.9, 0.25, 0.25, 0.12 - i * 0.015)
		rope.anchor_left = 0.0
		rope.anchor_right = 1.0
		rope.anchor_top = 0.0
		rope.anchor_bottom = 0.0
		rope.offset_top = 120 + i * 110
		rope.offset_bottom = rope.offset_top + 3
		rope.mouse_filter = Control.MOUSE_FILTER_IGNORE
		rope_container.add_child(rope)

	# Diagonal accent
	var accent := ColorRect.new()
	accent.color = Color(0.95, 0.78, 0.3, 0.06)
	accent.set_anchors_preset(Control.PRESET_FULL_RECT)
	accent.offset_left = 700
	accent.rotation = 0.15
	accent.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(accent)

	var accent2 := ColorRect.new()
	accent2.color = Color(0.95, 0.3, 0.3, 0.05)
	accent2.anchor_left = 0.0
	accent2.anchor_right = 0.0
	accent2.anchor_top = 0.0
	accent2.anchor_bottom = 1.0
	accent2.offset_left = 80
	accent2.offset_right = 140
	accent2.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(accent2)

	var belt := preload("res://scenes/belt.gd").new()
	add_child(belt)
	belt.anchor_left = 0.55
	belt.anchor_right = 0.97
	belt.anchor_top = 0.12
	belt.anchor_bottom = 0.85

	# Main layout
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 90)
	margin.add_theme_constant_override("margin_right", 90)
	margin.add_theme_constant_override("margin_top", 40)
	margin.add_theme_constant_override("margin_bottom", 40)
	add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_theme_constant_override("separation", 10)
	margin.add_child(vbox)

	# Top spacer
	var top_spacer := Control.new()
	top_spacer.custom_minimum_size = Vector2(0, 8)
	vbox.add_child(top_spacer)

	# Eyebrow
	var eyebrow := Label.new()
	eyebrow.text = "A PRO WRESTLING ROGUELIKE DECKBUILDER"
	eyebrow.add_theme_font_size_override("font_size", 16)
	eyebrow.add_theme_color_override("font_color", Color("#f2c94c"))
	eyebrow.add_theme_constant_override("letter_spacing", 4)
	vbox.add_child(eyebrow)

	# Title
	var title := Label.new()
	title.text = "ROPEBREAK"
	title.add_theme_font_size_override("font_size", 96)
	title.add_theme_color_override("font_color", Color("#f5f0e8"))
	vbox.add_child(title)

	# Subtitle
	var subtitle := Label.new()
	subtitle.text = "Build your moves. Work the crowd. Take the belt."
	subtitle.add_theme_font_size_override("font_size", 24)
	subtitle.add_theme_color_override("font_color", Color("#c9c0b5"))
	vbox.add_child(subtitle)

	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0, 8)
	vbox.add_child(spacer)

	# Buttons
	var button_row := VBoxContainer.new()
	button_row.add_theme_constant_override("separation", 8)
	button_row.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	vbox.add_child(button_row)

	if GameState.load_checkpoint():
		var resume := _make_menu_button("CONTINUE CAREER", Color("#8bcb6e"))
		resume.pressed.connect(func():
			if GameState.load_checkpoint(true):
				get_tree().change_scene_to_file("res://scenes/run_map.tscn")
		)
		button_row.add_child(resume)
	var new_run_btn := _make_menu_button("NEW RUN", Color("#f2c94c"))
	new_run_btn.pressed.connect(_on_new_run)
	button_row.add_child(new_run_btn)
	if GameState.best_wins == GameState.MATCH_COUNT:
		var gold := CheckButton.new()
		gold.text = "Champion colours"
		gold.button_pressed = GameState.gold_attire
		gold.toggled.connect(func(active: bool): GameState.gold_attire = active)
		button_row.add_child(gold)
	_seed = LineEdit.new()
	_seed.placeholder_text = "Optional seed (0 to 4294967295)"
	_seed.max_length = 10
	_seed.custom_minimum_size = Vector2(340,36)
	button_row.add_child(_seed)

	var how_btn := _make_menu_button("HOW TO PLAY", Color("#e8e0d5"))
	how_btn.pressed.connect(_on_how_to_play)
	button_row.add_child(how_btn)

	var quit_btn := _make_menu_button("QUIT", Color("#b8aea0"))
	quit_btn.pressed.connect(_on_quit)
	button_row.add_child(quit_btn)

	# Bottom fill
	var bottom_fill := Control.new()
	bottom_fill.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(bottom_fill)

	# Footer
	var footer := Label.new()
	footer.text = "10 bouts   /   1 belt     •     Best career   %d wins     •     Starting a career replaces your checkpoint." % GameState.best_wins
	footer.add_theme_font_size_override("font_size", 13)
	footer.add_theme_color_override("font_color", Color("#7a746d"))
	vbox.add_child(footer)

	# How-to panel (hidden)
	_build_how_to_panel()


func _make_menu_button(text: String, accent: Color) -> Button:
	var btn := Button.new()
	btn.text = "  " + text + "  "
	btn.custom_minimum_size = Vector2(280, 52)
	btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
	btn.add_theme_font_size_override("font_size", 22)
	btn.add_theme_color_override("font_color", accent)
	btn.add_theme_color_override("font_hover_color", Color("#141218"))
	btn.add_theme_color_override("font_pressed_color", Color("#141218"))
	btn.add_theme_color_override("font_focus_color", Color("#141218"))

	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0, 0, 0, 0)
	normal.border_width_left = 4
	normal.border_color = accent
	normal.content_margin_left = 18
	normal.content_margin_right = 18
	normal.content_margin_top = 10
	normal.content_margin_bottom = 10
	btn.add_theme_stylebox_override("normal", normal)

	var hover := StyleBoxFlat.new()
	hover.bg_color = accent
	hover.border_width_left = 4
	hover.border_color = accent
	hover.content_margin_left = 18
	hover.content_margin_right = 18
	hover.content_margin_top = 10
	hover.content_margin_bottom = 10
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", hover)
	btn.add_theme_stylebox_override("focus", hover)

	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	return btn


func _build_how_to_panel() -> void:
	_how_to_panel = PanelContainer.new()
	_how_to_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	_how_to_panel.visible = false
	add_child(_how_to_panel)

	var panel_bg := StyleBoxFlat.new()
	panel_bg.bg_color = Color(0.06, 0.05, 0.07, 0.92)
	_how_to_panel.add_theme_stylebox_override("panel", panel_bg)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_how_to_panel.add_child(center)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(860, 0)
	var card_style := StyleBoxFlat.new()
	card_style.bg_color = Color("#1c1822")
	card_style.border_color = Color("#f2c94c")
	card_style.border_width_left = 2
	card_style.border_width_top = 2
	card_style.border_width_right = 2
	card_style.border_width_bottom = 2
	card_style.corner_radius_top_left = 6
	card_style.corner_radius_top_right = 6
	card_style.corner_radius_bottom_left = 6
	card_style.corner_radius_bottom_right = 6
	card_style.content_margin_left = 36
	card_style.content_margin_right = 36
	card_style.content_margin_top = 28
	card_style.content_margin_bottom = 28
	card.add_theme_stylebox_override("panel", card_style)
	center.add_child(card)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	card.add_child(v)

	var title := Label.new()
	title.text = "HOW TO PLAY"
	title.add_theme_font_size_override("font_size", 34)
	title.add_theme_color_override("font_color", Color("#f2c94c"))
	v.add_child(title)

	var body := RichTextLabel.new()
	body.bbcode_enabled = true
	body.fit_content = true
	body.scroll_active = false
	body.custom_minimum_size = Vector2(780, 380)
	body.add_theme_font_size_override("normal_font_size", 16)
	body.add_theme_color_override("default_color", Color("#e6ddd0"))
	body.text = """[b]WIN THE CROWD. WIN THE MATCH. TAKE THE BELT.[/b]

Read the opponent’s next move. Play up to 3 Stamina from five cards. End Turn discards your hand and refreshes Stamina. Reserve a reversal and its cost to defend at the bell.

[b]MAKE THE COVER[/b]
Wear down Condition to win by knockout. Downed and Exposed improve your pin chances. Finishers spend Momentum and open a free cover before your next move. One attempt per turn. Kickouts build Heat.

[b]WORK A HOLD[/b]
Attack the same body part twice to improve submissions. Holds can make a rival tap at 20% Condition, or 35% under Technical rules. Repeated targeting adds 8 percentage points. High Heat boosts damage at 50 and 80.

[b]WORK THE CROWD[/b]
Vary moves, chain combos and create near falls to earn stars and extra recovery. Three referee warnings cost the match outside No DQ bouts.

[b]BETWEEN MATCHES[/b]
Recover, draft, cut or upgrade a move. Hire a manager and earn gear. Careers autosave at the map. A resumed match restarts from its opening bell."""
	v.add_child(body)

	var close_btn := _make_menu_button("BACK TO MENU", Color("#f2c94c"))
	close_btn.pressed.connect(func(): _how_to_panel.visible = false)
	v.add_child(close_btn)


func _on_new_run() -> void:
	if _seed.text != "" and (not _seed.text.is_valid_int() or int(_seed.text) < 0 or int(_seed.text) > 4294967295):
		_seed.text = ""
		_seed.placeholder_text = "Enter digits from 0 to 4294967295"
		return
	GameState.reset_all()
	GameState.chosen_seed = -1 if _seed.text == "" else int(_seed.text)
	get_tree().change_scene_to_file("res://scenes/wrestler_select.tscn")


func _on_how_to_play() -> void:
	_how_to_panel.visible = true


func _on_quit() -> void:
	get_tree().quit()
