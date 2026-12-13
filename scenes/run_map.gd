extends Control

var _node_list: VBoxContainer
var _action_panel: VBoxContainer
var _action_title: Label
var _action_body: RichTextLabel
var _action_buttons: VBoxContainer
var _status_label: RichTextLabel


func _ready() -> void:
	_build_ui()
	_refresh()


func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.color = Color("#141218")
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	# subtle accent
	var accent := ColorRect.new()
	accent.color = Color(0.95, 0.78, 0.3, 0.05)
	accent.anchor_left = 0.6
	accent.anchor_right = 1.0
	accent.anchor_top = 0.0
	accent.anchor_bottom = 1.0
	accent.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(accent)

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 40)
	margin.add_theme_constant_override("margin_right", 40)
	margin.add_theme_constant_override("margin_top", 28)
	margin.add_theme_constant_override("margin_bottom", 28)
	add_child(margin)

	var root_v := VBoxContainer.new()
	root_v.add_theme_constant_override("separation", 16)
	margin.add_child(root_v)

	# Header
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 16)
	root_v.add_child(header)

	var title_box := VBoxContainer.new()
	title_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title_box)

	var eyebrow := Label.new()
	eyebrow.text = "CAREER RUN"
	eyebrow.add_theme_font_size_override("font_size", 14)
	eyebrow.add_theme_color_override("font_color", Color("#f2c94c"))
	title_box.add_child(eyebrow)

	var title := Label.new()
	title.text = "THE ROAD TO THE BELT"
	title.add_theme_font_size_override("font_size", 38)
	title.add_theme_color_override("font_color", Color("#f5f0e8"))
	title_box.add_child(title)

	_status_label = RichTextLabel.new()
	_status_label.bbcode_enabled = true
	_status_label.fit_content = true
	_status_label.scroll_active = false
	_status_label.custom_minimum_size = Vector2(420, 0)
	_status_label.add_theme_font_size_override("normal_font_size", 15)
	_status_label.add_theme_color_override("default_color", Color("#ddd4c8"))
	header.add_child(_status_label)

	# Content
	var content := HBoxContainer.new()
	content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 24)
	root_v.add_child(content)

	# Left: map
	var map_panel := PanelContainer.new()
	map_panel.custom_minimum_size = Vector2(520, 0)
	map_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var map_style := StyleBoxFlat.new()
	map_style.bg_color = Color("#1a1720")
	map_style.border_color = Color("#3a3444")
	map_style.border_width_left = 2
	map_style.border_width_top = 2
	map_style.border_width_right = 2
	map_style.border_width_bottom = 2
	map_style.corner_radius_top_left = 8
	map_style.corner_radius_top_right = 8
	map_style.corner_radius_bottom_left = 8
	map_style.corner_radius_bottom_right = 8
	map_style.content_margin_left = 24
	map_style.content_margin_right = 24
	map_style.content_margin_top = 20
	map_style.content_margin_bottom = 20
	map_panel.add_theme_stylebox_override("panel", map_style)
	content.add_child(map_panel)

	var map_scroll := ScrollContainer.new()
	map_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	map_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	map_panel.add_child(map_scroll)

	_node_list = VBoxContainer.new()
	_node_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_node_list.add_theme_constant_override("separation", 10)
	map_scroll.add_child(_node_list)

	# Right: action panel
	var action_panel_wrap := PanelContainer.new()
	action_panel_wrap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	action_panel_wrap.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var action_style := StyleBoxFlat.new()
	action_style.bg_color = Color("#1b1822")
	action_style.border_color = Color("#f2c94c")
	action_style.border_width_left = 2
	action_style.border_width_top = 2
	action_style.border_width_right = 2
	action_style.border_width_bottom = 2
	action_style.corner_radius_top_left = 8
	action_style.corner_radius_top_right = 8
	action_style.corner_radius_bottom_left = 8
	action_style.corner_radius_bottom_right = 8
	action_style.content_margin_left = 28
	action_style.content_margin_right = 28
	action_style.content_margin_top = 24
	action_style.content_margin_bottom = 24
	action_panel_wrap.add_theme_stylebox_override("panel", action_style)
	content.add_child(action_panel_wrap)

	_action_panel = VBoxContainer.new()
	_action_panel.add_theme_constant_override("separation", 14)
	action_panel_wrap.add_child(_action_panel)

	_action_title = Label.new()
	_action_title.text = "NEXT UP"
	_action_title.add_theme_font_size_override("font_size", 30)
	_action_title.add_theme_color_override("font_color", Color("#f5f0e8"))
	_action_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_action_panel.add_child(_action_title)

	_action_body = RichTextLabel.new()
	_action_body.bbcode_enabled = true
	_action_body.fit_content = true
	_action_body.scroll_active = false
	_action_body.custom_minimum_size = Vector2(0, 96)
	_action_body.add_theme_font_size_override("normal_font_size", 16)
	_action_body.add_theme_color_override("default_color", Color("#e6ddd0"))
	_action_panel.add_child(_action_body)

	_action_buttons = VBoxContainer.new()
	_action_buttons.add_theme_constant_override("separation", 10)
	_action_panel.add_child(_action_buttons)

	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_action_panel.add_child(spacer)

	var bottom_row := HBoxContainer.new()
	_action_panel.add_child(bottom_row)
	var deck_btn := Button.new()
	deck_btn.text = "VIEW DECK (%d)" % GameState.deck.size()
	deck_btn.custom_minimum_size = Vector2(160, 40)
	_style_secondary_button(deck_btn)
	deck_btn.pressed.connect(_show_deck_popup)
	bottom_row.add_child(deck_btn)
	var menu := _make_primary_button("MAIN MENU")
	menu.custom_minimum_size = Vector2(160,40)
	menu.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/main_menu.tscn"))
	bottom_row.add_child(menu)


