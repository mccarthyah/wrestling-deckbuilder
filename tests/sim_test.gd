extends SceneTree

func _init() -> void:
	print("SIM: start")
	await process_frame

	var card_db = root.get_node("CardDB")
	var game_state = root.get_node("GameState")
	var wrestlers = WrestlerData.get_playable_wrestlers()
	game_state.start_new_run(wrestlers[0])
	game_state.set_current_enemy("rookie_reynolds")

	var packed = load("res://scenes/match/match.tscn")
	var match_scene = packed.instantiate()
	root.add_child(match_scene)
	print("SIM: match scene added")

	# wait for intro to finish
	await create_timer(1.5).timeout
	print("SIM: after intro, turn=", match_scene.turn_number)
	print("SIM: hand size=", match_scene.hand.size())
	print("SIM: player stamina=", match_scene.player_stamina)
	print("SIM: enemy condition=", match_scene.enemy_condition)

	# Play a few cards
	for i in range(3):
		if match_scene.hand.size() > 0 and match_scene.is_player_turn and not match_scene.input_locked:
			# find a playable card
			var played := false
			for j in range(match_scene.hand.size()):
				var c = match_scene.hand[j]
				if match_scene._can_play_card(c):
					print("SIM: playing ", c.card_name)
					match_scene._on_card_clicked(j)
					await create_timer(0.4).timeout
					played = true
					break
			if not played:
				print("SIM: no playable card")
				break
		else:
			print("SIM: cannot play (turn/stamina/locked)")
			break

	print("SIM: after plays, hand=", match_scene.hand.size(), " stamina=", match_scene.player_stamina, " enemy_cond=", match_scene.enemy_condition)

	# End turn
	if match_scene.is_player_turn and not match_scene.input_locked:
		print("SIM: ending turn")
		match_scene._on_end_turn_pressed()
		await create_timer(2.0).timeout

	print("SIM: after enemy turn, player_cond=", match_scene.player_condition, " enemy_cond=", match_scene.enemy_condition)
	print("SIM: turn=", match_scene.turn_number, " is_player_turn=", match_scene.is_player_turn)

	# Play another turn
	for i in range(4):
		if match_scene.match_over:
			print("SIM: match over")
			break
		if match_scene.hand.size() > 0 and match_scene.is_player_turn and not match_scene.input_locked:
			var played := false
			for j in range(match_scene.hand.size()):
				var c = match_scene.hand[j]
				if match_scene._can_play_card(c):
					print("SIM: playing ", c.card_name)
					match_scene._on_card_clicked(j)
					await create_timer(0.4).timeout
					played = true
					break
			if not played:
				break
		else:
			break

	if not match_scene.match_over and match_scene.is_player_turn and not match_scene.input_locked:
		match_scene._on_end_turn_pressed()
		await create_timer(2.0).timeout

	print("SIM: end state player=", match_scene.player_condition, " enemy=", match_scene.enemy_condition, " over=", match_scene.match_over)
	print("SIM: done")
	quit()
