extends Control

var _status_label: RichTextLabel
var _step_title: Label
var _step_body: RichTextLabel
var _options_container: VBoxContainer
var _continue_btn: Button

var _step: String = "recovery" # recovery -> reward -> manager -> done
var _rng := RandomNumberGenerator.new()
var _reward_cards: Array[CardData] = []
var _big_heal: bool = false


func _ready() -> void:
	_rng.randomize()
	var node := GameState.get_current_node()
	_big_heal = bool(node.get("big_heal", false))
	_build_ui()
	_show_recovery_step()


func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.color = Color("#141218")
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	# Locker room accent
	var accent := ColorRect.new()
	accent.color = Color(0.2, 0.6, 0.3, 0.06)
	accent.anchor_left = 0.0
	accent.anchor_right = 0.35
	accent.anchor_top = 0.0
	accent.anchor_bottom = 1.0
	accent.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(accent)

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 50)
	margin.add_theme_constant_override("margin_right", 50)
	margin.add_theme_constant_override("margin_top", 28)
	margin.add_theme_constant_override("margin_bottom", 28)
	add_child(margin)

	var root_v := VBoxContainer.new()
	root_v.add_theme_constant_override("separation", 16)
	margin.add_child(root_v)

	var eyebrow := Label.new()
	eyebrow.text = "BETWEEN MATCHES"
	eyebrow.add_theme_font_size_override("font_size", 14)
	eyebrow.add_theme_color_override("font_color", Color("#8bcb6e"))
	root_v.add_child(eyebrow)

	var title := Label.new()
	title.text = "LOCKER ROOM"
	title.add_theme_font_size_override("font_size", 42)
	title.add_theme_color_override("font_color", Color("#f5f0e8"))
	root_v.add_child(title)

	_status_label = RichTextLabel.new()
	_status_label.bbcode_enabled = true
	_status_label.fit_content = true
	_status_label.scroll_active = false
	_status_label.add_theme_font_size_override("normal_font_size", 16)
	_status_label.add_theme_color_override("default_color", Color("#ddd4c8"))
	root_v.add_child(_status_label)

	var divider := HSeparator.new()
	root_v.add_child(divider)

	_step_title = Label.new()
	_step_title.text = "RECOVERY"
	_step_title.add_theme_font_size_override("font_size", 28)
	_step_title.add_theme_color_override("font_color", Color("#f2c94c"))
	root_v.add_child(_step_title)

	_step_body = RichTextLabel.new()
	_step_body.bbcode_enabled = true
	_step_body.fit_content = true
	_step_body.scroll_active = false
	_step_body.custom_minimum_size = Vector2(0, 50)
	_step_body.add_theme_font_size_override("normal_font_size", 16)
	_step_body.add_theme_color_override("default_color", Color("#e6ddd0"))
	root_v.add_child(_step_body)

	_options_container = VBoxContainer.new()
	_options_container.add_theme_constant_override("separation", 10)
	_options_container.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_v.add_child(_options_container)

	var bottom := HBoxContainer.new()
	bottom.add_theme_constant_override("separation", 12)
	root_v.add_child(bottom)

	_continue_btn = Button.new()
	_continue_btn.text = "CONTINUE TO MAP"
	_continue_btn.custom_minimum_size = Vector2(240, 48)
	_continue_btn.visible = false
	_style_primary_button(_continue_btn)
	_continue_btn.pressed.connect(_on_continue)
	bottom.add_child(_continue_btn)

	_refresh_status()


func _refresh_status() -> void:
	var w := GameState.selected_wrestler
	var mgr := GameState.manager_name if GameState.manager_name != "" else "None"
	_status_label.text = "[b]%s[/b]  |  Condition: [color=#f2a6a6]%d/%d[/color]  |  Deck: [color=#9ad1ff]%d cards[/color]  |  Manager: [color=#f2c94c]%s[/color]" % [
		w.display_name if w else "Wrestler",
		GameState.current_condition,
		GameState.max_condition,
		GameState.deck.size(),
		mgr,
	]