func _refresh() -> void:
	# Status
	var w := GameState.selected_wrestler
	var mgr := GameState.manager_name if GameState.manager_name != "" else "None"
	_status_label.text = "[b]%s[/b]  |  Condition: [color=#f2a6a6]%d/%d[/color]  |  Deck: [color=#9ad1ff]%d[/color]  |  Manager: [color=#f2c94c]%s[/color]\n[color=#a8a19a]Wins: %d  |  Pins: %d[/color]" % [
		w.display_name if w else "Unknown",
		GameState.current_condition,
		GameState.max_condition,
		GameState.deck.size(),
		mgr,
		GameState.matches_won,
		GameState.total_pins,
	]

	_status_label.text += "\nSeed %d    Gear %s   %s" % [GameState.run_seed,", ".join(GameState.gear) if GameState.gear else "None",GameState.save_error]
	# Map nodes
	for child in _node_list.get_children():
		child.queue_free()

	for i in range(GameState.run_nodes.size()):
		var node: Dictionary = GameState.run_nodes[i]
		var row := _make_node_row(i, node)
		_node_list.add_child(row)
		if i == GameState.current_node_index:
			_node_list.get_parent().call_deferred("ensure_control_visible",row)

	# Action panel
	_refresh_action_panel()


func _make_node_row(index: int, node: Dictionary) -> PanelContainer:
	var panel := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.corner_radius_top_left = 6
	style.corner_radius_top_right = 6
	style.corner_radius_bottom_left = 6
	style.corner_radius_bottom_right = 6
	style.content_margin_left = 14
	style.content_margin_right = 14
	style.content_margin_top = 10
	style.content_margin_bottom = 10

	var is_current := index == GameState.current_node_index
	var is_done := index < GameState.current_node_index
	var is_future := index > GameState.current_node_index

	if is_current:
		style.bg_color = Color("#3a2f1a")
		style.border_color = Color("#f2c94c")
		style.border_width_left = 3
		style.border_width_top = 2
		style.border_width_right = 2
		style.border_width_bottom = 2
	elif is_done:
		style.bg_color = Color("#1d2a1f")
		style.border_color = Color("#5a7a5a")
		style.border_width_left = 2
		style.border_width_top = 1
		style.border_width_right = 1
		style.border_width_bottom = 1
	else:
		style.bg_color = Color("#1a1820")
		style.border_color = Color("#3a3444")
		style.border_width_left = 2
		style.border_width_top = 1
		style.border_width_right = 1
		style.border_width_bottom = 1
	panel.add_theme_stylebox_override("panel", style)

	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 12)
	panel.add_child(h)

	var marker := Label.new()
	marker.custom_minimum_size = Vector2(34, 0)
	marker.add_theme_font_size_override("font_size", 18)
	if is_done:
		marker.text = "✓"
		marker.add_theme_color_override("font_color", Color("#8bcb6e"))
	elif is_current:
		marker.text = "▶"
		marker.add_theme_color_override("font_color", Color("#f2c94c"))
	else:
		marker.text = "•"
		marker.add_theme_color_override("font_color", Color("#6a646d"))
	h.add_child(marker)

	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(v)

	var label_text := str(node.get("label", "Node"))
	var type_text := str(node.get("type", ""))
	var line1 := Label.new()
	line1.text = label_text
	line1.add_theme_font_size_override("font_size", 17)
	line1.add_theme_color_override("font_color", Color("#f5f0e8") if not is_future else Color("#9a948d"))
	v.add_child(line1)

	var line2 := Label.new()
	line2.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	line2.add_theme_font_size_override("font_size", 13)
	line2.add_theme_color_override("font_color", Color("#b8b0a4") if is_current else Color("#7e7872"))
	if type_text == "match":
		var e := EnemyData.get_enemy(str(node.get("enemy_id", "")))
		line2.text = "vs %s — %s" % [e.display_name, e.title]
	elif type_text == "match_choice":
		var ids: Array = node.get("enemy_ids", [])
		var names: Array[String] = []
		for eid in ids:
			names.append(EnemyData.get_enemy(str(eid)).display_name)
		line2.text = "Choose your opponent: " + " or ".join(names)
	elif type_text == "locker_room":
		line2.text = "Heal, pick a reward card, and prepare."
	else:
		line2.text = type_text
	v.add_child(line2)

	return panel


