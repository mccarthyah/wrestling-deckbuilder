extends Control

const Portraits := preload("res://scenes/portraits.gd")
const GOLD := Color("#f2c94c")
const ICE := Color("#87dafe")
const RED := Color("#ff929b")
const PAPER := Color("#f3edf0")
const RING := preload("res://scenes/match/ring.gd")

var bout: Bout
var _ring
var _title: Label
var _player: Label
var _enemy: Label
var _names: Array[Label] = []
var _momentum: Array[Label] = []
var _portraits: Array[TextureRect] = []
var _rival_id := ""
var _life: Array[ProgressBar] = []
var _feed: Label
var _stats: Label
var _pin: Button
var _end_turn_btn: Button
var _sound: Button
var _hand_container: HBoxContainer
var _cards: Array[Button] = []
var _modal: ColorRect
var input_locked := false
var _history: Array[String] = []

func _ready() -> void:
	if GameState.selected_wrestler == null:
		GameState.start_new_run(WrestlerData.get_playable_wrestlers()[0])
	bout = Bout.new(GameState, CardDB)
	_build_ui()
	_refresh()
	_ring.cue("bell")
	_say(bout.enemy.taunt_line)


func _box(colour: Color, edge: Color, margin := 10) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = colour
	style.border_color = edge
	style.set_border_width_all(1)
	style.set_corner_radius_all(7)
	style.set_content_margin_all(margin)
	return style


func _label(parent: Node, points: int, colour := PAPER) -> Label:
	var line := Label.new()
	line.add_theme_font_size_override("font_size",points)
	line.add_theme_color_override("font_color",colour)
	line.mouse_filter = MOUSE_FILTER_IGNORE
	line.size_flags_horizontal = SIZE_EXPAND_FILL
	line.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	parent.add_child(line)
	return line


func _button(parent: Node, title: String, action: Callable, colour := PAPER) -> Button:
	var b := Button.new()
	b.text = title
	b.custom_minimum_size.y = 42
	b.add_theme_font_size_override("font_size",16)
	b.add_theme_color_override("font_color",colour)
	b.add_theme_stylebox_override("normal",_box(Color("#272337"),colour.darkened(.52)))
	b.add_theme_stylebox_override("hover",_box(Color("#39314b"),colour))
	b.pressed.connect(action)
	b.mouse_default_cursor_shape = CURSOR_POINTING_HAND
	parent.add_child(b)
	return b


func _build_ui() -> void:
	var frame := MarginContainer.new()
	frame.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	for edge in ["top","left","right","bottom"]:
		frame.add_theme_constant_override("margin_"+edge,16)
	add_child(frame)
	var board := VBoxContainer.new()
	board.add_theme_constant_override("separation",9)
	frame.add_child(board)
	var top := HBoxContainer.new()
	board.add_child(top)
	_title = _label(top,19,GOLD)
	_title.add_theme_font_override("font", Portraits.headline())
	_title.tooltip_text = GameState.RULES[bout.rules]
	_title.mouse_filter = MOUSE_FILTER_PASS
	_button(top,"RULES & LOG",_help)
	_sound = _button(top,"",_toggle)
	_pin = _button(top,"COVER",_cover,GOLD)
	_end_turn_btn = _button(top,"END TURN",_end,ICE)
	_end_turn_btn.custom_minimum_size.x = 145
	var middle := HBoxContainer.new()
	middle.add_theme_constant_override("separation",12)
	middle.size_flags_vertical = SIZE_EXPAND_FILL
	board.add_child(middle)
	_player = _panel(middle,ICE,GameState.selected_wrestler.id)
	_ring = RING.new()
	_ring.hero_id = GameState.selected_wrestler.id
	_ring.size_flags_horizontal = SIZE_EXPAND_FILL
	_ring.left = GOLD if GameState.gold_attire else GameState.selected_wrestler.color
	_ring.right = RED if _ring.left.is_equal_approx(bout.enemy.color) else bout.enemy.color
	middle.add_child(_ring)
	_enemy = _panel(middle,RED,bout.enemy.id)
	_feed = _label(board,18,GOLD)
	_feed.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_feed.clip_text = true
	_feed.custom_minimum_size.y = 30
	_stats = _label(board,17,ICE)
	_stats.custom_minimum_size.y = 28
	_hand_container = HBoxContainer.new()
	_hand_container.add_theme_constant_override("separation",10)
	_hand_container.custom_minimum_size.y = 238
	board.add_child(_hand_container)
	for i in Bout.HAND_SIZE:
		var card := _button(_hand_container,"",_play.bind(i))
		card.draw.connect(_draw_card_mark.bind(card, i))
		card.size_flags_horizontal = SIZE_EXPAND_FILL
		_cards.append(card)
		var body := VBoxContainer.new()
		body.mouse_filter = MOUSE_FILTER_IGNORE
		card.add_child(body)
		body.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
		body.offset_left = 13
		body.offset_right = -13
		body.offset_top = 11
		body.offset_bottom = -11
		_label(body,14)
		var title := _label(body,18)
		title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		var desc := _label(body,14)
		desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc.size_flags_vertical = SIZE_EXPAND_FILL
		desc.vertical_alignment = VERTICAL_ALIGNMENT_TOP
		_label(body,14,GOLD)


