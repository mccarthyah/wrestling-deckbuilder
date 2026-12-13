extends Control


func _ready() -> void:
	_build_ui()


func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.color = Color("#141218")
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	# accent
	var accent := ColorRect.new()
	var won := GameState.run_won
	accent.color = Color(0.95, 0.78, 0.3, 0.08) if won else Color(0.9, 0.2, 0.2, 0.06)
	accent.set_anchors_preset(Control.PRESET_FULL_RECT)
	accent.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(accent)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(760, 0)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#1c1822")
	style.border_color = Color("#f2c94c") if won else Color("#d95f5f")
	style.border_width_left = 3
	style.border_width_top = 3
	style.border_width_right = 3
	style.border_width_bottom = 3
	style.corner_radius_top_left = 10
	style.corner_radius_top_right = 10
	style.corner_radius_bottom_left = 10
	style.corner_radius_bottom_right = 10
	style.content_margin_left = 40
	style.content_margin_right = 40
	style.content_margin_top = 36
	style.content_margin_bottom = 36
	panel.add_theme_stylebox_override("panel", style)
	center.add_child(panel)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 16)
	panel.add_child(v)

	var eyebrow := Label.new()
	eyebrow.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	eyebrow.add_theme_font_size_override("font_size", 14)
	eyebrow.add_theme_color_override("font_color", Color("#f2c94c") if won else Color("#e8a0a0"))
	eyebrow.text = "CAREER RUN COMPLETE" if won else "CAREER RUN OVER"
	v.add_child(eyebrow)

	var title := Label.new()
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 54)
	if won:
		title.text = "NEW CHAMPION!"
		title.add_theme_color_override("font_color", Color("#f2c94c"))
	else:
		title.text = "DEFEATED"
		title.add_theme_color_override("font_color", Color("#ff7777"))
	v.add_child(title)

	var w := GameState.selected_wrestler
	var subtitle := Label.new()
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	subtitle.add_theme_font_size_override("font_size", 20)
	subtitle.add_theme_color_override("font_color", Color("#f5f0e8"))
	if won:
		subtitle.text = "%s has climbed the card and claimed the championship belt!" % (w.display_name if w else "The wrestler")
	else:
		subtitle.text = "%s's run ends here. The locker room is quiet, but the story isn't over." % (w.display_name if w else "The wrestler")
	v.add_child(subtitle)

	var body := RichTextLabel.new()
	body.bbcode_enabled = true
	body.fit_content = true
	body.scroll_active = false
	body.add_theme_font_size_override("normal_font_size", 17)
	body.add_theme_color_override("default_color", Color("#ddd4c8"))
	var mgr := GameState.manager_name if GameState.manager_name != "" else "None"
	body.text = """[b]RUN STATS[/b]
Wrestler: [color=#f2c94c]%s[/color]
Matches Won: [color=#8bcb6e]%d / 10[/color]
Pinfall Wins: [color=#ffd36a]%d[/color]
Total Damage Dealt: [color=#ff9999]%d[/color]
Final Deck Size: [color=#9ad1ff]%d[/color]
Manager: [color=#f2c94c]%s[/color]
Condition Remaining: [color=#f2a6a6]%d / %d[/color]""" % [
		w.display_name if w else "Unknown",
		GameState.matches_won,
		GameState.total_pins,
		GameState.total_damage_dealt,
		GameState.deck.size(),
		mgr,
		maxi(0, GameState.current_condition),
		GameState.max_condition,
	]
	body.text += "\nSubmissions %d    •    Stars %d    •    Seed %d    %s" % [GameState.submissions, GameState.stars, GameState.run_seed, GameState.save_error]
	v.add_child(body)

	if won:
		var belt := Label.new()
		belt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		belt.add_theme_font_size_override("font_size", 18)
		belt.add_theme_color_override("font_color", Color("#ffd36a"))
		belt.text = "★ ★ ★  WORLD HEAVYWEIGHT CHAMPION  ★ ★ ★"
		v.add_child(belt)

	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0, 10)
	v.add_child(spacer)

	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation", 16)
	v.add_child(buttons)

	var new_run := Button.new()
	new_run.text = "NEW RUN"
	new_run.custom_minimum_size = Vector2(200, 48)
	_style_button(new_run, Color("#f2c94c"))
	new_run.pressed.connect(func():
		GameState.reset_all()
		get_tree().change_scene_to_file("res://scenes/wrestler_select.tscn")
	)
	buttons.add_child(new_run)

	var menu := Button.new()
	menu.text = "MAIN MENU"
	menu.custom_minimum_size = Vector2(200, 48)
	_style_button(menu, Color("#d8d0c4"))
	menu.pressed.connect(func():
		GameState.reset_all()
		get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
	)
	buttons.add_child(menu)


func _style_button(btn: Button, accent: Color) -> void:
	btn.add_theme_font_size_override("font_size", 18)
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
	style.content_margin_left = 16
	style.content_margin_right = 16
	style.content_margin_top = 10
	style.content_margin_bottom = 10
	btn.add_theme_stylebox_override("normal", style)
	var hover := style.duplicate() as StyleBoxFlat
	hover.bg_color = accent.lightened(0.15)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", hover)
	btn.add_theme_stylebox_override("focus", style)
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