func _clear_options() -> void:
	for child in _options_container.get_children():
		child.queue_free()


func _show_recovery_step() -> void:
	_step = "recovery"
	_clear_options()
	_continue_btn.visible = false
	_step_title.text = "RECOVERY"
	var heal_amt := 18 if _big_heal else 12
	_step_body.text = "Patch yourself up before the next match. Pick [b]one[/b]."

	var rest_btn := _make_option_button("Rest (Heal %d condition)" % heal_amt, "Tape up, breathe, drink water. The classic.")
	rest_btn.pressed.connect(func():
		GameState.heal_player(heal_amt)
		_log_choice("You rested and recovered %d condition." % heal_amt)
		_refresh_status()
		_show_reward_step()
	)
	_options_container.add_child(rest_btn)

	var train_btn := _make_option_button("Train (+3 Max Condition, heal 5)", "Light drills. Toughen up for the long run.")
	train_btn.pressed.connect(func():
		GameState.max_condition += 3
		GameState.heal_player(5)
		_log_choice("You trained hard. Max condition +3, healed 5.")
		_refresh_status()
		_show_reward_step()
	)
	_options_container.add_child(train_btn)

	var study_btn := _make_option_button("Study Tape (+10 Crowd Heat next match)", "Watch footage and plan your spots. Start the next match hotter.")
	study_btn.pressed.connect(func():
		GameState.bonus_start_heat += 10
		_log_choice("You studied tape. You'll start the next match with +10 Crowd Heat.")
		_refresh_status()
		_show_reward_step()
	)
	_options_container.add_child(study_btn)


func _show_reward_step() -> void:
	_step = "reward"
	_clear_options()
	_step_title.text = "ADD A MOVE"
	_step_body.text = "Pick [b]one[/b] card to add to your deck. Or skip."

	var w := GameState.selected_wrestler
	var archetype := w.archetype if w else ""
	_reward_cards = CardDB.get_random_rewards(3, archetype, _rng)

	for card in _reward_cards:
		var btn := _make_card_reward_button(card)
		btn.pressed.connect(func():
			GameState.add_card_to_deck(card)
			_log_choice("Added %s to your deck." % card.card_name)
			_refresh_status()
			_show_manager_or_done()
		)
		_options_container.add_child(btn)

	var skip := _make_option_button("Skip", "Keep your deck lean.")
	skip.pressed.connect(func():
		_log_choice("You skipped the card reward.")
		_show_manager_or_done()
	)
	_options_container.add_child(skip)


func _show_manager_or_done() -> void:
	# Manager offer only once (if no manager) and only after the first locker room (current node index is 1 or 3 etc)
	if GameState.manager_name == "":
		var node := GameState.get_current_node()
		# Offer manager at tier 1 or 2 locker rooms
		if int(node.get("tier", 1)) <= 2:
			_show_manager_step()
			return
	_show_done_step()


func _show_manager_step() -> void:
	_step = "manager"
	_clear_options()
	_step_title.text = "HIRE A MANAGER"
	_step_body.text = "A good manager can change your career. Pick [b]one[/b], or go solo."

	for opt in GameState.get_manager_options():
		var btn := _make_option_button(str(opt["name"]), str(opt["description"]))
		btn.pressed.connect(func():
			GameState.apply_manager(opt)
			_log_choice("Hired %s as your manager." % str(opt["name"]))
			_refresh_status()
			_show_done_step()
		)
		_options_container.add_child(btn)

	var skip := _make_option_button("Go solo", "No manager. Just you and the ring.")
	skip.pressed.connect(func():
		_log_choice("No manager. You're doing this your way.")
		_show_done_step()
	)
	_options_container.add_child(skip)


func _show_done_step() -> void:
	_step = "done"
	_clear_options()
	_step_title.text = "READY"
	_step_body.text = "You're patched up and ready for the next fight."
	_continue_btn.visible = true


func _log_choice(text: String) -> void:
	# Show as a small label in options area briefly by moving to next step which clears
	print(text)


func _on_continue() -> void:
	GameState.advance_node()
	get_tree().change_scene_to_file("res://scenes/run_map.tscn")


