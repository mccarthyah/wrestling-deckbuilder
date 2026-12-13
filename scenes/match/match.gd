extends Control

# --- Match state ---
var enemy_data: EnemyData

# Player combat state
var player_condition: int = 60
var player_max_condition: int = 60
var player_stamina: int = 3
var player_max_stamina: int = 3
var player_block: int = 0
var player_momentum: int = 0
var player_heat: int = 10
var player_vulnerable: int = 0
var player_weak: int = 0
var player_pumped: int = 0
var player_exposed: int = 0
var player_stunned: int = 0

# Enemy combat state
var enemy_condition: int = 50
var enemy_max_condition: int = 50
var enemy_block: int = 0
var enemy_momentum: int = 0
var enemy_vulnerable: int = 0
var enemy_weak: int = 0
var enemy_stunned: int = 0
var enemy_exposed: int = 0
var enemy_downed: int = 0 # turns remaining
var enemy_intent: Dictionary = {}

# Deck state
var draw_pile: Array[CardData] = []
var discard_pile: Array[CardData] = []
var hand: Array[CardData] = []
var exhaust_pile: Array[CardData] = []

# Flow
var turn_number: int = 0
var is_player_turn: bool = false
var match_over: bool = false
var input_locked: bool = false
var rng := RandomNumberGenerator.new()
var _fighting_spirit_used: bool = false

# UI refs
var _player_name_label: Label
var _player_condition_bar: ProgressBar
var _player_condition_text: Label
var _player_block_label: Label
var _player_stamina_label: Label
var _player_momentum_label: Label
var _player_heat_bar: ProgressBar
var _player_heat_text: Label
var _player_status_label: RichTextLabel
var _player_portrait: PanelContainer
var _player_portrait_letter: Label

var _enemy_name_label: Label
var _enemy_condition_bar: ProgressBar
var _enemy_condition_text: Label
var _enemy_block_label: Label
var _enemy_momentum_label: Label
var _enemy_intent_label: RichTextLabel
var _enemy_status_label: RichTextLabel
var _enemy_portrait: PanelContainer
var _enemy_portrait_letter: Label

var _hand_container: HBoxContainer
var _draw_label: Label
var _discard_label: Label
var _end_turn_btn: Button
var _log_label: RichTextLabel
var _announcement_label: Label
var _announcement_panel: PanelContainer
var _turn_label: Label
var _match_title_label: Label

const HAND_SIZE := 5


func _ready() -> void:
	rng.randomize()
	enemy_data = GameState.current_enemy
	if enemy_data == null:
		enemy_data = EnemyData.get_all_enemies()[0]
	_setup_match_state()
	_build_ui()
	_refresh_all()
	_start_match_intro()


func _setup_match_state() -> void:
	var w := GameState.selected_wrestler
	player_max_condition = GameState.max_condition
	player_condition = GameState.current_condition
	player_max_stamina = w.max_stamina + GameState.bonus_max_stamina if w else 3
	player_stamina = player_max_stamina
	player_momentum = GameState.bonus_start_momentum
	player_heat = clampi(10 + GameState.bonus_start_heat, 0, 100)
	player_block = 0
	player_vulnerable = 0
	player_weak = 0
	player_pumped = 0
	player_exposed = 0
	player_stunned = 0

	enemy_max_condition = enemy_data.max_condition
	enemy_condition = enemy_max_condition
	enemy_block = 0
	enemy_momentum = enemy_data.base_momentum
	enemy_vulnerable = 0
	enemy_weak = 0
	enemy_stunned = 0
	enemy_exposed = 0
	enemy_downed = 0
	enemy_intent = {}

	# Build deck
	draw_pile.clear()
	discard_pile.clear()
	hand.clear()
	exhaust_pile.clear()
	for c in GameState.deck:
		draw_pile.append(c.clone_card())
	draw_pile.shuffle()
	turn_number = 0
	match_over = false
	is_player_turn = false


func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.color = Color("#141218")
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	# Ring floor accent
	var ring := ColorRect.new()
	ring.color = Color("#201a24")
	ring.anchor_left = 0.2
	ring.anchor_right = 0.8
	ring.anchor_top = 0.18
	ring.anchor_bottom = 0.62
	ring.offset_left = 0
	ring.offset_right = 0
	ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(ring)

	# Ring ropes
	for i in range(3):
		var rope := ColorRect.new()
		var y := 0.23 + i * 0.09
		rope.anchor_left = 0.2
		rope.anchor_right = 0.8
		rope.anchor_top = y
		rope.anchor_bottom = y
		rope.offset_bottom = 3
		rope.color = Color(0.9, 0.3, 0.3, 0.35) if i == 1 else Color(0.95, 0.95, 0.95, 0.18)
		rope.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(rope)

	# Corner posts
	for pos in [Vector2(0.2, 0.18), Vector2(0.8, 0.18), Vector2(0.2, 0.62), Vector2(0.8, 0.62)]:
		var post := ColorRect.new()
		post.color = Color("#888088")
		post.anchor_left = pos.x
		post.anchor_right = pos.x
		post.anchor_top = pos.y
		post.anchor_bottom = pos.y
		post.offset_left = -5
		post.offset_right = 5
		post.offset_top = -5
		post.offset_bottom = 5
		post.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(post)

	var root := MarginContainer.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_theme_constant_override("margin_left", 20)
	root.add_theme_constant_override("margin_right", 20)
	root.add_theme_constant_override("margin_top", 14)
	root.add_theme_constant_override("margin_bottom", 14)
	add_child(root)

	var root_v := VBoxContainer.new()
	root_v.add_theme_constant_override("separation", 8)
	root.add_child(root_v)

	# Top bar
	var top_bar := HBoxContainer.new()
	top_bar.add_theme_constant_override("separation", 16)
	root_v.add_child(top_bar)

	_match_title_label = Label.new()
	_match_title_label.text = "MATCH"
	_match_title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_match_title_label.add_theme_font_size_override("font_size", 20)
	_match_title_label.add_theme_color_override("font_color", Color("#f2c94c"))
	top_bar.add_child(_match_title_label)

	_turn_label = Label.new()
	_turn_label.text = "Turn 1"
	_turn_label.add_theme_font_size_override("font_size", 18)
	_turn_label.add_theme_color_override("font_color", Color("#f5f0e8"))
	top_bar.add_child(_turn_label)

	_end_turn_btn = Button.new()
	_end_turn_btn.text = "END TURN"
	_end_turn_btn.custom_minimum_size = Vector2(140, 42)
	_style_action_button(_end_turn_btn, Color("#f2c94c"))
	_end_turn_btn.pressed.connect(_on_end_turn_pressed)
	top_bar.add_child(_end_turn_btn)

	# Middle area: player panel | center log | enemy panel
	var middle := HBoxContainer.new()
	middle.size_flags_vertical = Control.SIZE_EXPAND_FILL
	middle.add_theme_constant_override("separation", 12)
	root_v.add_child(middle)

	# Player panel
	var player_panel := _build_combatant_panel(true)
	player_panel.custom_minimum_size = Vector2(300, 0)
	middle.add_child(player_panel)

	# Center area
	var center_v := VBoxContainer.new()
	center_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center_v.size_flags_vertical = Control.SIZE_EXPAND_FILL
	center_v.add_theme_constant_override("separation", 8)
	middle.add_child(center_v)

	# Announcement
	_announcement_panel = PanelContainer.new()
	_announcement_panel.custom_minimum_size = Vector2(0, 70)
	var ann_style := StyleBoxFlat.new()
	ann_style.bg_color = Color(0.1, 0.08, 0.12, 0.7)
	ann_style.corner_radius_top_left = 6
	ann_style.corner_radius_top_right = 6
	ann_style.corner_radius_bottom_left = 6
	ann_style.corner_radius_bottom_right = 6
	ann_style.content_margin_left = 16
	ann_style.content_margin_right = 16
	ann_style.content_margin_top = 10
	ann_style.content_margin_bottom = 10
	_announcement_panel.add_theme_stylebox_override("panel", ann_style)
	center_v.add_child(_announcement_panel)

	var ann_center := CenterContainer.new()
	ann_center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_announcement_panel.add_child(ann_center)

	_announcement_label = Label.new()
	_announcement_label.text = "The bell rings!"
	_announcement_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_announcement_label.add_theme_font_size_override("font_size", 26)
	_announcement_label.add_theme_color_override("font_color", Color("#f5f0e8"))
	ann_center.add_child(_announcement_label)

	# Log
	var log_panel := PanelContainer.new()
	log_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var log_style := StyleBoxFlat.new()
	log_style.bg_color = Color(0.08, 0.07, 0.1, 0.75)
	log_style.border_color = Color("#3a3444")
	log_style.border_width_left = 1
	log_style.border_width_top = 1
	log_style.border_width_right = 1
	log_style.border_width_bottom = 1
	log_style.corner_radius_top_left = 6
	log_style.corner_radius_top_right = 6
	log_style.corner_radius_bottom_left = 6
	log_style.corner_radius_bottom_right = 6
	log_style.content_margin_left = 12
	log_style.content_margin_right = 12
	log_style.content_margin_top = 10
	log_style.content_margin_bottom = 10
	log_panel.add_theme_stylebox_override("panel", log_style)
	center_v.add_child(log_panel)

	_log_label = RichTextLabel.new()
	_log_label.bbcode_enabled = true
	_log_label.fit_content = false
	_log_label.scroll_active = true
	_log_label.scroll_following = true
	_log_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_log_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_log_label.add_theme_font_size_override("normal_font_size", 14)
	_log_label.add_theme_color_override("default_color", Color("#ddd4c8"))
	log_panel.add_child(_log_label)

	# Enemy panel
	var enemy_panel := _build_combatant_panel(false)
	enemy_panel.custom_minimum_size = Vector2(300, 0)
	middle.add_child(enemy_panel)

	# Hand area
	var hand_area := VBoxContainer.new()
	hand_area.add_theme_constant_override("separation", 6)
	root_v.add_child(hand_area)

	var hand_header := HBoxContainer.new()
	hand_header.add_theme_constant_override("separation", 16)
	hand_area.add_child(hand_header)

	var hand_title := Label.new()
	hand_title.text = "YOUR HAND"
	hand_title.add_theme_font_size_override("font_size", 14)
	hand_title.add_theme_color_override("font_color", Color("#c9c0b5"))
	hand_header.add_child(hand_title)

	_draw_label = Label.new()
	_draw_label.text = "Draw: 0"
	_draw_label.add_theme_font_size_override("font_size", 13)
	_draw_label.add_theme_color_override("font_color", Color("#9a948d"))
	hand_header.add_child(_draw_label)

	_discard_label = Label.new()
	_discard_label.text = "Discard: 0"
	_discard_label.add_theme_font_size_override("font_size", 13)
	_discard_label.add_theme_color_override("font_color", Color("#9a948d"))
	hand_header.add_child(_discard_label)

	var hand_hint := Label.new()
	hand_hint.text = "Click a card to play it."
	hand_hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hand_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	hand_hint.add_theme_font_size_override("font_size", 13)
	hand_hint.add_theme_color_override("font_color", Color("#8a857f"))
	hand_header.add_child(hand_hint)

	_hand_container = HBoxContainer.new()
	_hand_container.alignment = BoxContainer.ALIGNMENT_CENTER
	_hand_container.add_theme_constant_override("separation", 10)
	_hand_container.custom_minimum_size = Vector2(0, 210)
	hand_area.add_child(_hand_container)

