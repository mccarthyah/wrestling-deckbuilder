extends Control

var _how_to_panel: PanelContainer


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

	# Main layout
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 90)
	margin.add_theme_constant_override("margin_right", 90)
	margin.add_theme_constant_override("margin_top", 70)
	margin.add_theme_constant_override("margin_bottom", 40)
	add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_theme_constant_override("separation", 18)
	margin.add_child(vbox)

	# Top spacer
	var top_spacer := Control.new()
	top_spacer.custom_minimum_size = Vector2(0, 30)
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
	spacer.custom_minimum_size = Vector2(0, 30)
	vbox.add_child(spacer)

	# Buttons
	var button_row := VBoxContainer.new()
	button_row.add_theme_constant_override("separation", 14)
	button_row.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	vbox.add_child(button_row)

	var new_run_btn := _make_menu_button("NEW RUN", Color("#f2c94c"))
	new_run_btn.pressed.connect(_on_new_run)
	button_row.add_child(new_run_btn)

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
	footer.text = "5 systems. 1 ring. No scripted finishes.  |  Godot 4.7.2 stable"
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
	body.add_theme_font_size_override("normal_font_size", 17)
	body.add_theme_color_override("default_color", Color("#e6ddd0"))
	body.text = """[b]WIN THE CROWD. WIN THE MATCH. TAKE THE BELT.[/b]

You are a pro wrestler climbing the card in a roguelike career run. Each match is a deck-building battle.

[b]THE 5 SYSTEMS[/b]
• [color=#7fd4ff]Stamina[/color] — Your energy each turn. Spend it to play cards.
• [color=#f2a6a6]Condition[/color] — Your body. If it hits 0, you're knocked out.
• [color=#f2c94c]Momentum[/color] — Build it with big moves. You need it to hit [b]Finishers[/b].
• [color=#ffd36a]Crowd Heat[/color] — Work the crowd. High heat powers up your offense.
• [color=#d4a8ff]Pin Vulnerability[/color] — Worn-down opponents are easier to pin.

[b]HOW TO WIN A MATCH[/b]
• Drop your opponent's condition, then play [b]Go for the Pin![/b]
• Build [b]Momentum[/b], hit your [b]Signature[/b] / [b]Finisher[/b], then cover for the 1-2-3.
• [b]Submissions[/b] hurt even more when the target is vulnerable or downed.
• Big moments create [b]near falls[/b] — don't panic, keep the pressure on.

[b]BETWEEN MATCHES[/b]
• Visit the Locker Room to heal, pick new cards, and hire a manager.
• Build a deck that fits your wrestler: Powerhouse, High Flyer, Technician, or Heel.

[b]TIP[/b]
A finisher without a follow-up pin is just a highlight reel. A finisher into a pin is a championship."""
	v.add_child(body)

	var close_btn := _make_menu_button("BACK TO THE LOCKER ROOM", Color("#f2c94c"))
	close_btn.pressed.connect(func(): _how_to_panel.visible = false)
	v.add_child(close_btn)


func _on_new_run() -> void:
	GameState.reset_all()
	get_tree().change_scene_to_file("res://scenes/wrestler_select.tscn")


func _on_how_to_play() -> void:
	_how_to_panel.visible = true


func _on_quit() -> void:
	get_tree().quit()
