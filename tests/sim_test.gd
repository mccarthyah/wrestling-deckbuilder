extends SceneTree

# Exercise the real controls. Calling handlers directly misses disabled buttons.
var failures := 0
var gs
var db

func expect(condition: bool, note: String) -> void:
	if not condition:
		failures += 1
		push_error(note)


func click(control: Control) -> void:
	var pos := control.get_global_rect().get_center()
	expect(root.get_visible_rect().has_point(pos),"Offscreen " + str(control))
	for down in [true,false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.position = pos
		e.pressed = down
		root.push_input(e,true)


func settle() -> void:
	for i in 6:
		await process_frame


func check_buttons(scene: Node) -> void:
	for btn in scene.find_children("*","Button",true,false):
		if btn.is_visible_in_tree() and not btn.get_parent().get_parent() is ScrollContainer:
			expect(root.get_visible_rect().encloses(btn.get_global_rect()),"Outside: "+btn.text+" "+str(btn.get_global_rect()))


func check_match_layout(m) -> void:
	# Long intent text and stacked status labels compete with the hand for height.
	var b: Bout = m.bout
	b.vulnerable = 2
	b.pumped = 2
	b.exposed = 1
	b.weak = 1
	b.foe_vulnerable = 2
	b.foe_exposed = 1
	b.foe_weak = 2
	b.downed = true
	b.rules = "Falls Anywhere"
	b.turn = 10
	b.cover = 51
	var count := 0
	var portraits := {}
	for enemy in EnemyData.get_all_enemies():
		b.enemy = enemy
		for move in enemy.moves:
			b.intent = move
			m._refresh()
			await settle()
			var hand: Rect2 = m._hand_container.get_global_rect()
			expect(root.get_visible_rect().encloses(hand), "Hand clipped for " + enemy.id + " / " + move.name)
			count += 1
		var face: AtlasTexture = m._portraits[1].texture
		expect(face != null and not portraits.has(face.region), "Unique opponent portrait for " + enemy.id)
		portraits[face.region] = true
	print("Opponent move layouts checked: ", count)


func _init() -> void:
	await process_frame
	root.size = Vector2i(1280,720)
	gs = root.get_node("GameState")
	db = root.get_node("CardDB")
	var initial_orphans := Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)
	gs.save_path = "res://.godot/ui_test.json"
	gs.start_new_run(WrestlerData.get_playable_wrestlers()[0],235)
	gs.set_current_enemy("rookie_reynolds")
	expect(gs.checkpoint(),"Write test checkpoint")
	for name in ["main_menu","wrestler_select","run_map","run_end"]:
		var s = load("res://scenes/"+name+".tscn").instantiate()
		root.add_child(s)
		await settle()
		check_buttons(s)
		if name == "main_menu":
			s._on_how_to_play()
			await settle()
			check_buttons(s)
		if name == "wrestler_select":
			var portraits := {}
			for i in s._card_buttons.size():
				click(s._card_buttons[i])
				await settle()
				var face: AtlasTexture = s._portrait.texture
				expect(s._selected_index == i and face != null and not portraits.has(face.region), "Select wrestler " + str(i))
				portraits[face.region] = true
				check_buttons(s)
		if name == "run_map":
			gs.current_node_index = 12
			s._refresh()
			await settle()
			check_buttons(s)
			gs.current_node_index = 0
		s.free()
	var m = load("res://scenes/match/match.tscn").instantiate()
	root.add_child(m)
	var b: Bout = m.bout
	b.hand.assign(db.get_cards_by_ids(["jab","guard","taunt","powerbomb_symphony","go_for_pin"]))
	m._refresh()
	await settle()
	check_buttons(m)
	print("Viewport ",root.get_visible_rect()," Hand ",m._hand_container.get_global_rect())
	click(m._cards[0])
	await create_timer(m._ring.ACTION_DURATION + .1).timeout
	expect(b.stamina == 2 and not m.input_locked and not m._end_turn_btn.disabled,"End Turn after Jab")
	expect(not m._cards[0].disabled,"Legal cards enabled")
	b.intent = b.enemy.moves[0]
	click(m._end_turn_btn)
	await settle()
	expect(m._modal != null,"Reversal window")
	if m._modal:
		click(m._modal.find_children("*","Button",true,false)[0])
	await create_timer(m._ring.ACTION_DURATION + .1).timeout
	expect(b.turn == 2 and b.health == b.maximum,"Guard blocked the hit and turn advanced")
	# Fast Eddie and Adrenaline Rush can leave enough stamina for both moves.
	b.stamina = 5
	b.momentum = 3
	b.hand.assign(db.get_cards_by_ids(["superkick","powerbomb_symphony","jab"]))
	m._refresh()
	await settle()
	click(m._cards[0])
	await create_timer(m._ring.ACTION_DURATION + .1).timeout
	expect(b.momentum == 5 and not m._cards[0].disabled, "Superkick unlocks the finisher")
	expect(m._player.text.contains("Finisher   READY") and b.events.has("Finisher ready!"),
		"Superkick must update the finisher display and ready notification")
	b.foe = 49
	m._refresh()
	await settle()
	click(m._cards[0])
	await create_timer(m._ring.ACTION_DURATION + .1).timeout
	expect(b.stamina == 0 and m._pin.visible and not m._pin.disabled,"Free cover at zero stamina")
	check_buttons(m)
	var all = db.cards.values()
	for c in db.cards.values():
		if not c.is_pin:
			all.append(c.upgraded("Power"))
			all.append(c.upgraded("Flow"))
	for i in range(0,all.size(),5):
		b.hand.assign(all.slice(i,i+5))
		m._refresh()
		await settle()
		for j in b.hand.size():
			var body = m._cards[j].get_child(0)
			var bottom = body.get_child(3).get_global_rect().end
			expect(bottom.x <= m._cards[j].get_global_rect().end.x and bottom.y <= m._cards[j].get_global_rect().end.y,"Card overflow " + b.hand[j].id + str(bottom))
	await check_match_layout(m)
	m.free()
	gs.current_node_index = 1
	var room = load("res://scenes/locker_room.tscn").instantiate()
	root.add_child(room)
	await settle()
	click(room._options_container.get_child(2))
	await settle()
	expect(gs.next_heat == 10,"Study Tape")
	var picks = room._reward_cards.map(func(c):return c.id)
	click(room._options_container.get_child(3))
	await settle()
	click(room._options_container.get_child(0))
	await settle()
	expect(picks == room._reward_cards.map(func(c):return c.id),"Draft rerolled")
	click(room._options_container.get_child(3))
	await settle()
	click(room._options_container.get_child(1))
	await settle()
	click(room._options_container.get_child(0))
	await settle()
	expect(gs.deck[0].upgrade == "Power","Upgrade")
	click(room._options_container.get_child(0))
	await settle()
	expect(gs.manager_name != "" and room._continue_btn.visible,"Manager")
	room.free()
	await settle()
	expect(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT) <= initial_orphans,
		"UI tests left orphaned nodes")
	print("UI test complete, failures ",failures)
	quit(1 if failures else 0)
