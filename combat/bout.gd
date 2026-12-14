class_name Bout
extends RefCounted

# Synchronous rules. Presentation can animate the resulting events at any speed.
const HAND_SIZE := 5
const EFFECT_LIMIT := 100
var hand: Array[CardData] = []
var draw_pile: Array[CardData] = []
var discard_pile: Array[CardData] = []
var exhaust_pile: Array[CardData] = []
var resolving: CardData
var enemy: EnemyData
var deck_rng: RandomNumberGenerator
var ai_rng: RandomNumberGenerator
var roll_rng: RandomNumberGenerator
var rules: String
var gear: Array
var manager: String
var turn := 0
var health: int
var maximum: int
var foe: int
var foe_max: int
var stamina: int
var base_stamina: int
var heat: int
var momentum: int
var threshold := 7
var enemy_momentum: int
var block := 0
var guard := 0
var weak := 0
var exposed := 0
var vulnerable := 0
var pumped := 0
var foe_weak := 0
var foe_exposed := 0
var foe_vulnerable := 0
var stunned := 0
var downed := false
var spirit := false
var position := "Centre"
var injuries := {"Head":0, "Torso":0, "Arms":0, "Legs":0}
var warnings := 0
var distracted := false
var previous := ""
var last_intents: Array[String] = []
var intent: Dictionary
var method := ""
var won := false
var cover := -1
var attempted := false
var damage_dealt := 0
var near_falls := 0
var combos := 0
var variety := {}
var events: Array[String] = []
var _db
var _effects: Array[Callable] = []
var _busy := false
var _stamina_penalty := 0

func _init(run, db) -> void:
	_db = db
	deck_rng = run.stream("deck")
	ai_rng = run.stream("opponent")
	roll_rng = run.stream("counts")
	rules = run.get_current_node().get("rules","Standard")
	gear = run.gear.duplicate()
	manager = run.manager_bonus
	maximum = run.max_condition
	health = run.current_condition
	base_stamina = run.selected_wrestler.max_stamina + run.bonus_max_stamina
	heat = clampi(run.bonus_start_heat + run.next_heat, 0, 100)
	momentum = run.bonus_start_momentum
	enemy = run.current_enemy if run.current_enemy != null else EnemyData.get_enemy("rookie_reynolds")
	foe_max = run.opponent_condition(enemy)
	foe = foe_max
	enemy_momentum = 3 if rules == "Championship" else enemy.base_momentum
	for card in run.deck:
		draw_pile.append(card.clone_card())
		if card.is_finisher:
			threshold = card.finisher_threshold
	db.shuffle(draw_pile, deck_rng)
	_start_turn()


func enqueue(effect: Callable) -> void:
	_effects.append(effect)
	if _busy:
		return
	_busy = true
	var count := 0
	while not _effects.is_empty() and count < EFFECT_LIMIT:
		var next: Callable = _effects.pop_front()
		next.call()
		count += 1
	if not _effects.is_empty():
		_effects.clear()
		events.append("Trigger loop stopped at 100 effects.")
	_busy = false


func _draw(count: int) -> void:
	for i in count:
		if draw_pile.is_empty():
			if discard_pile.is_empty():
				return
			draw_pile.assign(discard_pile)
			discard_pile.clear()
			_db.shuffle(draw_pile, deck_rng)
		hand.append(draw_pile.pop_back())


func _start_turn() -> void:
	turn += 1
	stamina = base_stamina - _stamina_penalty
	_stamina_penalty = 0
	block = 0
	if turn == 1:
		if manager == "read":
			block += 8
		if manager == "sprint":
			stamina += 1
		if "Pads" in gear:
			block += 5
	downed = false
	attempted = false
	previous = ""
	distracted = false
	cover = -1
	_draw(HAND_SIZE)
	intent = _choose_intent()