func _build_combatant_panel(is_player: bool) -> PanelContainer:
	var panel := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#1b1822")
	style.border_color = Color("#5a4a3a") if is_player else Color("#5a3a3a")
	style.border_width_left = 2
	style.border_width_top = 2
	style.border_width_right = 2
	style.border_width_bottom = 2
	style.corner_radius_top_left = 8
	style.corner_radius_top_right = 8
	style.corner_radius_bottom_left = 8
	style.corner_radius_bottom_right = 8
	style.content_margin_left = 14
	style.content_margin_right = 14
	style.content_margin_top = 14
	style.content_margin_bottom = 14
	panel.add_theme_stylebox_override("panel", style)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	panel.add_child(v)

	# Portrait
	var portrait := PanelContainer.new()
	portrait.custom_minimum_size = Vector2(0, 90)
	var pstyle := StyleBoxFlat.new()
	pstyle.bg_color = Color("#3a2a2a")
	pstyle.corner_radius_top_left = 6
	pstyle.corner_radius_top_right = 6
	pstyle.corner_radius_bottom_left = 6
	pstyle.corner_radius_bottom_right = 6
	portrait.add_theme_stylebox_override("panel", pstyle)
	v.add_child(portrait)

	var portrait_center := CenterContainer.new()
	portrait.add_child(portrait_center)
	var portrait_letter := Label.new()
	portrait_letter.text = "?"
	portrait_letter.add_theme_font_size_override("font_size", 40)
	portrait_letter.add_theme_color_override("font_color", Color("#f5f0e8"))
	portrait_center.add_child(portrait_letter)

	var name_label := Label.new()
	name_label.text = "NAME"
	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	name_label.add_theme_font_size_override("font_size", 20)
	name_label.add_theme_color_override("font_color", Color("#f5f0e8"))
	v.add_child(name_label)

	var role_label := Label.new()
	role_label.text = "PLAYER" if is_player else "OPPONENT"
	role_label.add_theme_font_size_override("font_size", 12)
	role_label.add_theme_color_override("font_color", Color("#b8b0a4"))
	v.add_child(role_label)

	# Condition bar
	var cond_title := Label.new()
	cond_title.text = "CONDITION"
	cond_title.add_theme_font_size_override("font_size", 11)
	cond_title.add_theme_color_override("font_color", Color("#c9a0a0"))
	v.add_child(cond_title)

	var cond_bar := ProgressBar.new()
	cond_bar.custom_minimum_size = Vector2(0, 22)
	cond_bar.max_value = 100
	cond_bar.value = 100
	cond_bar.show_percentage = false
	var bg_style := StyleBoxFlat.new()
	bg_style.bg_color = Color("#2a1a1a")
	bg_style.corner_radius_top_left = 4
	bg_style.corner_radius_top_right = 4
	bg_style.corner_radius_bottom_left = 4
	bg_style.corner_radius_bottom_right = 4
	cond_bar.add_theme_stylebox_override("background", bg_style)
	var fill_style := StyleBoxFlat.new()
	fill_style.bg_color = Color("#d95f5f")
	fill_style.corner_radius_top_left = 4
	fill_style.corner_radius_top_right = 4
	fill_style.corner_radius_bottom_left = 4
	fill_style.corner_radius_bottom_right = 4
	cond_bar.add_theme_stylebox_override("fill", fill_style)
	v.add_child(cond_bar)

	var cond_text := Label.new()
	cond_text.text = "0 / 0"
	cond_text.add_theme_font_size_override("font_size", 13)
	cond_text.add_theme_color_override("font_color", Color("#f0d8d8"))
	v.add_child(cond_text)

	var block_label := Label.new()
	block_label.text = "Block: 0"
	block_label.add_theme_font_size_override("font_size", 15)
	block_label.add_theme_color_override("font_color", Color("#8ec8ff"))
	v.add_child(block_label)

	var momentum_label := Label.new()
	momentum_label.text = "Momentum: 0"
	momentum_label.add_theme_font_size_override("font_size", 15)
	momentum_label.add_theme_color_override("font_color", Color("#f2c94c"))
	v.add_child(momentum_label)

	if is_player:
		var stamina_label := Label.new()
		stamina_label.text = "Stamina: 3/3"
		stamina_label.add_theme_font_size_override("font_size", 16)
		stamina_label.add_theme_color_override("font_color", Color("#7fd4ff"))
		v.add_child(stamina_label)

		var heat_title := Label.new()
		heat_title.text = "CROWD HEAT"
		heat_title.add_theme_font_size_override("font_size", 11)
		heat_title.add_theme_color_override("font_color", Color("#d8c08a"))
		v.add_child(heat_title)

		var heat_bar := ProgressBar.new()
		heat_bar.custom_minimum_size = Vector2(0, 16)
		heat_bar.max_value = 100
		heat_bar.value = 10
		heat_bar.show_percentage = false
		var hbg := StyleBoxFlat.new()
		hbg.bg_color = Color("#2a2418")
		hbg.corner_radius_top_left = 4
		hbg.corner_radius_top_right = 4
		hbg.corner_radius_bottom_left = 4
		hbg.corner_radius_bottom_right = 4
		heat_bar.add_theme_stylebox_override("background", hbg)
		var hfill := StyleBoxFlat.new()
		hfill.bg_color = Color("#f2c94c")
		hfill.corner_radius_top_left = 4
		hfill.corner_radius_top_right = 4
		hfill.corner_radius_bottom_left = 4
		hfill.corner_radius_bottom_right = 4
		heat_bar.add_theme_stylebox_override("fill", hfill)
		v.add_child(heat_bar)

		var heat_text := Label.new()
		heat_text.text = "10 / 100"
		heat_text.add_theme_font_size_override("font_size", 12)
		heat_text.add_theme_color_override("font_color", Color("#f0e2b8"))
		v.add_child(heat_text)

		var status_label := RichTextLabel.new()
		status_label.bbcode_enabled = true
		status_label.fit_content = true
		status_label.scroll_active = false
		status_label.custom_minimum_size = Vector2(0, 54)
		status_label.add_theme_font_size_override("normal_font_size", 12)
		status_label.add_theme_color_override("default_color", Color("#ddd4c8"))
		v.add_child(status_label)

		_player_portrait = portrait
		_player_portrait_letter = portrait_letter
		_player_name_label = name_label
		_player_condition_bar = cond_bar
		_player_condition_text = cond_text
		_player_block_label = block_label
		_player_momentum_label = momentum_label
		_player_stamina_label = stamina_label
		_player_heat_bar = heat_bar
		_player_heat_text = heat_text
		_player_status_label = status_label
	else:
		var intent_label := RichTextLabel.new()
		intent_label.bbcode_enabled = true
		intent_label.fit_content = true
		intent_label.scroll_active = false
		intent_label.custom_minimum_size = Vector2(0, 60)
		intent_label.add_theme_font_size_override("normal_font_size", 13)
		intent_label.add_theme_color_override("default_color", Color("#f0d8d8"))
		v.add_child(intent_label)

		var status_label := RichTextLabel.new()
		status_label.bbcode_enabled = true
		status_label.fit_content = true
		status_label.scroll_active = false
		status_label.custom_minimum_size = Vector2(0, 54)
		status_label.add_theme_font_size_override("normal_font_size", 12)
		status_label.add_theme_color_override("default_color", Color("#ddd4c8"))
		v.add_child(status_label)

		_enemy_portrait = portrait
		_enemy_portrait_letter = portrait_letter
		_enemy_name_label = name_label
		_enemy_condition_bar = cond_bar
		_enemy_condition_text = cond_text
		_enemy_block_label = block_label
		_enemy_momentum_label = momentum_label
		_enemy_intent_label = intent_label
		_enemy_status_label = status_label

	return panel


