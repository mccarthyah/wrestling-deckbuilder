extends SceneTree

# Traverse packed scenes using mouse events, including scrollable deck choices.
var gs
var failure := false
var clicks := 0

func frames(n := 3) -> void:
	for j in n:
		await process_frame

func press(btn: Button) -> void:
	if not btn.is_visible_in_tree() or btn.disabled:
		failure = true
		push_error("Inactive button: "+btn.text)
		quit(1)
		return
	var parent := btn.get_parent()
	while parent:
		if parent is ScrollContainer:
			parent.ensure_control_visible(btn)
			await frames(2)
		parent = parent.get_parent()
	var pos := btn.get_global_rect().get_center()
	var label := btn.text if btn.text != "" else str(btn.get_path())
	var received := [false]
	var mark := func(): received[0] = true
	btn.pressed.connect(mark, CONNECT_ONE_SHOT)
	for down in [true, false]:
		var event := InputEventMouseButton.new()
		event.position = pos
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = down
		root.push_input(event, true)
	if not received[0]:
		failure = true
		push_error("Missed click at %s on %s" % [pos, label])
		quit(1)
		return
	clicks += 1
	await frames()

func named(panel: Node, title: String) -> void:
	for btn in panel.find_children("*","Button",true,false):
		if btn.text.strip_edges().begins_with(title) and btn.is_visible_in_tree():
			await press(btn)
			return
	failure = true
	push_error("No button "+title)
	quit(1)


func fight(scene) -> void:
	var b: Bout = scene.bout
	for step in 180:
		if scene.input_locked:
			await frames()
			continue
		if b.method != "":
			print(gs.matches_won, " ",b.enemy.id," ",b.method," ",b.won," turn ",b.turn)
			await named(scene._modal,"CONTINUE" if gs.run_active else "SEE RESULTS")
			return
		if b.cover >= 0:
			await press(scene._pin)
			continue
		var pick := -1
		var best := -1.0
		for i in b.hand.size():
			var c := b.hand[i]
			if not b.can_play(c) or c.is_pin and b.pin_chance() < 50:
				continue
			var score := 10000.0 if b.cost(c) == 0 else (100.0*b.damage(c)+2*c.block+c.momentum_gain+c.heat_gain*.01)/b.cost(c)
			if c.is_pin: score = 5000
			if score > best:
				best = score
				pick = i
		if pick >= 0:
			await press(scene._cards[pick])
		else:
			await press(scene._end_turn_btn)
			if scene._modal and b.method == "":
				await named(scene._modal,"Take the move")
	failure = true
	push_error("Match timeout")
	quit(1)


func _init() -> void:
	await process_frame
	gs = root.get_node("GameState")
	gs.save_path = "res://.godot/career_test.json"
	gs.muted = true
	root.size = Vector2i(1280,720)
	Engine.time_scale = 10.0
	change_scene_to_file("res://scenes/main_menu.tscn")
	await frames()
	current_scene._seed.text = "12340"
	await named(current_scene,"NEW RUN")
	await press(current_scene._card_buttons[1])
	await press(current_scene._start_btn)
	for i in 19:
		if current_scene.name != "RunMap" or gs.current_node_index != i:
			push_error("Incorrect map node %d" % i)
			quit(1)
			return
		if i == 6:
			await named(current_scene,"MAIN MENU")
			await named(current_scene,"CONTINUE CAREER")
			if gs.current_node_index != i:
				push_error("Resume changed node")
				quit(1)
				return
		await press(current_scene._action_buttons.get_child(0))
		if i % 2 == 0:
			await fight(current_scene)
			if gs.run_lost: break
		else:
			var room = current_scene
			await press(room._options_container.get_child(0))
			await named(room,"Refine")
			var best := -1
			for j in gs.deck.size():
				var c: CardData = gs.deck[j]
				if c.damage and c.upgrade == "" and (best == -1 or c.cost < gs.deck[best].cost):
					best = j
			if best == -1:
				await named(room,"Back")
				await named(room,"Skip")
			else:
				var selected = gs.deck[best]
				await named(room,"["+selected.type+"] "+selected.card_name+"  (")
				await named(room,"Power")
			if i == 1: await press(room._options_container.get_child(0))
			if i == 5: await named(room,"Boots")
			if i == 13: await named(room,"Pads")
			await press(room._continue_btn)
	if current_scene.name != "RunEnd" or not gs.run_won or gs.load_checkpoint() or gs.matches_won != 10:
		failure = true
		push_error("Could not complete the seeded championship")
	print("Career complete: ",gs.matches_won," wins, failures ",int(failure),", mouse clicks ",clicks)
	quit(1 if failure else 0)