func _panel(parent: Node, tint: Color, id: String) -> Label:
	var panel := PanelContainer.new()
	panel.custom_minimum_size.x = 315
	panel.add_theme_stylebox_override("panel",_box(Color("#1e1b2b"),tint.darkened(.35),12))
	parent.add_child(panel)
	var col := VBoxContainer.new()
	col.alignment = BoxContainer.ALIGNMENT_BEGIN
	col.add_theme_constant_override("separation",8)
	panel.add_child(col)
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 11)
	col.add_child(header)
	var art := Portraits.picture(id, 78)
	art.size_flags_vertical = SIZE_SHRINK_CENTER
	header.add_child(art)
	_portraits.append(art)
	var headings := VBoxContainer.new()
	headings.size_flags_horizontal = SIZE_EXPAND_FILL
	headings.alignment = BoxContainer.ALIGNMENT_CENTER
	header.add_child(headings)
	var name_label := _label(headings, 18, tint)
	name_label.add_theme_font_override("font", Portraits.headline())
	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_names.append(name_label)
	_momentum.append(_label(headings, 15, PAPER))
	var life := ProgressBar.new()
	life.show_percentage = false
	life.custom_minimum_size.y = 9
	life.add_theme_stylebox_override("background",_box(Color("#100e18"),Color("#100e18"),0))
	life.add_theme_stylebox_override("fill",_box(tint,tint,0))
	col.add_child(life)
	_life.append(life)
	var l := _label(col,16,PAPER)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_constant_override("line_spacing",2)
	return l


func _toggle() -> void:
	GameState.muted = not GameState.muted
	_sound.text = "SOUND OFF" if GameState.muted else "SOUND ON"
	if GameState.muted:
		_ring.player.stop()


func _statuses(v: int, w: int, e: int, s: int, p: int) -> String:
	var parts: Array[String] = []
	var values := {"Vulnerable":v,"Weak":w,"Exposed":e,"Stun":s,"Pumped":p}
	for key in values:
		if values[key]:
			parts.append("%s %d" % [key, values[key]])
	return "  ".join(parts)