func _style_action_button(btn: Button, accent: Color) -> void:
	btn.add_theme_font_size_override("font_size", 16)
	btn.add_theme_color_override("font_color", Color("#141218"))
	btn.add_theme_color_override("font_hover_color", Color("#141218"))
	btn.add_theme_color_override("font_pressed_color", Color("#141218"))
	btn.add_theme_color_override("font_focus_color", Color("#141218"))
	btn.add_theme_color_override("font_disabled_color", Color("#777"))
	var style := StyleBoxFlat.new()
	style.bg_color = accent
	style.corner_radius_top_left = 5
	style.corner_radius_top_right = 5
	style.corner_radius_bottom_left = 5
	style.corner_radius_bottom_right = 5
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 8
	style.content_margin_bottom = 8
	btn.add_theme_stylebox_override("normal", style)
	var hover := style.duplicate() as StyleBoxFlat
	hover.bg_color = accent.lightened(0.15)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", hover)
	btn.add_theme_stylebox_override("focus", style)
	var disabled := style.duplicate() as StyleBoxFlat
	disabled.bg_color = Color("#555055")
	btn.add_theme_stylebox_override("disabled", disabled)
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

func _refresh_all() -> void:
	var w := GameState.selected_wrestler
	_match_title_label.text = "%s  vs  %s" % [w.display_name if w else "You", enemy_data.display_name]
	_turn_label.text = "Turn %d" % maxi(1, turn_number)

	# Player
	_player_name_label.text = w.display_name if w else "Player"
	_player_portrait_letter.text = w.display_name.left(1) if w else "P"
	var pstyle := _player_portrait.get_theme_stylebox("panel").duplicate() as StyleBoxFlat
	pstyle.bg_color = w.portrait_color if w else Color("#444")
	pstyle.border_color = w.color if w else Color("#888")
	pstyle.border_width_left = 2
	pstyle.border_width_top = 2
	pstyle.border_width_right = 2
	pstyle.border_width_bottom = 2
	_player_portrait.add_theme_stylebox_override("panel", pstyle)
	_player_portrait_letter.add_theme_color_override("font_color", (w.color if w else Color.WHITE).lightened(0.3))

	_player_condition_bar.max_value = player_max_condition
	_player_condition_bar.value = player_condition
	_player_condition_text.text = "%d / %d" % [player_condition, player_max_condition]
	_player_block_label.text = "Block: %d" % player_block
	_player_momentum_label.text = "Momentum: %d / 10" % player_momentum
	_player_stamina_label.text = "Stamina: %d / %d" % [player_stamina, player_max_stamina]
	_player_heat_bar.value = player_heat
	_player_heat_text.text = "%d / 100" % player_heat
	_player_status_label.text = _format_statuses(player_vulnerable, player_weak, 0, player_exposed, player_stunned, player_pumped, false)

	# Enemy
	_enemy_name_label.text = enemy_data.display_name
	_enemy_portrait_letter.text = enemy_data.display_name.left(1)
	var estyle := _enemy_portrait.get_theme_stylebox("panel").duplicate() as StyleBoxFlat
	estyle.bg_color = enemy_data.portrait_color
	estyle.border_color = enemy_data.color
	estyle.border_width_left = 2
	estyle.border_width_top = 2
	estyle.border_width_right = 2
	estyle.border_width_bottom = 2
	_enemy_portrait.add_theme_stylebox_override("panel", estyle)
	_enemy_portrait_letter.add_theme_color_override("font_color", enemy_data.color.lightened(0.3))

	_enemy_condition_bar.max_value = enemy_max_condition
	_enemy_condition_bar.value = enemy_condition
	_enemy_condition_text.text = "%d / %d" % [enemy_condition, enemy_max_condition]
	_enemy_block_label.text = "Block: %d" % enemy_block
	_enemy_momentum_label.text = "Momentum: %d" % enemy_momentum
	_enemy_status_label.text = _format_statuses(enemy_vulnerable, enemy_weak, enemy_downed, enemy_exposed, enemy_stunned, 0, true)
	_enemy_intent_label.text = _format_intent(enemy_intent)

	_draw_label.text = "Draw: %d" % draw_pile.size()
	_discard_label.text = "Discard: %d" % discard_pile.size()
	_end_turn_btn.disabled = (not is_player_turn) or input_locked or match_over

	_refresh_hand()


