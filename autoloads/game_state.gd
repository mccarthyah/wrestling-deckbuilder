extends Node

signal run_state_changed

const MATCH_COUNT := 10
const RULES := {
	"Standard": "Win by pin, submission or KO.",
	"No DQ": "Dirty moves are legal. No referee penalties.",
	"Technical": "Holds can force a tap at 35% condition instead of 20%.",
	"Falls Anywhere": "Covers gain 10 points. Ropes and ringside cannot break the count.",
	"Strong Style": "Both sides deal 2 more damage on hits.",
	"Championship": "The champion starts with 3 Momentum. Take the belt!",
}
var chosen_seed := -1
var run_seed := 0
var next_heat := 0
var gear: Array[String] = []
var submissions := 0
var stars := 0
var last_rating := 0
var best_wins := 0
var muted := false
var gold_attire := false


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
var pending_rewards: bool = false
var last_match_was_win: bool = false
var last_match_pin: bool = false
var last_match_flavor: String = ""

# Between-match modifiers (managers/perks-lite)
var manager_name: String = ""
var manager_bonus: String = ""
var bonus_max_stamina: int = 0
var bonus_start_momentum: int = 0
var bonus_start_heat: int = 0

# Stats
var total_damage_dealt: int = 0
var total_pins: int = 0
var total_matches: int = 0


func reset_all() -> void:
	next_heat = 0
	gear.clear()
	submissions = 0
	stars = 0
	last_rating = 0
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


func start_new_run(wrestler: WrestlerData, seed_value: int = -1) -> void:
	reset_all()
	run_seed = seed_value if seed_value >= 0 else randi()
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


func stream(channel: String, index := -1) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([run_seed, channel, current_node_index if index < 0 else index])
	return rng


func _build_run_map() -> void:
	run_nodes.clear()
	var formats := ["Standard", "Technical", "No DQ", "Standard", "Falls Anywhere",
		"Strong Style", "Technical", "No DQ", "Falls Anywhere", "Championship"]
	var rng := stream("map", 0)
	var previous := ""
	for i in MATCH_COUNT:
		var tier := int([1,1,2,2,2,3,3,3,3,4][i])
		var pool := EnemyData.get_enemies_for_tier(tier)
		CardDB.shuffle(pool, rng)
		if pool[0].id == previous and pool.size() > 1:
			pool.append(pool.pop_front())
		previous = pool[0].id
		var label := "Bout %02d   /   %s" % [i + 1, formats[i]]
		var node := {"type":"match", "label":label, "tier":tier, "rules":formats[i], "enemy_id":previous}
		if tier in [2, 3]:
			node.type = "match_choice"
			node.enemy_ids = [previous, pool[1].id]
		run_nodes.append(node)
		if i < MATCH_COUNT - 1:
			run_nodes.append({"type":"locker_room","label":"Locker Room","tier":tier,"big_heal":i == MATCH_COUNT - 2})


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


func apply_match_win(enemy: EnemyData, was_pin: bool, method := "", rating := 1) -> void:
	last_match_flavor = method
	last_rating = rating
	stars += rating
	if method == "Submission":
		submissions += 1
	next_heat = 0
	matches_won += 1
	total_matches += 1
	last_match_was_win = true
	last_match_pin = was_pin
	if was_pin:
		total_pins += 1
	pending_rewards = true
	# Small heal after win
	var heal_amount := (5 if enemy.tier >= 3 else 4) + rating + (3 if manager_bonus == "recovery" else 0)
	current_condition = mini(max_condition, current_condition + heal_amount)


func apply_match_loss() -> void:
	total_matches += 1
	last_match_was_win = false
	run_lost = true
	run_active = false


func add_card_to_deck(card: CardData) -> void:
	if card:
		deck.append(card.clone_card())
		pending_rewards = false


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
	return "Match %d/%d won" % [matches_won, MATCH_COUNT]