func _refresh() -> void:
	var b := bout
	_names[0].text = GameState.selected_wrestler.display_name
	_momentum[0].text = "Momentum   %d / 10" % b.momentum
	_momentum[1].text = "Momentum   %d / 10" % b.enemy_momentum
	if _rival_id != b.enemy.id:
		_rival_id = b.enemy.id
		_ring.rival_id = _rival_id
		_names[1].text = b.enemy.display_name
		_portraits[1].texture = Portraits.face(_rival_id)
	_life[0].max_value = b.maximum
	_life[0].value = b.health
	_life[1].max_value = b.foe_max
	_life[1].value = b.foe
	_title.text = "ROPEBREAK  /  %s  /  TURN %02d" % [b.rules.to_upper(),b.turn]
	_sound.text = "SOUND OFF" if GameState.muted else "SOUND ON"
	_end_turn_btn.disabled = input_locked or b.method != ""
	_pin.visible = b.cover >= 0 and b.method == ""
	_pin.text = "FREE COVER  %d%%" % b.cover
	_pin.disabled = input_locked
	_player.text = "%d / %d Condition  •  %d Block\nFinisher   %s\nCrowd Heat   %d / 100\n%s\n%s" % [
		b.health,b.maximum,b.block,
		"READY" if b.momentum >= b.required() else "Needs %d" % b.required(),b.heat,
		"No disqualifications" if b.rules == "No DQ" else ("Ref distracted" if b.distracted else "Warnings   %d / 3" % b.warnings),
		_statuses(b.vulnerable,b.weak,b.exposed,0,b.pumped)]
	var action := "%s   •   %d damage" % [b.intent.name,b.incoming()]
	if b.intent.is_pin:
		action = "%s   •   %d%% pin" % [b.intent.name,b.enemy_pin()]
	elif not b.intent.damage and (b.intent.block or b.intent.heal):
		action = b.intent.name
	if b.intent.block:
		action += "   +%d Block" % b.intent.block
	if b.intent.heal:
		action += "   +%d Heal" % b.intent.heal
	if b.stunned: action = "Stunned • skips action"
	var effects := _statuses(b.intent.apply_vulnerable,b.intent.apply_weak,b.intent.apply_exposed,b.intent.apply_stunned,0)
	if b.intent.apply_downed: effects += " Knockdown"
	if b.stunned: effects = ""
	var statuses := ("Downed  " if b.downed else "") + _statuses(b.foe_vulnerable,b.foe_weak,b.foe_exposed,b.stunned,0)
	var details := PackedStringArray([action])
	if effects != "": details.append(effects.strip_edges())
	if statuses != "": details.append(statuses.strip_edges())
	_enemy.text = "%d / %d Condition  •  %d Block\nNEXT MOVE\n%s\nHead %d   Arms %d   Legs %d   Torso %d" % [
		b.foe,b.foe_max,b.guard,"\n".join(details),
		b.injuries.Head,b.injuries.Arms,b.injuries.Legs,b.injuries.Torso]
	_stats.text = "STAMINA   %d   /   %s   •   %s   /   DRAW   %d   DISCARD   %d   EXHAUST   %d   /   MATCH   %d of 5 stars" % [
		b.stamina,b.position.to_upper(),_position_hint(),b.draw_pile.size(),b.discard_pile.size(),b.exhaust_pile.size(),b.rating()]
	for i in _cards.size():
		_show_card(i)


func _position_hint() -> String:
	return {"Centre":"Open mat","Corner":"Aerial +4","Ropes":"Strike +2","Ringside":"Dirty +3"}[bout.position]


func _draw_card_mark(card: Button, i: int) -> void:
	if i >= bout.hand.size():
		return
	var move := bout.hand[i]
	var tint := Color(move.get_type_color(), .08 if card.disabled else .17)
	var p := card.size - Vector2(57,60)
	card.draw_set_transform(p,-.18)
	match move.type:
		"Strike":
			card.draw_colored_polygon(PackedVector2Array([Vector2(-4,-37),Vector2(24,-37),
				Vector2(2,-6),Vector2(22,-6),Vector2(-20,37),Vector2(-5,5),Vector2(-23,5)]),tint)
		"Grapple","Submission":
			for d in [-1,1]:
				card.draw_arc(Vector2(12*d,0),20,0,TAU,32,tint,9,true)
		"Psychology":
			for radius in [11,22,33]:
				card.draw_arc(Vector2(-16,0),radius,-1.1,1.1,16,tint,6,true)
		"Aerial":
			for y in [-12,9]:
				card.draw_polyline(PackedVector2Array([Vector2(-26,y+10),Vector2(0,y-10),Vector2(26,y+10)]),tint,9,true)
		"Reversal":
			card.draw_arc(Vector2.ZERO,26,-PI*.6,PI*.95,32,tint,8,true)
			card.draw_colored_polygon(PackedVector2Array([Vector2(-26,-24),Vector2(-4,-40),Vector2(-4,-10)]),tint)
		"Dirty":
			for angle in [-.7,.7]:
				var v := Vector2.UP.rotated(angle)*32
				card.draw_line(-v,v,tint,12,true)
		_:
			var star := PackedVector2Array()
			for point in 10:
				star.append(Vector2.UP.rotated(point*TAU/10)*(35 if point%2==0 else 16))
			card.draw_colored_polygon(star,tint)
	card.draw_set_transform(Vector2.ZERO)