func _format_statuses(vulnerable: int, weak: int, downed: int, exposed: int, stunned: int, pumped: int, is_enemy: bool) -> String:
	var parts: Array[String] = []
	if downed > 0:
		parts.append("[color=#ffcc66]DOWNED[/color]")
	if vulnerable > 0:
		parts.append("[color=#ff9999]Vulnerable %d[/color]" % vulnerable)
	if weak > 0:
		parts.append("[color=#c9b0ff]Weak %d[/color]" % weak)
	if exposed > 0:
		parts.append("[color=#ffd38a]Exposed %d[/color]" % exposed)
	if stunned > 0:
		parts.append("[color=#9ad1ff]Stunned %d[/color]" % stunned)
	if pumped > 0:
		parts.append("[color=#ffb36a]Pumped %d[/color]" % pumped)
	if parts.is_empty():
		return "[color=#7a7672]No status effects[/color]"
	return " ".join(parts)


func _format_intent(intent: Dictionary) -> String:
	if intent.is_empty():
		return "[color=#9a948d]Intent: ...[/color]"
	var name := str(intent.get("name", "Unknown"))
	var type := str(intent.get("type", ""))
	var dmg := int(intent.get("damage", 0))
	var is_pin := bool(intent.get("is_pin", false))
	var is_finisher := bool(intent.get("is_finisher", false))
	var block := int(intent.get("block", 0))
	var text := "[b]INTENT:[/b] [color=#f2c94c]%s[/color]" % name
	if is_finisher:
		text += " [color=#ff6b9d](FINISHER)[/color]"
	if is_pin:
		text += "\n[color=#ff9999]Going for a PIN![/color]"
	elif dmg > 0:
		# rough telegraph (account for weak/vulnerable roughly not needed, just base)
		text += "\n[color=#ffaaaa]~%d damage[/color]" % dmg
	if block > 0:
		text += "\n[color=#8ec8ff]+%d block[/color]" % block
	if type != "":
		text += "\n[color=#aaa]%s[/color]" % type
	return text


func _refresh_hand() -> void:
	for child in _hand_container.get_children():
		child.queue_free()

	for i in range(hand.size()):
		var card := hand[i]
		var card_ui := _create_card_ui(card, i)
		_hand_container.add_child(card_ui)


func _create_card_ui(card: CardData, index: int) -> Control:
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(170, 200)
	panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	panel.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	var playable := is_player_turn and not input_locked and not match_over and _can_play_card(card)
	var style := StyleBoxFlat.new()
	style.corner_radius_top_left = 8
	style.corner_radius_top_right = 8
	style.corner_radius_bottom_left = 8
	style.corner_radius_bottom_right = 8
	style.content_margin_left = 10
	style.content_margin_right = 10
	style.content_margin_top = 10
	style.content_margin_bottom = 10
	style.border_width_left = 2
	style.border_width_top = 2
	style.border_width_right = 2
	style.border_width_bottom = 2
	var type_color := card.get_type_color()
	style.border_color = type_color if playable else Color("#555055")
	style.bg_color = Color("#25202c") if playable else Color("#1d1b20")
	panel.add_theme_stylebox_override("panel", style)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(v)

	# Top row: cost + type
	var top := HBoxContainer.new()
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(top)

	var cost_badge := Label.new()
	cost_badge.text = str(card.cost)
	cost_badge.custom_minimum_size = Vector2(28, 28)
	cost_badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cost_badge.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	cost_badge.add_theme_font_size_override("font_size", 16)
	cost_badge.add_theme_color_override("font_color", Color("#7fd4ff") if playable else Color("#777"))
	cost_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(cost_badge)

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(spacer)

	var type_label := Label.new()
	type_label.text = card.type.to_upper()
	type_label.add_theme_font_size_override("font_size", 10)
	type_label.add_theme_color_override("font_color", type_color if playable else Color("#777"))
	type_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(type_label)

	var name_label := Label.new()
	name_label.text = card.card_name
	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	name_label.add_theme_font_size_override("font_size", 15)
	name_label.add_theme_color_override("font_color", Color("#f5f0e8") if playable else Color("#888"))
	name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(name_label)

	var divider := HSeparator.new()
	divider.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(divider)

	var desc := Label.new()
	desc.text = card.description
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	desc.add_theme_font_size_override("font_size", 11)
	desc.add_theme_color_override("font_color", Color("#d8d0c4") if playable else Color("#777"))
	desc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(desc)

	if card.flavor_text != "":
		var flavor := Label.new()
		flavor.text = card.flavor_text
		flavor.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		flavor.add_theme_font_size_override("font_size", 9)
		flavor.add_theme_color_override("font_color", Color("#8a857f"))
		flavor.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(flavor)

	# Click handling
	panel.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton:
			var mb := event as InputEventMouseButton
			if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
				_on_card_clicked(index)
	)

	# Hover feedback
	panel.mouse_entered.connect(func():
		if playable:
			var s := panel.get_theme_stylebox("panel").duplicate() as StyleBoxFlat
			s.bg_color = Color("#342c3e")
			s.border_color = type_color.lightened(0.2)
			panel.add_theme_stylebox_override("panel", s)
	)
	panel.mouse_exited.connect(func():
		panel.add_theme_stylebox_override("panel", style)
	)

	return panel

# -------------------------
# Logging / announcements
# -------------------------

func _log(msg: String) -> void:
	_log_label.append_text(msg + "\n")
	# keep the log from growing forever
	var line_count := _log_label.get_line_count()
	if line_count > 80:
		# crude trim: rebuild is not worth it; just let it scroll
		pass


func _announce(text: String, color: Color = Color("#f5f0e8")) -> void:
	_announcement_label.text = text
	_announcement_label.add_theme_color_override("font_color", color)


# -------------------------
# Turn / flow
# -------------------------

func _start_match_intro() -> void:
	input_locked = true
	_announce("DING DING DING!", Color("#f2c94c"))
	_log("[b]The bell rings![/b] %s vs %s" % [GameState.selected_wrestler.display_name, enemy_data.display_name])
	_log("[color=#aaa]\"%s\"[/color]" % enemy_data.taunt_line)
	await get_tree().create_timer(0.8).timeout
	turn_number = 1
	_start_player_turn()


func _start_player_turn() -> void:
	if match_over:
		return
	is_player_turn = true
	input_locked = false
	player_block = 0
	player_stamina = player_max_stamina
	if player_stunned > 0:
		player_stamina = maxi(0, player_stamina - 1)
		player_stunned -= 1
		_log("[color=#9ad1ff]You are stunned! -1 Stamina this turn.[/color]")

	# Downed enemy gets up at start of player turn (they had their window)
	if enemy_downed > 0:
		enemy_downed -= 1
		if enemy_downed <= 0:
			_log("[color=#aaa]%s gets back to their feet.[/color]" % enemy_data.display_name)

	# Draw hand
	_draw_cards(HAND_SIZE)

	# Pick enemy intent for this turn
	enemy_intent = _choose_enemy_intent()

	_announce("Your move.", Color("#f5f0e8"))
	_log("[b]— Turn %d —[/b] You have %d stamina." % [turn_number, player_stamina])
	_refresh_all()


func _end_player_turn() -> void:
	if not is_player_turn or match_over or input_locked:
		return
	is_player_turn = false
	input_locked = true
	_announce("Opponent's turn...", Color("#e8a0a0"))
	_discard_hand()
	_tick_player_end_of_turn()
	_refresh_all()
	await get_tree().create_timer(0.5).timeout
	await _do_enemy_turn()
	if match_over:
		return
	turn_number += 1
	_start_player_turn()