func _refresh_action_panel() -> void:
	for child in _action_buttons.get_children():
		child.queue_free()

	if GameState.run_won:
		_action_title.text = "CHAMPION!"
		_action_body.text = "You climbed the card and took the belt. The crowd is on its feet."
		var btn := _make_primary_button("VIEW RESULTS")
		btn.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/run_end.tscn"))
		_action_buttons.add_child(btn)
		return

	if GameState.run_lost:
		_action_title.text = "DEFEATED"
		_action_body.text = "The run is over. Back to the gym."
		var btn := _make_primary_button("VIEW RESULTS")
		btn.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/run_end.tscn"))
		_action_buttons.add_child(btn)
		return

	var node := GameState.get_current_node()
	if node.is_empty():
		_action_title.text = "NO NODE"
		_action_body.text = "Something went wrong."
		return

	var type_text := str(node.get("type", ""))
	var rule := str(node.get("rules","Standard"))
	match type_text:
		"match":
			var e := EnemyData.get_enemy(str(node.get("enemy_id", "")))
			_action_title.text = "NEXT MATCH"
			_action_body.text = _format_enemy_preview(e, str(node.get("label", "Match"))) + "\n" + GameState.RULES[rule]
			var btn := _make_primary_button("ENTER THE RING")
			btn.pressed.connect(func(): _start_match(e.id))
			_action_buttons.add_child(btn)
		"match_choice":
			_action_title.text = "CHOOSE YOUR OPPONENT"
			_action_body.text = "[b]%s[/b]   %s" % [node.label,GameState.RULES[rule]]
			var ids: Array = node.get("enemy_ids", [])
			for eid in ids:
				var e := EnemyData.get_enemy(str(eid))
				var btn := _make_primary_button("FACE %s" % e.display_name, e.color)
				btn.custom_minimum_size = Vector2(320, 48)
				btn.pressed.connect(func(): _start_match(e.id))
				_action_buttons.add_child(btn)
				var sub := Label.new()
				sub.text = "%s  |  Condition: %d  |  %s" % [e.title, GameState.opponent_condition(e), e.description]
				sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				sub.add_theme_font_size_override("font_size", 13)
				sub.add_theme_color_override("font_color", Color("#b8b0a4"))
				_action_buttons.add_child(sub)
		"locker_room":
			_action_title.text = "LOCKER ROOM"
			var extra := ""
			if bool(node.get("big_heal", false)):
				extra = "\n[color=#8bcb6e]Championship prep: bigger heal available.[/color]"
			_action_body.text = "[b]Catch your breath.[/b] Heal up, add a move to your arsenal, and get ready for what's next.%s" % extra
			var btn := _make_primary_button("ENTER LOCKER ROOM")
			btn.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/locker_room.tscn"))
			_action_buttons.add_child(btn)
		_:
			_action_title.text = "UNKNOWN NODE"
			_action_body.text = str(node)


