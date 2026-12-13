extends Node

signal run_state_changed

const STARTING_CONDITION_BONUS := 0

var selected_wrestler: WrestlerData = null
var deck: Array[CardData] = []
var max_condition: int = 60
var current_condition: int = 60
var run_active: bool = false
var run_won: bool = false
var run_lost: bool = false

# Map / progression
var current_node_index: int = 0
var run_nodes: Array[Dictionary] = []
var current_enemy: EnemyData = null
var matches_won: int = 0
var last_reward_cards: Array[CardData] = []
var pending_rewards: bool = false
var last_match_was_win: bool = false
var last_match_pin: bool = false
var last_match_flavor: String = ""

# Between-match modifiers (managers/perks-lite)
var manager_name: String = ""
var manager_bonus: String = "" # "momentum", "heal", "heat", "stamina"
var bonus_max_stamina: int = 0
var bonus_start_momentum: int = 0
var bonus_start_heat: int = 0

# Stats
var total_damage_dealt: int = 0
var total_pins: int = 0
var total_matches: int = 0


func reset_all() -> void:
	selected_wrestler = null
	deck.clear()
	max_condition = 60
	current_condition = 60
	run_active = false
	run_won = false
	run_lost = false
	current_node_index = 0
	run_nodes.clear()
	current_enemy = null
	matches_won = 0
	last_reward_cards.clear()
	pending_rewards = false
	last_match_was_win = false
	last_match_pin = false
	last_match_flavor = ""
	manager_name = ""
	manager_bonus = ""
	bonus_max_stamina = 0
	bonus_start_momentum = 0
	bonus_start_heat = 0
	total_damage_dealt = 0
	total_pins = 0
	total_matches = 0


func start_new_run(wrestler: WrestlerData) -> void:
	reset_all()
	selected_wrestler = wrestler
	max_condition = wrestler.max_condition
	current_condition = max_condition
	bonus_start_momentum = wrestler.starting_momentum
	bonus_start_heat = wrestler.starting_heat

	# Build starter deck
	deck.clear()
	var starter_ids := CardDB.get_starter_deck(wrestler.archetype)
	for cid in starter_ids:
		var c := CardDB.get_card(cid)
		if c:
			deck.append(c)
	# Add signature and finisher
	var sig := CardDB.get_card(CardDB.get_signature_id(wrestler.archetype))
	if sig:
		deck.append(sig)
	var fin := CardDB.get_card(CardDB.get_finisher_id(wrestler.archetype))
	if fin:
		deck.append(fin)

	_build_run_map()
	run_active = true
	current_node_index = 0
	run_state_changed.emit()


func _build_run_map() -> void:
	run_nodes.clear()
	var rng := RandomNumberGenerator.new()
	rng.randomize()

	# Node 0: opener (tier 1) - random of 2
	var t1 := EnemyData.get_enemies_for_tier(1)
	t1.shuffle()
	run_nodes.append({
		"type": "match",
		"label": "Opening Match",
		"enemy_id": t1[0].id,
		"tier": 1,
	})

	# Node 1: locker room
	run_nodes.append({
		"type": "locker_room",
		"label": "Locker Room",
		"tier": 1,
	})

	# Node 2: midcard choice (tier 2)
	var t2 := EnemyData.get_enemies_for_tier(2)
	t2.shuffle()
	var t2_options: Array[String] = []
	for e in t2:
		t2_options.append(e.id)
	run_nodes.append({
		"type": "match_choice",
		"label": "Midcard Match",
		"enemy_ids": t2_options.slice(0, min(2, t2_options.size())),
		"tier": 2,
	})

	# Node 3: locker room
	run_nodes.append({
		"type": "locker_room",
		"label": "Locker Room",
		"tier": 2,
	})

	# Node 4: main event (tier 3) - choice
	var t3 := EnemyData.get_enemies_for_tier(3)
	t3.shuffle()
	var t3_options: Array[String] = []
	for e in t3:
		t3_options.append(e.id)
	run_nodes.append({
		"type": "match_choice",
		"label": "Main Event",
		"enemy_ids": t3_options.slice(0, min(2, t3_options.size())),
		"tier": 3,
	})

	# Node 5: locker room (big)
	run_nodes.append({
		"type": "locker_room",
		"label": "Championship Locker Room",
		"tier": 3,
		"big_heal": true,
	})

	# Node 6: champion
	var t4 := EnemyData.get_enemies_for_tier(4)
	run_nodes.append({
		"type": "match",
		"label": "Championship Match",
		"enemy_id": t4[0].id if t4.size() > 0 else "the_immortal",
		"tier": 4,
	})


func get_current_node() -> Dictionary:
	if current_node_index >= 0 and current_node_index < run_nodes.size():
		return run_nodes[current_node_index]
	return {}


func advance_node() -> void:
	current_node_index += 1
	if current_node_index >= run_nodes.size():
		# Completed all nodes - win the run
		run_won = true
		run_active = false
	run_state_changed.emit()


func set_current_enemy(enemy_id: String) -> void:
	current_enemy = EnemyData.get_enemy(enemy_id)


func apply_match_win(enemy: EnemyData, was_pin: bool) -> void:
	matches_won += 1
	total_matches += 1
	last_match_was_win = true
	last_match_pin = was_pin
	if was_pin:
		total_pins += 1
	pending_rewards = true
	# Small heal after win
	var heal_amount := 6
	if enemy.tier >= 3:
		heal_amount = 10
	current_condition = mini(max_condition, current_condition + heal_amount)


func apply_match_loss() -> void:
	total_matches += 1
	last_match_was_win = false
	run_lost = true
	run_active = false


func add_card_to_deck(card: CardData) -> void:
	if card:
		deck.append(card.clone_card())


func remove_card_from_deck(index: int) -> void:
	if index >= 0 and index < deck.size():
		deck.remove_at(index)


func heal_player(amount: int) -> void:
	current_condition = mini(max_condition, current_condition + amount)


func get_deck_summary() -> Dictionary:
	var counts: Dictionary = {}
	for c in deck:
		var t: String = c.type
		counts[t] = int(counts.get(t, 0)) + 1
	return counts


func get_run_progress_text() -> String:
	return "Match %d/%d won" % [matches_won, 4]


func get_manager_options() -> Array[Dictionary]:
	return [
		{
			"name": "Coach Iron",
			"bonus": "heal",
			"description": "A grizzled trainer. Heal +8 max condition and restore 8 now.",
		},
		{
			"name": "Mouthpiece Marty",
			"bonus": "heat",
			"description": "A hype man. Start every match with +15 Crowd Heat.",
		},
		{
			"name": "The Strategist",
			"bonus": "momentum",
			"description": "A cunning manager. Start every match with +2 Momentum.",
		},
	]


func apply_manager(choice: Dictionary) -> void:
	manager_name = str(choice.get("name", ""))
	manager_bonus = str(choice.get("bonus", ""))
	match manager_bonus:
		"heal":
			max_condition += 8
			current_condition = mini(max_condition, current_condition + 8)
		"heat":
			bonus_start_heat += 15
		"momentum":
			bonus_start_momentum += 2