func _show_card(i: int) -> void:
	var card := _cards[i]
	card.visible = i < bout.hand.size()
	if not card.visible: return
	var c := bout.hand[i]
	card.queue_redraw()
	var tint := c.get_type_color()
	var body := card.get_child(0)
	var enabled := bout.can_play(c)
	card.disabled = input_locked or not enabled
	card.add_theme_stylebox_override("normal",_box(Color("#262133"),tint))
	card.add_theme_stylebox_override("hover",_box(tint.darkened(.73),tint.lightened(.3)))
	card.add_theme_stylebox_override("disabled",_box(Color("#1e1b24"),Color("#464052")))
	body.modulate = Color.WHITE if enabled else Color("#b2aab8")
	body.get_child(0).add_theme_color_override("font_color",tint.lightened(.3))
	body.get_child(0).text = "%d STA   /   %s" % [bout.cost(c),c.type.to_upper()]
	body.get_child(1).text = c.card_name
	body.get_child(2).text = c.description
	body.get_child(2).add_theme_font_size_override("font_size",13 if c.description.length() >= 112 else 14)
	var hint := bout.combo(c)
	if hint == "" and c.damage:
		hint = "%d dmg   %s" % [bout.damage(c),c.target]
		if c.type == "Submission" or c.submission_damage:
			var limit := roundi(bout.tap_limit(c,true) * 100)
			hint += "   Tap %d%%" % limit
	if c.is_pin:
		hint = "Already attempted" if bout.attempted else ("Use free cover" if bout.cover >= 0 else "%d%% chance" % bout.pin_chance())
	elif c.is_finisher and bout.momentum < bout.required(c):
		hint = "Needs %d Momentum" % bout.required(c)
	elif c.type == "Dirty" and not c.distracts_ref() and bout.rules != "No DQ" and bout.warnings == 2 and not bout.distracted:
		hint = "DISQUALIFICATION!"
	elif c.distracts_ref() and bout.rules != "No DQ":
		hint = "Hides next foul this turn"
	body.get_child(3).text = hint
	card.tooltip_text = c.description + "\n" + hint + "\n" + c.flavor_text


func _say(line: String) -> void:
	_feed.text = line
	_history.append(line)
	if _history.size() > 80:
		_history.pop_front()


func _play(i: int) -> void:
	if input_locked or _modal != null or i >= bout.hand.size(): return
	var card := bout.hand[i]
	if card.type == "Dirty" and not card.distracts_ref() and bout.rules != "No DQ" and bout.warnings == 2 and not bout.distracted:
		var v := _dialog("FINAL WARNING", "Playing this move will disqualify you and end your run.")
		_button(v,"BACK TO HAND",_close,ICE)
		_button(v,"ACCEPT DISQUALIFICATION",func():
			_close()
			if bout.play(i):
				_present(false,1,false)
		,RED)
		return
	if not bout.play(i): return
	_ring.select_move(card.card_name, card.type)
	_present(card.is_pin,1,card.is_finisher or card.is_signature)


func _cover() -> void:
	if input_locked or _modal != null or not bout.free_cover(): return
	_present(true,1,true)


func _end() -> void:
	if input_locked or _modal != null or bout.method != "": return
	var choices := bout.reaction_cards()
	if choices.is_empty():
		_respond(-1)
		return
	var v := _dialog("REVERSAL WINDOW", "Spend remaining stamina to defend against %s. Any reversal stops a pin." % bout.intent.name)
	for i in choices:
		var card := bout.hand[i]
		var response := _button(v,"%s   /   %d STA   /   %s" % [card.card_name,bout.cost(card),card.description],_respond.bind(i),ICE)
		response.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_button(v,"Take the move",_respond.bind(-1),RED)
	_button(v,"Back to hand",_close)