func _choose_intent() -> Dictionary:
	var options: Array[Dictionary] = []
	var weights := PackedFloat32Array()
	for move in enemy.moves:
		if move.is_finisher and enemy_momentum < move.finisher_threshold:
			continue
		var weight := float(move.weight)
		if move.is_pin:
			if health > maximum * 0.55 and exposed == 0:
				continue
			weight += enemy_pin() * 0.48
		if move.is_finisher:
			weight += 40
		if move.block > 0 and foe < foe_max * 0.4:
			weight *= 1.65
		if move.heal and foe >= foe_max:
			weight *= 0.2
		if move.submission_damage and (vulnerable or exposed):
			weight *= 2.8
		if move.damage >= health:
			weight *= 2.5
		match enemy.ai_style:
			"technical":
				if move.type == "Submission" or move.apply_weak:
					weight *= 1.6
			"aerial":
				if move.type == "Aerial":
					weight *= 1.8
			"dirty":
				if move.type == "Dirty":
					weight *= 1.7
			"powerhouse", "aggressive":
				weight += move.damage * 0.65
		if not last_intents.is_empty() and move.name == last_intents.back():
			weight *= 0.08
		elif move.name in last_intents:
			weight *= 0.55
		options.append(move)
		weights.append(weight)
	return options[ai_rng.rand_weighted(weights)]


func cost(c: CardData) -> int:
	if previous == "body_slam" and c.id in ["elbow_drop_strike","diving_elbow"]:
		return maxi(0, c.cost - 1)
	return c.cost


func required(c: CardData = null) -> int:
	var base := c.finisher_threshold if c else threshold
	return base - (2 if previous == "superkick" else 0)


func can_play(c: CardData) -> bool:
	if method != "" or _busy or not hand.has(c) or cost(c) > stamina:
		return false
	if c.is_pin:
		return not attempted and cover < 0
	return not c.is_finisher or momentum >= required(c)


func combo(c: CardData) -> String:
	if previous == "irish_whip" and c.id in ["clothesline","lariat"]:
		return "Rebound +7"
	if cost(c) < c.cost:
		return "Elbow -1 STA"
	if c.is_finisher and previous == "superkick":
		return "Setup -2 MOM"
	if previous == "taunt" and c.is_signature:
		return "Pop +20 Heat"
	if distracted and c.type == "Dirty" and not c.distracts_ref() and rules != "No DQ":
		return "Ref distracted"
	if c.id == "figure_four" and injuries.Legs > 0:
		return "Leg lock +6"
	return ""


func _heat_after(c: CardData) -> int:
	var bonus := 20 if c.is_signature and manager == "show" else 0
	if c.is_signature and previous == "taunt":
		bonus += 20
	return clampi(heat + c.heat_gain + bonus - c.heat_loss, 0, 100)


func damage(c: CardData) -> int:
	if c.damage <= 0:
		return 0
	var value := c.damage
	if c.submission_damage and (foe_vulnerable or foe_exposed or downed):
		value += c.submission_damage
	if c.type == "Submission" or c.submission_damage > 0:
		value += (3 if manager == "hold" else 0) + (2 if "Tape" in gear else 0)
	if c.target != "":
		value += injuries[c.target]
	if previous == "irish_whip" and c.id in ["clothesline","lariat"]:
		value += 7
	if c.id == "figure_four" and injuries.Legs:
		value += 6
	if downed:
		value += c.bonus_damage_if_downed
	if foe_vulnerable:
		value += c.bonus_damage_if_vulnerable
	if position == "Corner" and c.type == "Aerial":
		value += 4
	if position == "Ringside" and c.type == "Dirty":
		value += 3
	if position == "Ropes" and c.type == "Strike":
		value += 2
	if "Boots" in gear and c.type == "Strike":
		value += 1
	var new_heat := _heat_after(c)
	value += 2 if new_heat >= 80 else (1 if new_heat >= 50 else 0)
	if rules == "Strong Style":
		value += 2
	if weak:
		value = ceili(value * 0.75)
	if foe_vulnerable:
		value = ceili(value * 1.5)
	return value + (1 if pumped else 0)


func _gain(amount: int) -> void:
	# During a play, the card may also change the next finisher's requirement.
	if resolving == null and momentum < threshold and momentum + amount >= threshold:
		events.append("Finisher ready!")
	momentum = clampi(momentum + amount, 0, 10)