func _format_enemy_preview(e: EnemyData, label: String) -> String:
	return "[b]%s[/b]\n[color=#f2c94c]%s[/color] — %s\n\n%s\n\nCondition: [color=#f2a6a6]%d[/color]  |  Style: [color=#9ad1ff]%s[/color]\n[color=#b8b0a4]\"%s\"[/color]" % [
		label,
		e.display_name,
		e.title,
		e.description,
		GameState.opponent_condition(e),
		e.ai_style.capitalize(),
		e.taunt_line,
	]


func _start_match(enemy_id: String) -> void:
	GameState.set_current_enemy(enemy_id)
	get_tree().change_scene_to_file("res://scenes/match/match.tscn")


func _show_deck_popup() -> void:
	# Simple overlay listing the deck
	var overlay := ColorRect.new()
	overlay.color = Color(0, 0, 0, 0.75)
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(overlay)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(700, 500)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#1c1822")
	style.border_color = Color("#f2c94c")
	style.border_width_left = 2
	style.border_width_top = 2
	style.border_width_right = 2
	style.border_width_bottom = 2
	style.corner_radius_top_left = 8
	style.corner_radius_top_right = 8
	style.corner_radius_bottom_left = 8
	style.corner_radius_bottom_right = 8
	style.content_margin_left = 24
	style.content_margin_right = 24
	style.content_margin_top = 20
	style.content_margin_bottom = 20
	panel.add_theme_stylebox_override("panel", style)
	center.add_child(panel)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	panel.add_child(v)

	var title := Label.new()
	title.text = "YOUR DECK (%d cards)" % GameState.deck.size()
	title.add_theme_font_size_override("font_size", 24)
	title.add_theme_color_override("font_color", Color("#f2c94c"))
	v.add_child(title)

	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(640, 380)
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(scroll)

	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 4)
	scroll.add_child(list)

	# Sort by type then name
	var sorted: Array[CardData] = []
	for c in GameState.deck:
		sorted.append(c)
	sorted.sort_custom(func(a: CardData, b: CardData) -> bool:
		if a.type == b.type:
			return a.card_name < b.card_name
		return a.type < b.type
	)

	for c in sorted:
		var lbl := RichTextLabel.new()
		lbl.bbcode_enabled = true
		lbl.fit_content = true
		lbl.scroll_active = false
		lbl.add_theme_font_size_override("normal_font_size", 14)
		var color_hex := c.get_type_color().to_html(false)
		lbl.text = "[color=#%s][%s][/color] [b]%s[/b] [color=#aaa](%d STA)[/color] — %s" % [color_hex, c.type, c.card_name, c.cost, c.description]
		list.add_child(lbl)

	var close := _make_primary_button("CLOSE")
	close.pressed.connect(func(): overlay.queue_free())
	v.add_child(close)


func _make_primary_button(text: String, accent: Color = Color("#f2c94c")) -> Button:
	var btn := Button.new()
	btn.text = text
	btn.custom_minimum_size = Vector2(260, 46)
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
	return btn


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