func _respond(i: int) -> void:
	_close()
	var pin: bool = bout.intent.is_pin and not bout.stunned
	var move_name: String = bout.intent.name
	var move_type: String = bout.intent.type
	if bout.end_turn(i):
		_ring.select_move(move_name, move_type)
		_present(pin,-1,false)


func _present(pin: bool, side: int, big: bool) -> void:
	input_locked = true
	_end_turn_btn.disabled = true
	if pin:
		_ring.select_move("", "Pin")
		for count in ["ONE","TWO"]:
			_feed.text = count + "..."
			_ring.cue("bump",side)
			await get_tree().create_timer(.52).timeout
		# Let the second count and the wrestler's recovery land before the next
		# action becomes available; the pause is part of the near-fall drama.
		await get_tree().create_timer(RING.ACTION_DURATION - .52).timeout
		_ring.cue("crowd")
	else:
		var impact_move: bool = big or side == -1 or (bout.previous != "" and CardDB.cards[bout.previous].damage)
		if impact_move:
			_ring.cue("bump",side)
			await get_tree().create_timer(RING.ACTION_DURATION).timeout
			if big: _ring.cue("crowd")
		else:
			_ring.cue("crowd",side)
			await get_tree().create_timer(.22).timeout
	_say("   /   ".join(bout.events))
	input_locked = false
	_refresh()
	if bout.method != "":
		_finish()


func _dialog(title: String, message: String) -> VBoxContainer:
	_modal = ColorRect.new()
	_modal.color = Color(0.03,0.02,0.06,.94)
	add_child(_modal)
	_modal.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var centre := CenterContainer.new()
	_modal.add_child(centre)
	centre.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var v := VBoxContainer.new()
	v.custom_minimum_size.x = 850
	v.add_theme_constant_override("separation",12)
	centre.add_child(v)
	_label(v,30,GOLD).text = title
	var text := _label(v,17)
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.text = message
	return v


func _close() -> void:
	if _modal:
		_modal.queue_free()
		_modal = null


func _help() -> void:
	if _modal or input_locked or bout.method != "": return
	var v := _dialog(bout.rules.to_upper(),GameState.RULES[bout.rules] + """
Hit a body part repeatedly for up to +3 damage. Holds get bonus damage against Downed, Vulnerable or Exposed opponents. A damaging hold forces a tap below the threshold, raised by 8 points for two hits to the same part.
Chains this turn • Irish Whip to Clothesline or Lariat, Body Slam to an elbow drop, Taunt to signature, Superkick to finisher. A distracted ref ignores the next foul this turn. Three warnings lose the match.
Finishers offer a free cover before your next action if you have not pinned this turn. Ropes and ringside reduce pin chances. Save stamina for reversals when ending your turn.""")
	var log_view := RichTextLabel.new()
	log_view.custom_minimum_size.y = 210
	log_view.scroll_following = true
	log_view.text = "\n".join(_history)
	v.add_child(log_view)
	_button(v,"BACK",_close)


func _finish() -> void:
	_ring.cue("bell")
	GameState.current_condition = bout.health
	GameState.total_damage_dealt += bout.damage_dealt
	if bout.won:
		GameState.apply_match_win(bout.enemy,bout.method=="Pinfall",bout.method,bout.rating())
		GameState.advance_node()
	else:
		GameState.apply_match_loss()
	GameState.checkpoint()
	var v := _dialog(("VICTORY" if bout.won else "DEFEAT") + "   /   " + bout.method.to_upper(),
		"%s\n\n%d turns  •  %d near falls  •  %d combos  •  %d of 5 stars\nCondition %d / %d" % [_feed.text,bout.turn,bout.near_falls,bout.combos,bout.rating(),GameState.current_condition,bout.maximum])
	var dest := "run_map" if GameState.run_active else "run_end"
	_button(v,"CONTINUE" if GameState.run_active else "SEE RESULTS",func(): get_tree().change_scene_to_file("res://scenes/"+dest+".tscn"),GOLD)