func play(index: int) -> bool:
	if index < 0 or index >= hand.size() or not can_play(hand[index]):
		return false
	events.clear()
	var was_ready := momentum >= required()
	resolving = hand.pop_at(index)
	stamina -= cost(resolving)
	cover = -1
	enqueue(_resolve.bind(resolving))
	if resolving.exhaust:
		exhaust_pile.append(resolving)
	else:
		discard_pile.append(resolving)
	previous = resolving.id
	resolving = null
	if not was_ready and momentum >= required() and method.is_empty():
		events.append("Finisher ready!")
	return true


func _resolve(c: CardData) -> void:
	variety[c.id] = true
	if c.is_pin:
		_pin(pin_chance())
		return
	var chain := combo(c)
	if chain != "":
		combos += 1
		events.append(chain)
	if c.type == "Dirty" and not c.distracts_ref() and rules != "No DQ":
		if not distracted:
			warnings += 1
			events.append("Ref warning %d/3" % warnings)
			if warnings >= 3:
				method = "Disqualification"
				return
		distracted = false
	if c.distracts_ref():
		distracted = true
	var raw := damage(c)
	var dealt := mini(foe, maxi(0, raw - guard))
	guard = maxi(0, guard - raw)
	foe -= dealt
	damage_dealt += dealt
	events.append(c.card_name + ("  •  %d damage" % dealt if raw else ""))
	if dealt > 0 and c.target != "":
		injuries[c.target] = mini(3, injuries[c.target] + 1)
	if c.position != "":
		position = c.position
	block += c.block
	if c.type == "Reversal":
		block += (3 if manager == "guard" else 0) + (1 if heat >= 70 else 0)
	health = mini(maximum, health + c.heal)
	stamina += c.stamina_gain
	_draw(c.draw_cards)
	heat = clampi(_heat_after(c) + (5 if dealt >= 10 else 0) + (5 if c.apply_downed else 0), 0, 100)
	_gain(c.momentum_gain + (1 if pumped and raw else 0))
	pumped += c.apply_pumped
	foe_vulnerable += c.apply_vulnerable
	foe_weak += c.apply_weak
	foe_exposed += c.apply_exposed
	stunned += c.apply_stunned
	downed = downed or c.apply_downed
	if c.is_finisher:
		# Snapshot the cover odds while the finisher's momentum is still live.
		if not attempted:
			cover = mini(95, pin_chance(true) + (10 if c.cost == 3 else 0))
		momentum = 0
	_hurt(c.self_damage)
	if health <= 0:
		method = "Knockout"
	elif foe <= 0:
		method = "Knockout"
		won = true
	elif dealt and (c.type == "Submission" or c.submission_damage) and foe <= foe_max * tap_limit(c):
		method = "Submission"
		won = true


func tap_limit(c: CardData, preview := false) -> float:
	var limit := 0.35 if rules == "Technical" else 0.20
	if c.target != "" and injuries[c.target] >= (1 if preview else 2):
		limit += 0.08
	return limit


func pin_chance(finisher := false) -> int:
	var missing := 1.0 - float(foe) / foe_max
	var chance := int(missing * 42) + 2 * momentum + int(heat / 12.0)
	chance += 6 * foe_exposed + (7 if foe_vulnerable else 0) + (4 if stunned else 0)
	chance += 20 if downed else 0
	chance += 8 if manager == "cover" else 0
	chance += 18 if finisher else 0
	chance += 10 if rules == "Falls Anywhere" else (-15 if position in ["Ropes","Ringside"] else 0)
	if missing < 0.35 and not finisher:
		chance = mini(5, chance)
	return clampi(chance, 1, 95)


func free_cover() -> bool:
	if cover < 0 or method != "" or attempted:
		return false
	events.clear()
	_pin(cover)
	return true


func _pin(chance: int) -> void:
	cover = -1
	attempted = true
	if roll_rng.randi_range(1, 100) <= chance:
		method = "Pinfall"
		won = true
		events.append("Three! Pinfall")
	else:
		near_falls += 1
		heat = mini(100, heat + 10)
		enemy_momentum = mini(10, enemy_momentum + 1)
		downed = false
		foe_exposed += 2
		events.append("Kickout! +10 Heat. Opponent exposed.")


