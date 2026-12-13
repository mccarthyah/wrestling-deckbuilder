extends SceneTree

# Run with -- 500 to increase career samples per style and policy.
var gs
var db
var bot := RandomNumberGenerator.new()
var checks := 0
var errors := 0
var ids := {}
var tracking := false
var totals := Vector2i.ZERO
var turns := 0
var samples := 100

func _init() -> void:
	await process_frame
	gs = root.get_node("GameState")
	db = root.get_node("CardDB")
	if OS.get_cmdline_user_args().size():
		samples = maxi(1, int(OS.get_cmdline_user_args()[0]))
	bot.seed = 3897
	var orders := {}
	for n in 24000:
		var items := [0,1,2,3]
		db.shuffle(items, bot)
		var key := str(items)
		orders[key] = orders.get(key,0) + 1
	var chi := 0.0
	for count in orders.values():
		chi += (count - 1000) ** 2 / 1000.0
	print("Shuffle: ",orders.size()," orders, chi square ",chi)
	if orders.size() != 24 or chi > 41.6:
		errors += 1
	var wrestlers := WrestlerData.get_playable_wrestlers()
	for w in wrestlers:
		var enemies := EnemyData.get_all_enemies()
		var pool = db.get_reward_pool(w.archetype, true)
		tracking = true
		turns = 0
		var n := 0
		while turns < 2500:
			gs.start_new_run(w, n)
			gs.current_enemy = enemies[n % enemies.size()]
			for j in n % 8:
				gs.add_card_to_deck(pool[bot.randi_range(0, pool.size()-1)])
			var bout := Bout.new(gs,db)
			ids.clear()
			for card in bout.hand + bout.draw_pile:
				ids[card.get_instance_id()] = 1
			check(bout)
			while turns < 2500 and bout.method == "":
				take_turn(bout,0)
			n += 1
		tracking = false
		totals = Vector2i.ZERO
		turns = 0
		n = 0
		while turns < 1000:
			gs.start_new_run(w, n)
			gs.set_current_enemy(gs.get_current_node().enemy_id)
			var bout := Bout.new(gs,db)
			while turns < 1000 and bout.method == "":
				take_turn(bout,1)
			n += 1
		print(w.id," opener damage/block ",Vector2(totals)/1000," turns per bout ",1000.0/n)
	print("10000 random turns: ", checks," zone checks, errors ",errors)
	for w in wrestlers:
		for mode in [1,2,3]:
			var wins := 0
			var openers := 0
			var matches := 0
			for i in samples:
				gs.start_new_run(w, 12340 + i)
				for j in gs.MATCH_COUNT:
					var node = gs.get_current_node()
					gs.set_current_enemy(node.enemy_id)
					var bout := Bout.new(gs,db)
					while bout.method == "" and bout.turn < 80:
						take_turn(bout,mode)
					gs.current_condition = bout.health
					if not bout.won:
						break
					gs.apply_match_win(bout.enemy,bout.method=="Pinfall",bout.method,bout.rating())
					matches += 1
					if j == 0: openers += 1
					gs.advance_node()
					if gs.run_won:
						wins += 1
						break
					gs.heal_player(18 if j == 8 else 12)
					if mode == 3:
						improve(j)
					gs.advance_node()
			print(w.id," mode ",mode," opener ",openers," belts ",wins,"/",samples," mean wins ",float(matches)/samples)
	quit(1 if errors else 0)


func improve(j: int) -> void:
	if j == 0:
		gs.apply_manager(gs.get_manager_options()[0])
	if j == 2: gs.gear.append("Boots")
	if j == 6: gs.gear.append("Pads")
	var best := -1
	for i in gs.deck.size():
		var c: CardData = gs.deck[i]
		if c.damage and c.upgrade == "" and (best == -1 or c.cost < gs.deck[best].cost):
			best = i
	if best >= 0:
		gs.deck[best] = gs.deck[best].upgraded("Power")


func check(b: Bout) -> void:
	checks += 1
	var seen := {}
	for zone in [b.hand, b.draw_pile, b.discard_pile, b.exhaust_pile]:
		for c in zone:
			var key = c.get_instance_id()
			if seen.has(key) or not ids.has(key):
				errors += 1
			seen[key] = 1
	if seen.size() != gs.deck.size() or b.resolving != null:
		errors += 1


func take_turn(b: Bout, mode: int) -> void:
	turns += 1
	for step in 50:
		if b.method != "":
			return
		if b.cover >= 0 and (mode >= 2 or (mode == 0 and bot.randf() < 0.5)):
			b.free_cover()
			if tracking: check(b)
			continue
		var pick := -1
		var best := -1.0
		for i in b.hand.size():
			var c := b.hand[i]
			if not b.can_play(c):
				continue
			if mode and c.is_pin and (mode == 1 or b.pin_chance() < 50):
				continue
			var score := 10000.0 if not b.cost(c) else (b.damage(c)*100.0 + c.block*2 + c.momentum_gain + c.heat_gain*0.01)/b.cost(c)
			if c.is_pin: score = 5000
			if mode == 0: score = bot.randf()
			if score > best:
				best = score
				pick = i
		if pick < 0:
			break
		var before := Vector2i(-b.foe,b.block)
		if not b.play(pick): errors += 1
		totals += Vector2i(-b.foe,b.block) - before
		if tracking: check(b)
	if b.method == "":
		b.end_turn()
		if tracking: check(b)