func _on_end_turn_pressed() -> void:
	if is_player_turn and not input_locked and not match_over:
		_end_player_turn()


func _tick_player_end_of_turn() -> void:
	if player_vulnerable > 0:
		player_vulnerable -= 1
	if player_weak > 0:
		player_weak -= 1
	if player_pumped > 0:
		player_pumped -= 1
	if player_exposed > 0:
		player_exposed -= 1


func _tick_enemy_end_of_turn() -> void:
	# enemy block persists? no, reset at start of their action like player
	if enemy_vulnerable > 0:
		enemy_vulnerable -= 1
	if enemy_weak > 0:
		enemy_weak -= 1
	if enemy_exposed > 0:
		enemy_exposed -= 1
	# stunned is consumed when they try to act
	# downed is decremented at start of player turn


# -------------------------
# Deck / hand
# -------------------------

func _draw_cards(count: int) -> void:
	for i in range(count):
		_draw_one_card()


func _draw_one_card() -> void:
	if draw_pile.is_empty():
		if discard_pile.is_empty():
			return
		# reshuffle
		draw_pile = discard_pile.duplicate()
		discard_pile.clear()
		draw_pile.shuffle()
		_log("[color=#aaa]You reshuffle your discard pile.[/color]")
	if draw_pile.is_empty():
		return
	var card: CardData = draw_pile.pop_back()
	hand.append(card)


func _discard_hand() -> void:
	while not hand.is_empty():
		var c: CardData = hand.pop_back()
		discard_pile.append(c)


func _discard_card_from_hand(index: int) -> CardData:
	if index < 0 or index >= hand.size():
		return null
	var c: CardData = hand[index]
	hand.remove_at(index)
	return c


# -------------------------
# Card play
# -------------------------

func _can_play_card(card: CardData) -> bool:
	if card.cost > player_stamina:
		return false
	if card.is_finisher and player_momentum < card.finisher_threshold:
		return false
	return true


func _on_card_clicked(index: int) -> void:
	if not is_player_turn or input_locked or match_over:
		return
	if index < 0 or index >= hand.size():
		return
	var card := hand[index]
	if not _can_play_card(card):
		if card.is_finisher and player_momentum < card.finisher_threshold:
			_announce("Need %d Momentum!" % card.finisher_threshold, Color("#ff9999"))
			_log("[color=#ff9999]Not enough Momentum for %s (need %d).[/color]" % [card.card_name, card.finisher_threshold])
		else:
			_announce("Not enough stamina!", Color("#ff9999"))
		return
	_play_card(index)


func _play_card(index: int) -> void:
	var card := _discard_card_from_hand(index)
	if card == null:
		return

	input_locked = true
	player_stamina -= card.cost

	_announce(card.card_name + "!", card.get_type_color())
	_log("[b][color=#%s]%s[/color][/b] — %s" % [card.get_type_color().to_html(false), card.card_name, card.description])

	# Resolve
	await _resolve_player_card(card)

	# Move card to discard or exhaust
	if card.exhaust:
		exhaust_pile.append(card)
		_log("[color=#aaa]%s is exhausted.[/color]" % card.card_name)
	else:
		discard_pile.append(card)

	# Win/loss checks
	if match_over:
		return
	if _check_match_end():
		return

	_refresh_all()
	input_locked = false

	if hand.is_empty():
		_log("[color=#aaa]Hand empty.[/color]")


func _resolve_player_card(card: CardData) -> void:
	# Self effects
	if card.block > 0:
		var blk := card.block + _heat_block_bonus(card)
		player_block += blk
		_log("You gain [color=#8ec8ff]%d Block[/color]." % blk)

	if card.heal > 0:
		var before := player_condition
		player_condition = mini(player_max_condition, player_condition + card.heal)
		_log("You recover [color=#8bcb6e]%d condition[/color]." % (player_condition - before))

	if card.stamina_gain > 0:
		player_stamina += card.stamina_gain
		_log("You gain [color=#7fd4ff]+%d Stamina[/color]." % card.stamina_gain)

	if card.draw_cards > 0:
		_draw_cards(card.draw_cards)
		_log("You draw [color=#9ad1ff]%d card(s)[/color]." % card.draw_cards)

	if card.momentum_gain > 0:
		var mg := card.momentum_gain
		if player_pumped > 0:
			mg += 1
		if card.bonus_momentum_if_high_heat > 0 and player_heat >= 60:
			mg += card.bonus_momentum_if_high_heat
		if card.crowd_bonus_momentum > 0 and player_heat >= maxi(50, card.crowd_threshold_heat):
			mg += card.crowd_bonus_momentum
		_gain_player_momentum(mg)

	if card.heat_gain > 0:
		_gain_player_heat(card.heat_gain)

	if card.heat_loss > 0:
		_lose_player_heat(card.heat_loss)

	if card.apply_pumped > 0:
		player_pumped += card.apply_pumped
		_log("You feel [color=#ffb36a]Pumped[/color] (+momentum on attacks) for %d turns." % card.apply_pumped)

	# Attack / debuff on enemy
	if card.is_pin:
		await _attempt_pin(true)
		return

	var damage := _calculate_player_damage(card)
	if damage > 0:
		var dealt := _deal_damage_to_enemy(damage)
		GameState.total_damage_dealt += dealt
		await get_tree().create_timer(0.15).timeout

	# Apply statuses to enemy
	if card.apply_vulnerable > 0:
		enemy_vulnerable += card.apply_vulnerable
		_log("%s is [color=#ff9999]Vulnerable[/color] for %d." % [enemy_data.display_name, card.apply_vulnerable])

	if card.apply_weak > 0:
		enemy_weak += card.apply_weak
		_log("%s is [color=#c9b0ff]Weakened[/color] for %d." % [enemy_data.display_name, card.apply_weak])

	if card.apply_exposed > 0:
		enemy_exposed += card.apply_exposed
		_log("%s is [color=#ffd38a]Exposed[/color] (%d) — easier to pin!" % [enemy_data.display_name, enemy_exposed])

	if card.apply_stunned > 0:
		enemy_stunned += card.apply_stunned
		_log("%s is [color=#9ad1ff]Stunned[/color] for %d turn(s)!" % [enemy_data.display_name, card.apply_stunned])

	if card.apply_downed:
		enemy_downed = 1
		_log("[color=#ffcc66]%s is DOWNED![/color] Now's your chance!" % enemy_data.display_name)
		_announce("DOWNED!", Color("#ffcc66"))
		_gain_player_heat(5)
		await get_tree().create_timer(0.3).timeout

	# Finisher spends momentum
	if card.is_finisher:
		player_momentum = 0
		_log("[color=#ff6b9d]Momentum spent![/color]")

	# Self-damage
	if card.self_damage > 0:
		_apply_damage_to_player(card.self_damage, true)
		_log("You take [color=#ff9999]%d recoil damage[/color]." % card.self_damage)

	if card.self_vulnerable > 0:
		player_vulnerable += card.self_vulnerable

	if card.self_exposed > 0:
		player_exposed += card.self_exposed


func _heat_block_bonus(card: CardData) -> int:
	var bonus := 0
	if card.crowd_bonus_block > 0 and player_heat >= maxi(50, card.crowd_threshold_heat):
		bonus += card.crowd_bonus_block
	# generic: high heat gives a small defensive edge on psychology/reversal
	if player_heat >= 70 and (card.type == "Reversal" or card.type == "Psychology"):
		bonus += 1
	return bonus