func _make_option_button(title: String, desc: String) -> Button:
	var btn := Button.new()
	btn.custom_minimum_size = Vector2(760, 64)
	btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
	btn.text = "  %s\n  %s" % [title, desc]
	btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	btn.add_theme_font_size_override("font_size", 16)
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.add_theme_color_override("font_color", Color("#f5f0e8"))
	btn.add_theme_color_override("font_hover_color", Color("#141218"))
	btn.add_theme_color_override("font_pressed_color", Color("#141218"))
	btn.add_theme_color_override("font_focus_color", Color("#141218"))

	var style := StyleBoxFlat.new()
	style.bg_color = Color("#23202a")
	style.border_color = Color("#5a5462")
	style.border_width_left = 3
	style.border_width_top = 1
	style.border_width_right = 1
	style.border_width_bottom = 1
	style.corner_radius_top_left = 6
	style.corner_radius_top_right = 6
	style.corner_radius_bottom_left = 6
	style.corner_radius_bottom_right = 6
	style.content_margin_left = 14
	style.content_margin_right = 14
	style.content_margin_top = 10
	style.content_margin_bottom = 10
	btn.add_theme_stylebox_override("normal", style)

	var hover := style.duplicate() as StyleBoxFlat
	hover.bg_color = Color("#f2c94c")
	hover.border_color = Color("#f2c94c")
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", hover)
	btn.add_theme_stylebox_override("focus", hover)
	return btn


func _make_card_reward_button(card: CardData) -> Button:
	var btn := Button.new()
	btn.custom_minimum_size = Vector2(760, 76)
	btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
	var type_color := card.get_type_color().to_html(false)
	btn.text = "  [%s] %s  (%d STA)\n  %s" % [card.type, card.card_name, card.cost, card.description]
	btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	btn.add_theme_font_size_override("font_size", 16)
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.add_theme_color_override("font_color", Color("#f5f0e8"))
	btn.add_theme_color_override("font_hover_color", Color("#141218"))
	btn.add_theme_color_override("font_pressed_color", Color("#141218"))
	btn.add_theme_color_override("font_focus_color", Color("#141218"))

	var style := StyleBoxFlat.new()
	style.bg_color = Color("#23202a")
	style.border_color = card.get_type_color()
	style.border_width_left = 4
	style.border_width_top = 1
	style.border_width_right = 1
	style.border_width_bottom = 1
	style.corner_radius_top_left = 6
	style.corner_radius_top_right = 6
	style.corner_radius_bottom_left = 6
	style.corner_radius_bottom_right = 6
	style.content_margin_left = 14
	style.content_margin_right = 14
	style.content_margin_top = 10
	style.content_margin_bottom = 10
	btn.add_theme_stylebox_override("normal", style)

	var hover := style.duplicate() as StyleBoxFlat
	hover.bg_color = card.get_type_color().lightened(0.15)
	hover.border_color = card.get_type_color().lightened(0.2)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", hover)
	btn.add_theme_stylebox_override("focus", hover)
	return btn


func _style_primary_button(btn: Button) -> void:
	btn.add_theme_font_size_override("font_size", 18)
	btn.add_theme_color_override("font_color", Color("#141218"))
	btn.add_theme_color_override("font_hover_color", Color("#141218"))
	btn.add_theme_color_override("font_pressed_color", Color("#141218"))
	btn.add_theme_color_override("font_focus_color", Color("#141218"))
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#f2c94c")
	style.corner_radius_top_left = 6
	style.corner_radius_top_right = 6
	style.corner_radius_bottom_left = 6
	style.corner_radius_bottom_right = 6
	style.content_margin_left = 18
	style.content_margin_right = 18
	style.content_margin_top = 10
	style.content_margin_bottom = 10
	btn.add_theme_stylebox_override("normal", style)
	var hover := style.duplicate() as StyleBoxFlat
	hover.bg_color = Color("#f7d96a")
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", hover)
	btn.add_theme_stylebox_override("focus", style)
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