func get_manager_options() -> Array[Dictionary]:
	var options: Array[Dictionary] = [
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
		{"name":"Doc Quinn","bonus":"recovery","description":"Recover 3 more condition after every win."},
		{"name":"The Scout","bonus":"read","description":"Start each match with 8 Block."},
		{"name":"Fast Eddie","bonus":"sprint","description":"Start turn one with 1 extra Stamina."},
		{"name":"The Closer","bonus":"cover","description":"+8 percentage points to your pin attempts."},
		{"name":"Maya Lock","bonus":"hold","description":"Submissions deal 3 extra damage."},
		{"name":"The Showman","bonus":"show","description":"Signatures add 20 Heat."},
		{"name":"Ringside Rita","bonus":"guard","description":"Reversals grant 3 extra Block."},
	]
	CardDB.shuffle(options, stream("managers"))
	return options.slice(0, 3)


func apply_manager(choice: Dictionary) -> void:
	if manager_name != "":
		return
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

func opponent_condition(rival: EnemyData) -> int:
	return rival.max_condition + 3 * maxi(0, matches_won - 1)

# Checkpoints are taken on entering the map. Retrying a node restores its
# original choices and RNG streams, including the unspent Study Tape bonus.
var save_path := "user://ropebreak_v1.json"
var save_error := ""
const FIELDS := ["current_node_index","matches_won","total_matches","current_condition",
	"max_condition","bonus_start_momentum","bonus_start_heat","next_heat",
	"manager_name","manager_bonus","total_damage_dealt","total_pins","submissions","stars"]

func checkpoint() -> bool:
	best_wins = maxi(best_wins, matches_won)
	var data := {"version":1, "best":best_wins, "active":run_active, "gold":gold_attire}
	if run_active:
		data.wrestler = selected_wrestler.archetype
		data.seed = run_seed
		data.gear = gear
		data.deck = []
		for c in deck:
			data.deck.append([c.id, c.upgrade])
		for key in FIELDS:
			data[key] = get(key)
	save_error = ""
	var file := FileAccess.open(save_path + ".new", FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(data))
		file.flush()
		var valid := file.get_error() == OK
		file.close()
		if valid and DirAccess.rename_absolute(ProjectSettings.globalize_path(save_path + ".new"), ProjectSettings.globalize_path(save_path)) == OK:
			return true
	save_error = "Could not save the checkpoint."
	return false


func load_checkpoint(restore := false) -> bool:
	if not FileAccess.file_exists(save_path):
		return false
	var data = JSON.parse_string(FileAccess.get_file_as_string(save_path))
	if not data is Dictionary or data.get("version") != 1:
		return false
	best_wins = clampi(int(data.get("best",0)),0,MATCH_COUNT)
	gold_attire = best_wins == MATCH_COUNT and data.get("gold",false) == true
	if not data.get("active",false) or not data.get("deck") is Array or not data.get("gear") is Array:
		return false
	if not data.get("wrestler") in ["heel","technician","high_flyer","powerhouse"] or not data.has("seed"):
		return false
	for key in FIELDS:
		if not data.has(key) or typeof(data[key]) != typeof(get(key)) and not (get(key) is int and data[key] is float):
			return false
	if data.current_node_index < 0 or data.current_node_index >= MATCH_COUNT*2-1 or data.deck.size() < 8:
		return false
	var restored: Array[CardData] = []
	for item in data.deck:
		if not item is Array or item.size() != 2 or not CardDB.cards.has(item[0]) or not item[1] in ["","Flow","Power"]:
			return false
		var c := CardDB.get_card(item[0])
		if item[1] != "":
			c = c.upgraded(item[1])
		if c == null:
			return false
		restored.append(c)
	for piece in data.gear:
		if piece not in ["Tape","Boots","Pads"]:
			return false
	if restore:
		start_new_run(WrestlerData.get_by_archetype(data.wrestler), int(data.seed))
		deck = restored
		gear.assign(data.gear)
		for key in FIELDS:
			set(key, int(data[key]) if get(key) is int else data[key])
		pending_rewards = get_current_node().type == "locker_room"
	return true