func _calculate_player_damage(card: CardData) -> int:
	var dmg := card.damage
	if dmg <= 0 and card.submission_damage <= 0:
		return 0

	# Submission bonus
	if card.submission_damage > 0:
		if enemy_vulnerable > 0 or enemy_downed > 0 or enemy_exposed > 0:
			dmg += card.submission_damage
			_log("[color=#8bcb6e]Submission bonus! +%d damage.[/color]" % card.submission_damage)

	# Conditional bonuses
	if card.bonus_damage_if_downed > 0 and enemy_downed > 0:
		dmg += card.bonus_damage_if_downed
		_log("[color=#ffcc66]Bonus damage on downed target! +%d[/color]" % card.bonus_damage_if_downed)
	if card.bonus_damage_if_vulnerable > 0 and enemy_vulnerable > 0:
		dmg += card.bonus_damage_if_vulnerable
		_log("[color=#ff9999]Bonus damage on vulnerable target! +%d[/color]" % card.bonus_damage_if_vulnerable)
	if card.crowd_bonus_damage > 0 and player_heat >= maxi(50, card.crowd_threshold_heat):
		dmg += card.crowd_bonus_damage
		_log("[color=#ffd36a]Crowd bonus! +%d damage.[/color]" % card.crowd_bonus_damage)

	# Heat general bonus
	if player_heat >= 80 and dmg > 0:
		dmg += 2
	elif player_heat >= 50 and dmg > 0:
		dmg += 1

	# Weak player deals less
	if player_weak > 0:
		dmg = int(ceil(float(dmg) * 0.75))

	# Vulnerable enemy takes more
	if enemy_vulnerable > 0:
		dmg = int(ceil(float(dmg) * 1.5))

	# Pumped gives a small bump to attack damage
	if player_pumped > 0 and dmg > 0:
		dmg += 1

	return maxi(0, dmg)


func _deal_damage_to_enemy(amount: int) -> int:
	if amount <= 0:
		return 0
	var actual := amount
	if enemy_block > 0:
		var blocked := mini(enemy_block, actual)
		enemy_block -= blocked
		actual -= blocked
		_log("%s blocks [color=#8ec8ff]%d[/color]." % [enemy_data.display_name, blocked])
	if actual > 0:
		enemy_condition = maxi(0, enemy_condition - actual)
		_log("%s takes [color=#ff9999]%d damage[/color]. (Condition: %d/%d)" % [enemy_data.display_name, actual, enemy_condition, enemy_max_condition])
		# Big hits build heat
		if actual >= 10:
			_gain_player_heat(5)
	else:
		_log("%s blocked it all!" % enemy_data.display_name)
	return actual


func _apply_damage_to_player(amount: int, ignore_block: bool = false) -> int:
	var actual := amount
	if not ignore_block and player_block > 0:
		var blocked := mini(player_block, actual)
		player_block -= blocked
		actual -= blocked
		_log("You block [color=#8ec8ff]%d[/color]." % blocked)
	if actual > 0:
		player_condition = maxi(0, player_condition - actual)
		_log("You take [color=#ff9999]%d damage[/color]. (Condition: %d/%d)" % [actual, player_condition, player_max_condition])
		_maybe_trigger_fighting_spirit()
	return actual


func _maybe_trigger_fighting_spirit() -> void:
	if _fighting_spirit_used or match_over:
		return
	if player_max_condition <= 0:
		return
	if float(player_condition) / float(player_max_condition) <= 0.25 and player_condition > 0:
		_fighting_spirit_used = true
		player_momentum = clampi(player_momentum + 2, 0, 10)
		player_heat = clampi(player_heat + 15, 0, 100)
		_log("[b][color=#ffd36a]FIGHTING SPIRIT![/color][/b] The crowd senses a comeback! +2 Momentum, +15 Heat.")
		_announce("FIGHTING SPIRIT!", Color("#ffd36a"))


func _gain_player_momentum(amount: int) -> void:
	if amount <= 0:
		return
	var before := player_momentum
	player_momentum = clampi(player_momentum + amount, 0, 10)
	var gained := player_momentum - before
	if gained > 0:
		_log("You gain [color=#f2c94c]+%d Momentum[/color] (%d/10)." % [gained, player_momentum])
		if player_momentum >= 7 and before < 7:
			_announce("FINISHER READY!", Color("#ff6b9d"))
			_log("[b][color=#ff6b9d]FINISHER READY![/color][/b]")


func _gain_player_heat(amount: int) -> void:
	if amount <= 0:
		return
	var before := player_heat
	player_heat = clampi(player_heat + amount, 0, 100)
	var gained := player_heat - before
	if gained > 0:
		_log("Crowd Heat [color=#ffd36a]+%d[/color] (%d/100)." % [gained, player_heat])


func _lose_player_heat(amount: int) -> void:
	if amount <= 0:
		return
	var before := player_heat
	player_heat = clampi(player_heat - amount, 0, 100)
	var lost := before - player_heat
	if lost > 0:
		_log("Crowd Heat [color=#aaa]-%d[/color] (%d/100). The crowd boos." % [lost, player_heat])

# -------------------------
# Pin logic
# -------------------------

func _attempt_pin(is_player: bool) -> void:
	if is_player:
		await _attempt_pin_on_enemy()
	else:
		await _attempt_pin_on_player()


func _calc_pin_chance_on_enemy() -> int:
	var chance := 15
	# Missing condition
	var missing_pct := 0.0
	if enemy_max_condition > 0:
		missing_pct = float(enemy_max_condition - enemy_condition) / float(enemy_max_condition)
	chance += int(missing_pct * 35.0)

	# Downed / exposed
	if enemy_downed > 0:
		chance += 25
	chance += enemy_exposed * 8
	if enemy_vulnerable > 0:
		chance += 8
	if enemy_stunned > 0:
		chance += 5

	# Player momentum and heat
	chance += player_momentum * 3
	chance += int(player_heat / 10.0)

	# Enemy resilience (slightly harder when healthy)
	if enemy_condition > enemy_max_condition * 0.7:
		chance -= 10

	return clampi(chance, 5, 95)


func _attempt_pin_on_enemy() -> void:
	var chance := _calc_pin_chance_on_enemy()
	_announce("GOING FOR THE PIN!", Color("#f2c94c"))
	_log("[b]You go for the cover![/b] Pin chance: [color=#f2c94c]%d%%[/color]" % chance)
	await get_tree().create_timer(0.5).timeout

	# Drama beats
	_log("[color=#fff]1...[/color]")
	await get_tree().create_timer(0.45).timeout
	_refresh_all()

	var roll := rng.randi_range(1, 100)
	# Near fall window: if close, build drama
	if roll <= chance:
		# Success? Maybe tease a near fall at high rolls
		if roll > chance - 10 and chance < 90:
			_log("[color=#fff]2...[/color]")
			_announce("TWO!", Color("#ffcc66"))
			await get_tree().create_timer(0.55).timeout
			_log("[b][color=#8bcb6e]THREE![/color][/b]")
			_announce("THREE! PINFALL!", Color("#8bcb6e"))
			await get_tree().create_timer(0.4).timeout
			_win_match(true)
			return
		else:
			_log("[color=#fff]2...[/color]")
			await get_tree().create_timer(0.35).timeout
			_log("[b][color=#8bcb6e]THREE![/color][/b]")
			_announce("THREE! PINFALL!", Color("#8bcb6e"))
			await get_tree().create_timer(0.4).timeout
			_win_match(true)
			return
	else:
		# Kick out
		_log("[color=#fff]2...[/color]")
		_announce("TWO!", Color("#ffcc66"))
		await get_tree().create_timer(0.6).timeout
		_log("[b][color=#ff9999]KICK OUT![/color][/b] %s kicks out at two!" % enemy_data.display_name)
		_announce("KICK OUT!", Color("#ff9999"))
		_gain_player_heat(10)
		enemy_downed = 0
		enemy_exposed += 1
		enemy_momentum = mini(10, enemy_momentum + 1)
		_log("[color=#aaa]The near fall fires up the crowd! (+10 Heat) %s is Exposed.[/color]" % enemy_data.display_name)
		await get_tree().create_timer(0.5).timeout


