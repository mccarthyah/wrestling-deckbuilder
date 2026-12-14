extends SceneTree

var gs
var db
var checks := 0
var failures := 0
var cycles := 0

func check(ok: bool, note: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(note)


func fresh(style := "powerhouse", n := 12345) -> Bout:
	gs.start_new_run(WrestlerData.get_by_archetype(style),n)
	gs.set_current_enemy("the_immortal")
	return Bout.new(gs,db)


func loop_a(b: Bout) -> void:
	cycles += 1
	b.enqueue(loop_b.bind(b))


func loop_b(b: Bout) -> void:
	cycles += 1
	b.enqueue(loop_a.bind(b))


func replay() -> String:
	var b := fresh()
	var state := [gs.run_nodes.duplicate(true)]
	for t in 4:
		if b.method != "": break
		for i in b.hand.size():
			if b.can_play(b.hand[i]):
				b.play(i)
				break
		if b.method == "": b.end_turn()
		state.append([b.health,b.foe,b.momentum,b.heat,b.intent.name,b.method,
			b.deck_rng.state,b.roll_rng.state,b.ai_rng.state,b.hand.map(func(c):return c.id)])
	return str(state).sha256_text()


func _init() -> void:
	await process_frame
	gs = root.get_node("GameState")
	db = root.get_node("CardDB")
	gs.save_path = "res://.godot/rules_test.json"
	check(db.cards.size() == 120, "Card count")
	for w in WrestlerData.get_playable_wrestlers():
		var test := fresh(w.archetype)
		check(gs.deck.size() == 12 and test.hand.size() == 5, "Starter size")
		check(test.heat == w.starting_heat, "Starting heat")
		check(gs.run_nodes.size() == 19 and gs.run_nodes.back().enemy_id == "the_immortal", "Career")
		var fin = db.get_card(db.get_finisher_id(w.archetype))
		test.hand.assign([fin])
		check(not test.play(0) and test.stamina == 3 and test.hand.size()==1, "Reject finisher")
		test.momentum = fin.finisher_threshold - 1
		test._gain(1)
		check(test.events.has("Finisher ready!"),"Readiness for " + w.id)
		check(test.play(0) and test.cover > 0 and test.momentum == 0,"Finisher")
		check(test.free_cover() and not test.free_cover(),"Exactly one cover")
	for card in db.cards.values():
		var probe := fresh()
		probe.hand.assign([card.clone_card()])
		probe.momentum = 10
		check(probe.play(0),"Play " + card.id)
		if not card.is_pin:
			for path in ["Power","Flow"]:
				var upgraded = card.upgraded(path)
				check(upgraded != null and upgraded.upgraded(path)==null,"Single upgrade " + card.id)
	var b := fresh()
	b.hand.assign(db.get_cards_by_ids(["arm_drag"]))
	b.draw_pile.clear()
	b.discard_pile.clear()
	b.play(0)
	check(b.hand.is_empty() and b.discard_pile.size()==1,"Cannot redraw resolving card")
	b.enqueue(loop_a.bind(b))
	check(cycles == 100 and b.events.back().contains("loop stopped") and not b._busy, "Trigger boundary")
	var first := replay()
	for i in 30: randi()
	check(first == replay(),"Seeded replay after global RNG noise")
	print("Replay SHA256 ",first)
	var picks = db.get_random_rewards(3,"heel",gs.stream("reward")).map(func(c):return c.id)
	randi()
	check(picks == db.get_random_rewards(3,"heel",gs.stream("reward")).map(func(c):return c.id),"Stable rewards")
	b = fresh()
	b.intent = b.enemy.moves[0]
	b.vulnerable = 1
	b.exposed = 1
	var before := b.health
	var predicted := b.incoming()
	b.end_turn()
	check(predicted == 20 and before-b.health == predicted and not b.vulnerable and not b.exposed,"Vulnerability and intent")
	b = fresh()
	b.foe = 21
	b.hand.assign(db.get_cards_by_ids(["armbar"]))
	b.play(0)
	check(b.won and b.method == "Submission" and b.foe > 0,"Submission win")
	b = fresh()
	b.hand.assign(db.get_cards_by_ids(["irish_whip","clothesline"]))
	b.play(0)
	check(b.damage(b.hand[0]) == 15 and b.position=="Ropes","Rebound combo")
	b = fresh()
	b.stamina = 5
	b.momentum = 2
	b.hand.assign([db.get_card("superkick"), db.get_card("jab"), db.get_card("powerbomb_symphony").upgraded("Flow")])
	b.threshold = b.hand[2].finisher_threshold
	check(b.play(0) and b.required() == 4 and b.can_play(b.hand[1]),"Superkick stacks with Flow")
	check(b.play(0) and b.required() == 6 and not b.events.has("Finisher ready!"),"An intervening play ends the discount")
	for distraction in ["ref_distract","distract_the_official"]:
		b = fresh("heel",163)
		b.hand.assign(db.get_cards_by_ids([distraction,"eye_poke","cheap_shot"]))
		b.warnings = 2
		check(b.play(0) and b.distracted, distraction + " distracts the referee")
		check(b.play(0) and b.method == "" and not b.distracted and b.warnings == 2, "First foul hidden")
		check(b.play(0) and b.method == "Disqualification" and not b.won,"Third warning")
		b = fresh("heel")
		b.hand.assign(db.get_cards_by_ids([distraction]))
		b.play(0)
		b.end_turn()
		check(not b.distracted,"Distraction expires at end of turn")
	for gain in [-10, 0, 10]:
		b = fresh()
		b.heat = 50
		b.foe_weak = 1
		b.intent = EnemyData.make_move("Showboat","Psychology",0,0,0,gain)
		b.end_turn()
		check(b.heat == {-10:46, 0:50, 10:48}[gain] and b.foe_weak == 0, "Heat and Weak on a non-damaging turn")
	b = fresh()
	b.rules = "No DQ"
	b.hand.assign(db.get_cards_by_ids(["eye_poke"]))
	b.play(0)
	check(b.warnings == 0,"No DQ")
	b = fresh()
	b.intent = b.enemy.moves.back()
	b.hand.assign(db.get_cards_by_ids(["guard"]))
	check(b.end_turn(0) and b.near_falls == 1 and b.method == "", "Reversal prevents pin")
	gs.next_heat = 10
	var boosted := Bout.new(gs,db)
	gs.apply_match_win(b.enemy,false)
	gs.advance_node()
	check(boosted.heat == 20 and gs.next_heat == 0,"Study Tape lasts one bout")
	gs.gear.append("Tape")
	gs.apply_manager(gs.get_manager_options()[0])
	gs.deck[0] = gs.deck[0].upgraded("Power")
	var manager = gs.manager_name
	var nodes = gs.run_nodes.duplicate(true)
	check(gs.checkpoint() and gs.checkpoint(),"Save and replace checkpoint")
	gs.reset_all()
	check(gs.load_checkpoint(true) and gs.manager_name == manager and gs.gear == ["Tape"] and gs.deck[0].upgrade=="Power" and gs.current_node_index == 1 and gs.run_nodes == nodes,"Restore")
	gs.apply_match_loss()
	check(gs.checkpoint() and not gs.load_checkpoint(),"End run invalidates save")
	for id in ["masked_menace","golden_boy","tommy_turnbuckle"]:
		gs.set_current_enemy(id)
		b = Bout.new(gs,db)
		var counts := {}
		for i in 1000:
			var move = b._choose_intent().name
			counts[move] = counts.get(move,0)+1
		print(id," first intent histogram ",counts)
		check(counts.size() >= 3 and counts.values().max() < 600,"AI variety")
	print("Rules complete: ",checks," checks, ",failures," failures")
	quit(1 if failures else 0)