func enemy_pin() -> int:
	var chance := int((1.0 - float(health) / maximum) * 36) + 3 * enemy_momentum + exposed * 8
	chance += (8 if vulnerable else 0) - (5 if heat >= 60 else 0)
	chance += 10 if rules == "Falls Anywhere" else (-15 if position in ["Ropes","Ringside"] else 0)
	return clampi(chance, 3, 90)


func incoming() -> int:
	if stunned or not intent.damage:
		return 0
	var amount: int = intent.damage
	if vulnerable or exposed:
		amount += intent.submission_damage
	if vulnerable:
		amount = ceili(amount * 1.5)
	if foe_weak:
		amount = ceili(amount * 0.75)
	return amount + (2 if enemy.tier == 4 else 0) + (2 if rules == "Strong Style" else 0)


func _hurt(amount: int) -> void:
	health = maxi(0, health - amount)
	if not spirit and health > 0 and health <= maximum * 0.25:
		spirit = true
		heat = mini(100, heat + 15)
		_gain(2)
		events.append("Fighting spirit! +2 Momentum, +15 Heat")


func reaction_cards() -> Array[int]:
	var result: Array[int] = []
	if not stunned and (incoming() > block or intent.is_pin):
		for i in hand.size():
			if hand[i].type == "Reversal" and can_play(hand[i]):
				result.append(i)
	return result


func end_turn(reaction := -1) -> bool:
	if method != "" or _busy:
		return false
	if reaction != -1 and not reaction_cards().has(reaction):
		return false
	events.clear()
	if reaction != -1:
		play(reaction)
		if method != "":
			return true
	discard_pile.append_array(hand)
	hand.clear()
	cover = -1
	guard = 0
	var hit := maxi(0, incoming() - block)
	var odds := enemy_pin()
	# Expire modifiers only after the affected action's damage/odds are known.
	vulnerable = maxi(0, vulnerable - 1)
	exposed = maxi(0, exposed - 1)
	weak = maxi(0, weak - 1)
	pumped = maxi(0, pumped - 1)
	foe_vulnerable = maxi(0, foe_vulnerable - 1)
	foe_exposed = maxi(0, foe_exposed - 1)
	foe_weak = maxi(0, foe_weak - 1)
	if stunned:
		stunned -= 1
		events.append("Opponent stunned. Turn skipped.")
	else:
		last_intents.append(intent.name)
		if last_intents.size() > 2:
			last_intents.pop_front()
		if intent.is_pin:
			if reaction == -1 and roll_rng.randi_range(1,100) <= odds:
				method = "Pinfall"
				events.append("Pinned!")
			else:
				near_falls += 1
				heat = mini(100, heat + 12)
				_gain(1)
				events.append("You kick out! +12 Heat, +1 Momentum")
		else:
			_hurt(hit)
			events.append("%s   •   %d taken" % [intent.name, hit])
			if health <= 0:
				method = "Knockout"
			guard = intent.block
			foe = mini(foe_max, foe + intent.heal)
			vulnerable += intent.apply_vulnerable
			weak += intent.apply_weak
			exposed += intent.apply_exposed
			_stamina_penalty = intent.apply_stunned
			if intent.apply_downed:
				vulnerable += 1
				exposed += 1
			enemy_momentum = 0 if intent.is_finisher else mini(10, enemy_momentum + intent.momentum_gain)
			# Negative heat_gain = dirty/cheap heat (drains crowd goodwill).
			# Positive heat_gain = opponent works the crowd (contests player heat).
			if intent.heat_gain < 0:
				heat = maxi(0, heat - ceili(absf(intent.heat_gain) * 0.4))
			elif intent.heat_gain > 0:
				heat = maxi(0, heat - ceili(intent.heat_gain * 0.2))
	if method == "":
		_start_turn()
	return true


func rating() -> int:
	return clampi(1 + int(variety.size() >= 5) + int(heat >= 55) + int(combos > 0) + int(near_falls > 0 or method in ["Pinfall","Submission"]), 1, 5)