func _calc_pin_chance_on_player() -> int:
	var chance := 12
	var missing_pct := 0.0
	if player_max_condition > 0:
		missing_pct = float(player_max_condition - player_condition) / float(player_max_condition)
	chance += int(missing_pct * 35.0)
	chance += player_exposed * 8
	if player_vulnerable > 0:
		chance += 8
	if player_stunned > 0:
		chance += 5
	chance += enemy_momentum * 3
	# Player has slight "fighting spirit" resistance
	if player_heat >= 60:
		chance -= 5
	if player_condition > player_max_condition * 0.7:
		chance -= 10
	return clampi(chance, 5, 95)


func _attempt_pin_on_player() -> void:
	var chance := _calc_pin_chance_on_player()
	_announce("%s goes for the pin!" % enemy_data.display_name, Color("#ff9999"))
	_log("[b]%s goes for the cover![/b] Pin chance: [color=#ff9999]%d%%[/color]" % [enemy_data.display_name, chance])
	await get_tree().create_timer(0.5).timeout

	_log("[color=#fff]1...[/color]")
	await get_tree().create_timer(0.45).timeout

	var roll := rng.randi_range(1, 100)
	if roll <= chance:
		_log("[color=#fff]2...[/color]")
		_announce("TWO!", Color("#ffcc66"))
		await get_tree().create_timer(0.55).timeout
		_log("[b][color=#ff5555]THREE![/color][/b] You've been pinned!")
		_announce("PINNED!", Color("#ff5555"))
		await get_tree().create_timer(0.5).timeout
		_lose_match()
		return
	else:
		_log("[color=#fff]2...[/color]")
		_announce("TWO!", Color("#ffcc66"))
		await get_tree().create_timer(0.6).timeout
		_log("[b][color=#8bcb6e]YOU KICK OUT![/color][/b]")
		_announce("KICK OUT!", Color("#8bcb6e"))
		_gain_player_heat(12)
		_gain_player_momentum(1)
		player_exposed = maxi(0, player_exposed - 1)
		_log("[color=#aaa]The crowd explodes! +12 Heat, +1 Momentum.[/color]")
		await get_tree().create_timer(0.5).timeout

# -------------------------
# Enemy AI / turn
# -------------------------

func _choose_enemy_intent() -> Dictionary:
	var candidates: Array[Dictionary] = []
	for m in enemy_data.moves:
		candidates.append(m)

	if candidates.is_empty():
		return {"name": "Catch Breath", "type": "Reversal", "damage": 0, "block": 5, "momentum_gain": 0, "weight": 10}

	# Filter finisher if not enough momentum
	var usable: Array[Dictionary] = []
	for m in candidates:
		if bool(m.get("is_finisher", false)):
			if enemy_momentum >= int(m.get("finisher_threshold", 6)):
				usable.append(m)
		else:
			usable.append(m)
	if usable.is_empty():
		usable = candidates

	# Situational weighting
	var best: Dictionary = usable[0]
	var best_score := -999999.0
	for m in usable:
		var score := float(int(m.get("weight", 10)))
		var is_pin := bool(m.get("is_pin", false))
		var is_finisher := bool(m.get("is_finisher", false))
		var dmg := int(m.get("damage", 0))
		var block := int(m.get("block", 0))

		# Pin logic
		if is_pin:
			var pin_chance := _calc_pin_chance_on_player()
			score += (pin_chance - 20) * 0.8
			if player_condition <= player_max_condition * 0.35:
				score += 30
			if player_exposed > 0:
				score += player_exposed * 10
			if player_vulnerable > 0:
				score += 12
			# Don't pin too early
			if player_condition > player_max_condition * 0.75 and player_exposed <= 0:
				score -= 25

		# Finisher logic
		if is_finisher:
			score += 25
			if player_block > 8:
				score -= 10

		# Damage preference when aggressive
		if enemy_data.ai_style == "aggressive" or enemy_data.ai_style == "powerhouse":
			score += dmg * 0.6
		elif enemy_data.ai_style == "technical":
			score += dmg * 0.3
			if int(m.get("apply_weak", 0)) > 0:
				score += 10
			if int(m.get("submission_damage", 0)) > 0 and (player_vulnerable > 0 or player_exposed > 0):
				score += 15
		elif enemy_data.ai_style == "aerial":
			score += dmg * 0.4
			if int(m.get("momentum_gain", 0)) > 0:
				score += int(m.get("momentum_gain", 0)) * 4
		elif enemy_data.ai_style == "dirty":
			score += dmg * 0.4
			if m.get("type", "") == "Dirty":
				score += 8
			if int(m.get("apply_vulnerable", 0)) > 0 or int(m.get("apply_stunned", 0)) > 0:
				score += 8

		# Block when low
		if block > 0 and enemy_condition < enemy_max_condition * 0.35:
			score += 15
		elif block > 0 and dmg == 0:
			score -= 5

		# Small randomness
		score += rng.randf_range(0.0, 8.0)

		if score > best_score:
			best_score = score
			best = m

	return best


func _do_enemy_turn() -> void:
	if match_over:
		return

	enemy_block = 0

	# Stunned?
	if enemy_stunned > 0:
		enemy_stunned -= 1
		_log("[color=#9ad1ff]%s is stunned and loses their turn![/color]" % enemy_data.display_name)
		_announce("%s is stunned!" % enemy_data.display_name, Color("#9ad1ff"))
		_tick_enemy_end_of_turn()
		_refresh_all()
		await get_tree().create_timer(0.6).timeout
		return

	var move := enemy_intent
	if move.is_empty():
		move = _choose_enemy_intent()

	var move_name := str(move.get("name", "Attack"))
	var move_type := str(move.get("type", "Strike"))
	_announce("%s: %s!" % [enemy_data.display_name, move_name], enemy_data.color)
	_log("[b][color=#%s]%s uses %s![/color][/b]" % [enemy_data.color.to_html(false), enemy_data.display_name, move_name])

	var flavor := str(move.get("flavor", ""))
	if flavor != "":
		_log("[color=#aaa]%s[/color]" % flavor)

	await get_tree().create_timer(0.4).timeout

	# Pin?
	if bool(move.get("is_pin", false)):
		await _attempt_pin_on_player()
		_tick_enemy_end_of_turn()
		_refresh_all()
		return

	# Enemy block
	var blk := int(move.get("block", 0))
	if blk > 0:
		enemy_block += blk
		_log("%s gains [color=#8ec8ff]%d Block[/color]." % [enemy_data.display_name, blk])

	# Enemy heal
	var heal := int(move.get("heal", 0))
	if heal > 0:
		var before := enemy_condition
		enemy_condition = mini(enemy_max_condition, enemy_condition + heal)
		_log("%s recovers [color=#8bcb6e]%d condition[/color]." % [enemy_data.display_name, enemy_condition - before])

	# Damage to player
	var dmg := int(move.get("damage", 0))
	dmg = _calculate_enemy_damage(move, dmg)
	if dmg > 0:
		_apply_damage_to_player(dmg)
		await get_tree().create_timer(0.2).timeout

	# Status effects on player
	var ap_vuln := int(move.get("apply_vulnerable", 0))
	if ap_vuln > 0:
		player_vulnerable += ap_vuln
		_log("You are [color=#ff9999]Vulnerable[/color] for %d." % ap_vuln)
	var ap_weak := int(move.get("apply_weak", 0))
	if ap_weak > 0:
		player_weak += ap_weak
		_log("You are [color=#c9b0ff]Weakened[/color] for %d." % ap_weak)
	var ap_stun := int(move.get("apply_stunned", 0))
	if ap_stun > 0:
		player_stunned += ap_stun
		_log("You are [color=#9ad1ff]Stunned[/color]!" )
	var ap_exposed := int(move.get("apply_exposed", 0))
	if ap_exposed > 0:
		player_exposed += ap_exposed
		_log("You are [color=#ffd38a]Exposed[/color] (%d)." % player_exposed)
	if bool(move.get("apply_downed", false)):
		# Player downed isn't a full state in the same way, but we treat as exposed+vulnerable
		player_exposed += 1
		player_vulnerable = maxi(player_vulnerable, 1)
		_log("[color=#ffcc66]You're knocked down![/color]")
		_announce("KNOCKED DOWN!", Color("#ffcc66"))

	# Enemy momentum gain
	var mg := int(move.get("momentum_gain", 0))
	if mg > 0:
		enemy_momentum = clampi(enemy_momentum + mg, 0, 10)

	# Heat effect (some enemy moves shift crowd heat - dirty moves lose heat which is bad for player? No, heat is player's crowd heat.)
	var heat_delta := int(move.get("heat_gain", 0))
	if heat_delta > 0:
		# Enemy working crowd - gives them momentum vibe but we model as small player heat loss
		player_heat = clampi(player_heat - 3, 0, 100)
	elif heat_delta < 0:
		# Dirty move - crowd boos, player heat drops a bit
		_lose_player_heat(absi(heat_delta) / 2)

	# Finisher spends momentum
	if bool(move.get("is_finisher", false)):
		enemy_momentum = 0
		_log("[color=#ff6b9d]%s spent their momentum![/color]" % enemy_data.display_name)

	_tick_enemy_end_of_turn()
	_refresh_all()

	if _check_match_end():
		return

	await get_tree().create_timer(0.4).timeout


