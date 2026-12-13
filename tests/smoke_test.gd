extends SceneTree

func _init() -> void:
	print("SMOKE: start")
	# Give autoloads a frame to be ready
	await process_frame

	var card_db = root.get_node("CardDB")
	var game_state = root.get_node("GameState")
	game_state.save_path = "res://.godot/smoke_test.json"
	print("SMOKE: CardDB cards=", card_db.cards.size())

	var wrestlers = WrestlerData.get_playable_wrestlers()
	print("SMOKE: wrestlers=", wrestlers.size())
	var enemies = EnemyData.get_all_enemies()
	print("SMOKE: enemies=", enemies.size())

	# Start a run
	game_state.start_new_run(wrestlers[0], 11)
	print("SMOKE: deck size=", game_state.deck.size())
	print("SMOKE: nodes=", game_state.run_nodes.size())
	print("SMOKE: current node=", game_state.get_current_node())

	# Test scene loads
	var scenes := [
		"res://scenes/main_menu.tscn",
		"res://scenes/wrestler_select.tscn",
		"res://scenes/run_map.tscn",
		"res://scenes/match/match.tscn",
		"res://scenes/locker_room.tscn",
		"res://scenes/run_end.tscn",
	]
	for path in scenes:
		var packed = load(path)
		if packed == null:
			print("SMOKE FAIL: could not load ", path)
			quit(1)
			return
		else:
			var inst = packed.instantiate()
			print("SMOKE OK: instantiated ", path)
			# add to tree briefly so _ready runs
			root.add_child(inst)
			await process_frame
			inst.queue_free()
			await process_frame

	# Simulate a few card operations
	var c = card_db.get_card("jab")
	print("SMOKE: jab=", c.card_name if c else "null")
	var rewards = card_db.get_random_rewards(3, "powerhouse", RandomNumberGenerator.new())
	print("SMOKE: rewards=", rewards.size())
	for r in rewards:
		print("  - ", r.card_name, " [", r.type, "]")

	print("SMOKE: done")
	quit()