func _calculate_enemy_damage(move: Dictionary, base_dmg: int) -> int:
	var dmg := base_dmg
	if dmg <= 0:
		# submission bonus
		var sub := int(move.get("submission_damage", 0))
		if sub > 0 and (player_vulnerable > 0 or player_exposed > 0):
			dmg = sub
			_log("[color=#8bcb6e]Submission pressure! +%d damage.[/color]" % sub)
		return maxi(0, dmg)

	var sub := int(move.get("submission_damage", 0))
	if sub > 0 and (player_vulnerable > 0 or player_exposed > 0):
		dmg += sub
		_log("[color=#8bcb6e]Submission bonus! +%d damage.[/color]" % sub)

	if player_vulnerable > 0:
		dmg = int(ceil(float(dmg) * 1.5))
	if enemy_weak > 0:
		dmg = int(ceil(float(dmg) * 0.75))

	# Tier scaling slight
	if enemy_data.tier >= 4:
		dmg += 1
	return maxi(0, dmg)

# -------------------------
# Match end
# -------------------------

func _check_match_end() -> bool:
	if match_over:
		return true
	if enemy_condition <= 0:
		_win_match(false)
		return true
	if player_condition <= 0:
		_lose_match()
		return true
	return false


func _win_match(by_pin: bool) -> void:
	if match_over:
		return
	match_over = true
	input_locked = true
	is_player_turn = false

	var method := "by pinfall" if by_pin else "by knockout"
	_announce("YOU WIN! (%s)" % method.to_upper(), Color("#8bcb6e"))
	_log("[b][color=#8bcb6e]YOU WIN %s![/color][/b]" % method.to_upper())
	if by_pin:
		_log("[color=#ffd36a]The ref counts three! The crowd goes wild![/color]")
	else:
		_log("[color=#ffd36a]%s can't continue![/color]" % enemy_data.display_name)

	# Persist state
	GameState.current_condition = player_condition
	GameState.apply_match_win(enemy_data, by_pin)

	_refresh_all()
	await get_tree().create_timer(1.2).timeout
	_show_result_overlay(true, by_pin)


func _lose_match() -> void:
	if match_over:
		return
	match_over = true
	input_locked = true
	is_player_turn = false

	_announce("DEFEAT", Color("#ff6666"))
	_log("[b][color=#ff6666]You have been defeated.[/color][/b]")
	_log("[color=#aaa]%s stands tall.[/color]" % enemy_data.display_name)

	GameState.current_condition = maxi(0, player_condition)
	GameState.apply_match_loss()

	_refresh_all()
	await get_tree().create_timer(1.0).timeout
	_show_result_overlay(false, false)


func _show_result_overlay(won: bool, by_pin: bool) -> void:
	var overlay := ColorRect.new()
	overlay.color = Color(0, 0, 0, 0.72)
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(overlay)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(620, 0)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#1c1822")
	style.border_color = Color("#8bcb6e") if won else Color("#d95f5f")
	style.border_width_left = 3
	style.border_width_top = 3
	style.border_width_right = 3
	style.border_width_bottom = 3
	style.corner_radius_top_left = 10
	style.corner_radius_top_right = 10
	style.corner_radius_bottom_left = 10
	style.corner_radius_bottom_right = 10
	style.content_margin_left = 30
	style.content_margin_right = 30
	style.content_margin_top = 26
	style.content_margin_bottom = 26
	panel.add_theme_stylebox_override("panel", style)
	center.add_child(panel)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	panel.add_child(v)

	var title := Label.new()
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 40)
	if won:
		title.text = "VICTORY"
		title.add_theme_color_override("font_color", Color("#8bcb6e"))
	else:
		title.text = "DEFEATED"
		title.add_theme_color_override("font_color", Color("#ff7777"))
	v.add_child(title)

	var subtitle := Label.new()
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	subtitle.add_theme_font_size_override("font_size", 18)
	subtitle.add_theme_color_override("font_color", Color("#f5f0e8"))
	if won:
		var method := "Pinfall" if by_pin else "Knockout"
		subtitle.text = "%s defeats %s by %s!" % [GameState.selected_wrestler.display_name, enemy_data.display_name, method]
	else:
		subtitle.text = "%s defeats %s." % [enemy_data.display_name, GameState.selected_wrestler.display_name]
	v.add_child(subtitle)

	var stats := RichTextLabel.new()
	stats.bbcode_enabled = true
	stats.fit_content = true
	stats.scroll_active = false
	stats.add_theme_font_size_override("normal_font_size", 15)
	stats.add_theme_color_override("default_color", Color("#ddd4c8"))
	var stats_text := ""
	stats_text += "Condition remaining: [color=#f2a6a6]%d/%d[/color]\n" % [maxi(0, player_condition), player_max_condition]
	stats_text += "Crowd Heat: [color=#ffd36a]%d/100[/color]\n" % player_heat
	stats_text += "Momentum: [color=#f2c94c]%d/10[/color]\n" % player_momentum
	stats_text += "Turns: %d\n" % turn_number
	if won:
		stats_text += "\n[color=#8bcb6e]You recover a bit of condition and head to the locker room.[/color]"
	else:
		stats_text += "\n[color=#aaa]The road ends here. But every champion was once a contender who refused to quit.[/color]"
	stats.text = stats_text
	v.add_child(stats)

	var btn := Button.new()
	btn.custom_minimum_size = Vector2(240, 48)
	btn.add_theme_font_size_override("font_size", 18)
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	if won:
		btn.text = "CONTINUE"
	else:
		btn.text = "SEE RESULTS"
	_style_result_button(btn, Color("#8bcb6e") if won else Color("#f2c94c"))
	btn.pressed.connect(func():
		if won:
			GameState.advance_node()
			get_tree().change_scene_to_file("res://scenes/run_map.tscn")
		else:
			get_tree().change_scene_to_file("res://scenes/run_map.tscn")
	)
	v.add_child(btn)


func _style_result_button(btn: Button, accent: Color) -> void:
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
