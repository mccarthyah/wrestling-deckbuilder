extends Node

var cards: Dictionary = {}

func _ready() -> void:
	_register_all_cards()
	_register_expansion()


func get_card(id: String) -> CardData:
	if cards.has(id):
		return (cards[id] as CardData).clone_card()
	push_warning("CardDB: unknown card id: %s" % id)
	return null


func get_cards_by_ids(ids: Array) -> Array[CardData]:
	var result: Array[CardData] = []
	for id in ids:
		var c := get_card(str(id))
		if c:
			result.append(c)
	return result


func get_reward_pool(archetype: String = "", include_signatures: bool = false) -> Array[CardData]:
	var pool: Array[CardData] = []
	for id in cards.keys():
		var c: CardData = cards[id]
		if c.rarity == "starter":
			continue
		if c.is_finisher:
			continue
		if c.is_signature and not include_signatures:
			# signatures only appear for matching archetype
			if c.archetype != "" and c.archetype != archetype:
				continue
			# allow matching signature as rare reward
		if c.archetype != "" and c.archetype != archetype:
			continue
		pool.append(c.clone_card())
	return pool


func get_random_rewards(count: int, archetype: String, rng: RandomNumberGenerator, tier: int = 1, deck: Array = []) -> Array[CardData]:
	if count <= 0:
		return []
	var pool := get_reward_pool(archetype, true)
	var owned := {}
	for card in deck:
		owned[card.id] = owned.get(card.id, 0) + 1
	# weight by rarity
	var weighted: Array[CardData] = []
	for c in pool:
		if owned.get(c.id, 0) >= 2:
			continue
		var copies := 1
		match c.rarity:
			"common":
				copies = maxi(2, 6 - tier)
			"uncommon":
				copies = 3
			"rare":
				copies = tier
			"signature":
				copies = 2
		for i in copies:
			weighted.append(c)
	shuffle(weighted, rng)
	var picks: Array[CardData] = []
	var seen: Dictionary = {}
	for c in weighted:
		if seen.has(c.id):
			continue
		picks.append(c.clone_card())
		seen[c.id] = true
		if picks.size() >= count:
			break
	return picks


func get_starter_deck(archetype: String) -> Array[String]:
	# Ten core moves plus the signature and finisher.
	var base: Array[String] = [
		"jab", "jab", "jab",
		"body_slam", "body_slam",
		"guard", "guard",
		"go_for_pin",
		"taunt",
		"dropkick",
	]
	match archetype:
		"powerhouse":
			return [
				"jab", "jab",
				"big_boot",
				"body_slam",
				"clubberin",
				"guard",
				"go_for_pin",
				"taunt",
				"power_slam",
				"gutwrench_suplex",
			]
		"high_flyer":
			return [
				"jab",
				"dropkick",
				"arm_drag",
				"crossbody",
				"plancha",
				"guard",
				"go_for_pin",
				"taunt",
				"play_to_crowd",
				"springboard",
			]
		"technician":
			return [
				"jab",
				"body_slam",
				"arm_drag",
				"headlock",
				"guard", "jab",
				"go_for_pin",
				"taunt",
				"wrist_control",
				"single_leg",
			]
		"heel":
			return [
				"jab",
				"body_slam",
				"chop",
				"eye_poke",
				"guard",
				"go_for_pin",
				"taunt",
				"cheap_shot",
				"ref_distract",
				"clothesline",
			]
	return base


func get_signature_id(archetype: String) -> String:
	match archetype:
		"powerhouse":
			return "powerbomb_sig"
		"high_flyer":
			return "top_rope_frankensteiner"
		"technician":
			return "snap_suplex_chain"
		"heel":
			return "exposed_turnbuckle"
	return "spinebuster"


func get_finisher_id(archetype: String) -> String:
	match archetype:
		"powerhouse":
			return "powerbomb_symphony"
		"high_flyer":
			return "four_fifty_splash"
		"technician":
			return "sharpshooter"
		"heel":
			return "rope_hung_stunner"
	return "big_lariat_finisher"


func make_card(p: Dictionary) -> CardData:
	var c := CardData.new()
	for k in p.keys():
		if k in c:
			c.set(k, p[k])
	return c


func _reg(p: Dictionary) -> void:
	var c := make_card(p)
	cards[c.id] = c


func _register_all_cards() -> void:
	# ---- STRIKES ----
	_reg({
		"id": "jab",
		"card_name": "Jab",
		"type": "Strike",
		"cost": 1,
		"damage": 5,
		"momentum_gain": 1,
		"rarity": "starter",
		"description": "Deal 5 damage. Gain 1 Momentum.",
		"flavor_text": "A quick shot to keep the opponent honest.",
	})
	_reg({
		"id": "chop",
		"card_name": "Knife-Edge Chop",
		"type": "Strike",
		"cost": 1,
		"damage": 4,
		"heat_gain": 10,
		"momentum_gain": 1,
		"rarity": "common",
		"description": "Deal 4 damage. Gain 10 Crowd Heat and 1 Momentum.",
		"flavor_text": "WOOOOO!",
	})
	_reg({
		"id": "big_boot",
		"card_name": "Big Boot",
		"type": "Strike",
		"cost": 1,
		"damage": 7,
		"momentum_gain": 1,
		"rarity": "common",
		"archetype": "powerhouse",
		"description": "Deal 7 damage. Gain 1 Momentum.",
		"flavor_text": "A size-15 answer to bad decisions.",
	})
	_reg({
		"id": "haymaker",
		"card_name": "Haymaker",
		"type": "Strike",
		"cost": 2,
		"damage": 13,
		"apply_weak": 1,
		"momentum_gain": 1,
		"rarity": "uncommon",
		"description": "Deal 13 damage. Apply 1 Weak. Gain 1 Momentum.",
		"flavor_text": "A wild swing that rattles the jaw.",
	})
	_reg({
		"id": "lariat",
		"card_name": "Lariat",
		"type": "Strike",
		"cost": 2,
		"damage": 12,
		"momentum_gain": 2,
		"rarity": "common",
		"description": "Deal 12 damage. Gain 2 Momentum.",
		"flavor_text": "Turn them inside out.",
	})
	_reg({
		"id": "superkick",
		"card_name": "Superkick",
		"type": "Strike",
		"cost": 2,
		"damage": 11,
		"momentum_gain": 2,
		"heat_gain": 10,
		"rarity": "uncommon",
		"description": "Deal 11 damage. Gain 2 Momentum and 10 Crowd Heat.",
		"flavor_text": "Right on the chin. The crowd feels it.",
	})
	_reg({
		"id": "clubberin",
		"card_name": "Clubberin' Blows",
		"type": "Strike",
		"cost": 1,
		"damage": 4,
		"block": 4,
		"momentum_gain": 1,
		"rarity": "common",
		"archetype": "powerhouse",
		"description": "Deal 4 damage. Gain 4 Block. Gain 1 Momentum.",
		"flavor_text": "Corner-mounted and relentless.",
	})
	_reg({
		"id": "elbow_drop_strike",
		"card_name": "Discus Elbow",
		"type": "Strike",
		"cost": 1,
		"damage": 8,
		"rarity": "common",
		"description": "Deal 8 damage.",
		"flavor_text": "Simple. Stiff. Effective.",
	})

	# ---- GRAPPLES ----
	_reg({
		"id": "body_slam",
		"card_name": "Body Slam",
		"type": "Grapple",
		"cost": 1,
		"damage": 6,
		"momentum_gain": 1,
		"rarity": "starter",
		"description": "Deal 6 damage. Gain 1 Momentum.",
		"flavor_text": "The bread and butter of the squared circle.",
	})
	_reg({
		"id": "suplex",
		"card_name": "Vertical Suplex",
		"type": "Grapple",
		"cost": 2,
		"damage": 10,
		"momentum_gain": 2,
		"rarity": "common",
		"description": "Deal 10 damage. Gain 2 Momentum.",
		"flavor_text": "Hang them in the air. Let the crowd count it.",
	})
	_reg({
		"id": "gutwrench_suplex",
		"card_name": "Gutwrench Suplex",
		"type": "Grapple",
		"cost": 2,
		"damage": 12,
		"momentum_gain": 1,
		"rarity": "common",
		"archetype": "powerhouse",
		"description": "Deal 12 damage. Gain 1 Momentum.",
		"flavor_text": "Pure power on display.",
	})
	_reg({
		"id": "backbreaker",
		"card_name": "Backbreaker",
		"type": "Grapple",
		"cost": 2,
		"damage": 9,
		"apply_vulnerable": 2,
		"rarity": "uncommon",
		"description": "Deal 9 damage. Apply 2 Vulnerable.",
		"flavor_text": "Bend them the wrong way.",
	})
	_reg({
		"id": "power_slam",
		"card_name": "Powerslam",
		"type": "Grapple",
		"cost": 1,
		"damage": 7,
		"bonus_damage_if_vulnerable": 5,
		"rarity": "uncommon",
		"archetype": "powerhouse",
		"description": "Deal 7 damage. If the target is Vulnerable, deal 5 more.",
		"flavor_text": "Catch them mid-air and drive them down.",
	})
	_reg({
		"id": "spinebuster",
		"card_name": "Spinebuster",
		"type": "Grapple",
		"cost": 2,
		"damage": 11,
		"apply_exposed": 1,
		"momentum_gain": 1,
		"rarity": "uncommon",
		"description": "Deal 11 damage. Apply 1 Exposed. Gain 1 Momentum.",
		"flavor_text": "Plant them in the middle of the ring.",
	})
	_reg({
		"id": "ddt",
		"card_name": "DDT",
		"type": "Grapple",
		"cost": 2,
		"damage": 10,
		"apply_downed": true,
		"rarity": "rare",
		"description": "Deal 10 damage. Apply Downed.",
		"flavor_text": "Spike them head-first. Go for the cover!",
	})
	_reg({
		"id": "belly_to_belly",
		"card_name": "Belly-to-Belly",
		"type": "Grapple",
		"cost": 1,
		"damage": 7,
		"heat_gain": 5,
		"momentum_gain": 1,
		"rarity": "common",
		"description": "Deal 7 damage. Gain 1 Momentum and 5 Crowd Heat.",
		"flavor_text": "Overhead and into the canvas.",
	})
	_reg({
		"id": "snap_suplex_chain",
		"card_name": "Snap Suplex Chain",
		"type": "Signature",
		"cost": 2,
		"damage": 8,
		"block": 4,
		"draw_cards": 1,
		"momentum_gain": 2,
		"is_signature": true,
		"rarity": "signature",
		"archetype": "technician",
		"description": "Deal 8 damage. Gain 4 Block. Draw 1 card. Gain 2 Momentum.",
		"flavor_text": "One suplex is never enough for a technician.",
	})

	# ---- AERIAL ----
	_reg({
		"id": "dropkick",
		"card_name": "Dropkick",
		"type": "Aerial",
		"cost": 1,
		"damage": 6,
		"momentum_gain": 1,
		"rarity": "starter",
		"description": "Deal 6 damage. Gain 1 Momentum.",
		"flavor_text": "Textbook. Crisp. Crowd-pleasing.",
	})
	_reg({
		"id": "crossbody",
		"card_name": "Crossbody",
		"type": "Aerial",
		"cost": 1,
		"damage": 5,
		"block": 4,
		"momentum_gain": 1,
		"rarity": "common",
		"archetype": "high_flyer",
		"description": "Deal 5 damage. Gain 4 Block. Gain 1 Momentum.",
		"flavor_text": "Throw your whole body into it.",
	})
	_reg({
		"id": "plancha",
		"card_name": "Plancha",
		"type": "Aerial",
		"cost": 1,
		"damage": 4,
		"draw_cards": 1,
		"heat_gain": 10,
		"rarity": "common",
		"archetype": "high_flyer",
		"description": "Deal 4 damage. Draw 1 card. Gain 10 Crowd Heat.",
		"flavor_text": "Over the top rope and into the highlight reel.",
	})
	_reg({
		"id": "diving_elbow",
		"card_name": "Diving Elbow",
		"type": "Aerial",
		"cost": 2,
		"damage": 10,
		"momentum_gain": 2,
		"heat_gain": 12,
		"rarity": "uncommon",
		"description": "Deal 10 damage. Gain 2 Momentum and 12 Crowd Heat.",
		"flavor_text": "Point to the sky. Drop the elbow.",
	})
	_reg({
		"id": "moonsault",
		"card_name": "Moonsault",
		"type": "Aerial",
		"cost": 2,
		"damage": 8,
		"momentum_gain": 3,
		"heat_gain": 18,
		"rarity": "rare",
		"description": "Deal 8 damage. Gain 3 Momentum and 18 Crowd Heat.",
		"flavor_text": "A picture-perfect backflip that brings the arena to its feet.",
	})
	_reg({
		"id": "springboard",
		"card_name": "Springboard Kick",
		"type": "Aerial",
		"cost": 1,
		"damage": 6,
		"momentum_gain": 1,
		"heat_gain": 6,
		"rarity": "common",
		"archetype": "high_flyer",
		"description": "Deal 6 damage. Gain 1 Momentum and 6 Crowd Heat.",
		"flavor_text": "Use the ropes. Defy gravity.",
	})
	_reg({
		"id": "top_rope_frankensteiner",
		"card_name": "Top-Rope Frankensteiner",
		"type": "Signature",
		"cost": 2,
		"damage": 12,
		"momentum_gain": 2,
		"heat_gain": 15,
		"apply_downed": true,
		"is_signature": true,
		"rarity": "signature",
		"archetype": "high_flyer",
		"description": "Deal 12 damage. Gain 2 Momentum and 15 Crowd Heat. Apply Downed.",
		"flavor_text": "A gravity-defying hurricanrana from the top turnbuckle.",
	})

	# ---- SUBMISSIONS ----
	_reg({
		"id": "headlock",
		"card_name": "Headlock",
		"type": "Submission",
		"cost": 1,
		"damage": 4,
		"apply_weak": 1,
		"rarity": "common",
		"description": "Deal 4 damage. Apply 1 Weak.",
		"flavor_text": "Slow it down. Grind them out.",
	})
	_reg({
		"id": "armbar",
		"card_name": "Armbar",
		"type": "Submission",
		"cost": 1,
		"damage": 5,
		"submission_damage": 5,
		"apply_vulnerable": 1,
		"rarity": "common",
		"description": "Deal 5 damage. Apply 1 Vulnerable. +5 vs Vulnerable, Exposed or Downed.",
		"flavor_text": "Bend the joint until they think about quitting.",
	})
	_reg({
		"id": "boston_crab",
		"card_name": "Boston Crab",
		"type": "Submission",
		"cost": 2,
		"damage": 8,
		"submission_damage": 8,
		"apply_weak": 1,
		"rarity": "uncommon",
		"description": "Deal 8 damage. Apply 1 Weak. Deals 8 extra damage if target is Vulnerable, Exposed or Downed.",
		"flavor_text": "Sit back and wrench the spine.",
	})
	_reg({
		"id": "sleeper_hold",
		"card_name": "Sleeper Hold",
		"type": "Submission",
		"cost": 2,
		"damage": 6,
		"apply_stunned": 1,
		"apply_weak": 1,
		"rarity": "uncommon",
		"description": "Deal 6 damage. Apply 1 Stunned and 1 Weak.",
		"flavor_text": "Fade to black.",
	})
	_reg({
		"id": "figure_four",
		"card_name": "Figure-Four Leglock",
		"type": "Submission",
		"cost": 3,
		"damage": 10,
		"submission_damage": 10,
		"apply_vulnerable": 2,
		"apply_weak": 2,
		"rarity": "rare",
		"description": "Deal 10 damage. Apply 2 Vulnerable and 2 Weak. Deals 10 extra damage if target is Vulnerable, Exposed or Downed.",
		"flavor_text": "The legs are tied in knots and the pain won't stop.",
	})
	_reg({
		"id": "single_leg",
		"card_name": "Single-Leg Takedown",
		"type": "Submission",
		"cost": 1,
		"damage": 4,
		"block": 4,
		"apply_exposed": 1,
		"rarity": "common",
		"archetype": "technician",
		"description": "Deal 4 damage. Gain 4 Block. Apply 1 Exposed.",
		"flavor_text": "Control the leg, control the match.",
	})

	# ---- REVERSALS / DEFENSE ----
	_reg({
		"id": "guard",
		"card_name": "Guard Up",
		"type": "Reversal",
		"cost": 1,
		"block": 6,
		"rarity": "starter",
		"description": "Gain 6 Block.",
		"flavor_text": "Hands up. Chin down.",
	})
	_reg({
		"id": "roll_out",
		"card_name": "Roll Out",
		"type": "Reversal",
		"cost": 1,
		"block": 4,
		"draw_cards": 1,
		"rarity": "common",
		"description": "Gain 4 Block. Draw 1 card.",
		"flavor_text": "Create some space and reset.",
	})
	_reg({
		"id": "rope_break",
		"card_name": "Rope Break",
		"type": "Reversal",
		"cost": 1,
		"block": 5,
		"heal": 3,
		"rarity": "common",
		"description": "Gain 5 Block. Heal 3 condition.",
		"flavor_text": "Grab the bottom rope! The ref forces the break.",
	})
	_reg({
		"id": "kick_out",
		"card_name": "Kick Out!",
		"type": "Reversal",
		"cost": 0,
		"block": 8,
		"momentum_gain": 1,
		"heat_gain": 10,
		"exhaust": true,
		"rarity": "uncommon",
		"description": "Gain 8 Block. Gain 1 Momentum and 10 Crowd Heat. Exhaust.",
		"flavor_text": "ONE! TWO!—NO! The crowd erupts!",
	})
	_reg({
		"id": "duck_and_weave",
		"card_name": "Duck and Weave",
		"type": "Reversal",
		"cost": 1,
		"block": 7,
		"momentum_gain": 1,
		"rarity": "uncommon",
		"description": "Gain 7 Block. Gain 1 Momentum.",
		"flavor_text": "Make them miss, then make them pay.",
	})
	_reg({
		"id": "counter_grapple",
		"card_name": "Counter Grapple",
		"type": "Reversal",
		"cost": 1,
		"block": 5,
		"damage": 5,
		"rarity": "uncommon",
		"description": "Gain 5 Block. Deal 5 damage.",
		"flavor_text": "Reverse the hold and turn the tables.",
	})
	_reg({
		"id": "second_wind",
		"card_name": "Second Wind",
		"type": "Reversal",
		"cost": 1,
		"block": 4,
		"stamina_gain": 1,
		"rarity": "rare",
		"description": "Gain 4 Block. Gain 1 Stamina.",
		"flavor_text": "Dig deep. The match isn't over.",
	})

	# ---- PSYCHOLOGY ----
	_reg({
		"id": "taunt",
		"card_name": "Taunt",
		"type": "Psychology",
		"cost": 0,
		"momentum_gain": 1,
		"heat_gain": 10,
		"rarity": "starter",
		"description": "Gain 1 Momentum and 10 Crowd Heat.",
		"flavor_text": "You know they want to see it.",
	})
	_reg({
		"id": "play_to_crowd",
		"card_name": "Play to the Crowd",
		"type": "Psychology",
		"cost": 1,
		"heat_gain": 20,
		"momentum_gain": 1,
		"block": 3,
		"rarity": "common",
		"description": "Gain 20 Crowd Heat, 1 Momentum, and 3 Block.",
		"flavor_text": "Cup your ear. Let the arena roar.",
	})
	_reg({
		"id": "intimidate",
		"card_name": "Intimidate",
		"type": "Psychology",
		"cost": 1,
		"apply_weak": 2,
		"heat_gain": 6,
		"rarity": "common",
		"description": "Apply 2 Weak. Gain 6 Crowd Heat.",
		"flavor_text": "One look is enough to make them hesitate.",
	})
	_reg({
		"id": "comeback_pose",
		"card_name": "Comeback Pose",
		"type": "Psychology",
		"cost": 1,
		"heal": 5,
		"heat_gain": 12,
		"momentum_gain": 1,
		"rarity": "uncommon",
		"description": "Heal 5 condition. Gain 12 Crowd Heat and 1 Momentum.",
		"flavor_text": "You Hulk up. Nothing can stop you now.",
	})
	_reg({
		"id": "trash_talk",
		"card_name": "Trash Talk",
		"type": "Psychology",
		"cost": 0,
		"heat_gain": 8,
		"draw_cards": 1,
		"exhaust": true,
		"rarity": "common",
		"description": "Gain 8 Crowd Heat. Draw 1 card. Exhaust.",
		"flavor_text": "Run your mouth. Back it up later.",
	})
	_reg({
		"id": "rally_the_fans",
		"card_name": "Rally the Fans",
		"type": "Psychology",
		"cost": 2,
		"heat_gain": 25,
		"momentum_gain": 2,
		"draw_cards": 1,
		"rarity": "rare",
		"description": "Gain 25 Crowd Heat, 2 Momentum. Draw 1 card.",
		"flavor_text": "The whole building is behind you.",
	})

	# ---- DIRTY TACTICS ----
	_reg({
		"id": "eye_poke",
		"card_name": "Eye Poke",
		"type": "Dirty",
		"cost": 1,
		"damage": 3,
		"apply_vulnerable": 2,
		"heat_loss": 5,
		"rarity": "common",
		"archetype": "heel",
		"description": "Deal 3 damage. Apply 2 Vulnerable. Lose 5 Crowd Heat.",
		"flavor_text": "The ref didn't see it. Probably.",
	})
	_reg({
		"id": "low_blow",
		"card_name": "Low Blow",
		"type": "Dirty",
		"cost": 1,
		"damage": 8,
		"apply_stunned": 1,
		"heat_loss": 10,
		"exhaust": true,
		"rarity": "uncommon",
		"archetype": "heel",
		"description": "Deal 8 damage. Apply 1 Stunned. Lose 10 Crowd Heat. Exhaust.",
		"flavor_text": "A coward's classic. Devastatingly effective.",
	})
	_reg({
		"id": "ref_distract",
		"card_name": "Distract the Ref",
		"type": "Dirty",
		"cost": 0,
		"momentum_gain": 2,
		"heat_loss": 5,
		"rarity": "common",
		"archetype": "heel",
		"description": "Gain 2 Momentum. Lose 5 Heat. Hide the next foul this turn.",
		"flavor_text": "\"Hey ref, is that Ric Flair in the crowd?\"",
	})
	_reg({
		"id": "foreign_object",
		"card_name": "Foreign Object",
		"type": "Dirty",
		"cost": 2,
		"damage": 16,
		"heat_loss": 12,
		"exhaust": true,
		"rarity": "rare",
		"description": "Deal 16 damage. Lose 12 Crowd Heat. Exhaust.",
		"flavor_text": "Steel chair. Brass knucks. Whatever fits under the ring.",
	})
	_reg({
		"id": "cheap_shot",
		"card_name": "Cheap Shot",
		"type": "Dirty",
		"cost": 1,
		"damage": 6,
		"bonus_damage_if_vulnerable": 6,
		"heat_loss": 5,
		"rarity": "common",
		"archetype": "heel",
		"description": "Deal 6 damage. If the target is Vulnerable, deal 6 more. Lose 5 Crowd Heat.",
		"flavor_text": "Kick them while they're down. Literally.",
	})
	_reg({
		"id": "thumb_to_eye",
		"card_name": "Thumb to the Eye",
		"type": "Dirty",
		"cost": 0,
		"damage": 2,
		"apply_weak": 1,
		"heat_loss": 3,
		"rarity": "common",
		"archetype": "heel",
		"description": "Deal 2 damage. Apply 1 Weak. Lose 3 Crowd Heat.",
		"flavor_text": "Old school villainy.",
	})
	_reg({
		"id": "exposed_turnbuckle",
		"card_name": "Exposed Turnbuckle",
		"type": "Signature",
		"cost": 2,
		"damage": 11,
		"apply_stunned": 1,
		"momentum_gain": 2,
		"heat_loss": 8,
		"is_signature": true,
		"rarity": "signature",
		"archetype": "heel",
		"description": "Deal 11 damage. Apply 1 Stunned. Gain 2 Momentum. Lose 8 Crowd Heat.",
		"flavor_text": "Whoops. The padding fell off. What a shame.",
	})

	# ---- SIGNATURES (non-heel, non-listed above) ----
	_reg({
		"id": "powerbomb_sig",
		"card_name": "Sit-Out Powerbomb",
		"type": "Signature",
		"cost": 2,
		"damage": 16,
		"apply_downed": true,
		"momentum_gain": 1,
		"is_signature": true,
		"rarity": "signature",
		"archetype": "powerhouse",
		"description": "Deal 16 damage. Apply Downed. Gain 1 Momentum.",
		"flavor_text": "Lift them high. Sit them down hard.",
	})
	_reg({
		"id": "chain_wrestling",
		"card_name": "Chain Wrestling",
		"type": "Signature",
		"cost": 1,
		"damage": 6,
		"block": 4,
		"draw_cards": 1,
		"momentum_gain": 1,
		"is_signature": true,
		"rarity": "signature",
		"archetype": "technician",
		"description": "Deal 6 damage. Gain 4 Block. Draw 1 card. Gain 1 Momentum.",
		"flavor_text": "A seamless flow of holds and counters.",
	})

	# ---- FINISHERS ----
	_reg({
		"id": "powerbomb_symphony",
		"card_name": "Powerbomb Symphony",
		"type": "Finisher",
		"cost": 3,
		"damage": 28,
		"apply_downed": true,
		"momentum_gain": 0,
		"is_finisher": true,
		"finisher_threshold": 7,
		"rarity": "finisher",
		"archetype": "powerhouse",
		"description": "Requires 7 Momentum. Deal 28 damage. Apply Downed. Spend all Momentum.",
		"flavor_text": "One. Two. Three powerbombs. Ring the bell.",
	})
	_reg({
		"id": "four_fifty_splash",
		"card_name": "450 Splash",
		"type": "Finisher",
		"cost": 2,
		"damage": 22,
		"apply_downed": true,
		"heat_gain": 20,
		"is_finisher": true,
		"finisher_threshold": 7,
		"rarity": "finisher",
		"archetype": "high_flyer",
		"description": "Requires 7 Momentum. Deal 22 damage. Apply Downed. Gain 20 Crowd Heat. Spend all Momentum.",
		"flavor_text": "One and three-quarter rotations of pure devastation.",
	})
	_reg({
		"id": "sharpshooter",
		"card_name": "Sharpshooter",
		"type": "Finisher",
		"cost": 2,
		"damage": 16,
		"submission_damage": 10,
		"apply_weak": 1,
		"apply_vulnerable": 1,
		"is_finisher": true,
		"finisher_threshold": 6,
		"rarity": "finisher",
		"archetype": "technician",
		"description": "Requires 6 Momentum. Deal 16 (+10 vs hurt). Apply 1 Weak and 1 Vulnerable. Spend all Momentum.",
		"flavor_text": "Sit back deep. Ask them the question.",
	})
	_reg({
		"id": "rope_hung_stunner",
		"card_name": "Rope-Hung Stunner",
		"type": "Finisher",
		"cost": 2,
		"damage": 20,
		"apply_downed": true,
		"heat_loss": 5,
		"is_finisher": true,
		"finisher_threshold": 6,
		"rarity": "finisher",
		"archetype": "heel",
		"description": "Requires 6 Momentum. Deal 20 damage. Apply Downed. Lose 5 Crowd Heat. Spend all Momentum.",
		"flavor_text": "Use the ropes for leverage when nobody's looking.",
	})

	# ---- SPECIAL ----
	_reg({
		"id": "go_for_pin",
		"card_name": "Go for the Pin!",
		"type": "Special",
		"cost": 1,
		"is_pin": true,
		"rarity": "starter",
		"description": "Attempt a pinfall. More effective on Downed, Exposed, or damaged opponents. High Momentum helps.",
		"flavor_text": "Hook the leg! ONE! TWO! ...",
	})
	_reg({
		"id": "piledriver",
		"card_name": "Piledriver",
		"type": "Grapple",
		"cost": 3,
		"damage": 18,
		"apply_downed": true,
		"momentum_gain": 2,
		"rarity": "rare",
		"description": "Deal 18 damage. Apply Downed. Gain 2 Momentum.",
		"flavor_text": "A dangerous classic. Spike them straight down.",
	})
	_reg({
		"id": "flying_clothesline",
		"card_name": "Flying Clothesline",
		"type": "Aerial",
		"cost": 2,
		"damage": 11,
		"momentum_gain": 2,
		"heat_gain": 10,
		"rarity": "common",
		"description": "Deal 11 damage. Gain 2 Momentum and 10 Crowd Heat.",
		"flavor_text": "Take flight and take their head off.",
	})
	_reg({
		"id": "scoop_slam",
		"card_name": "Scoop Slam",
		"type": "Grapple",
		"cost": 1,
		"damage": 7,
		"apply_exposed": 1,
		"rarity": "common",
		"description": "Deal 7 damage. Apply 1 Exposed.",
		"flavor_text": "Scoop. Slam. Set up the next move.",
	})
	_reg({
		"id": "running_knee",
		"card_name": "Running Knee",
		"type": "Strike",
		"cost": 2,
		"damage": 14,
		"momentum_gain": 1,
		"rarity": "uncommon",
		"description": "Deal 14 damage. Gain 1 Momentum.",
		"flavor_text": "Full speed. Full impact.",
	})
	_reg({
		"id": "adrenaline_rush",
		"card_name": "Adrenaline Rush",
		"type": "Psychology",
		"cost": 0,
		"stamina_gain": 1,
		"draw_cards": 1,
		"heat_gain": 5,
		"exhaust": true,
		"rarity": "rare",
		"description": "Gain 1 Stamina. Draw 1 card. Gain 5 Crowd Heat. Exhaust.",
		"flavor_text": "The adrenaline kicks in at the perfect moment.",
	})
	_reg({
		"id": "steel_chair",
		"card_name": "Steel Chair",
		"type": "Dirty",
		"cost": 2,
		"damage": 13,
		"apply_vulnerable": 1,
		"heat_loss": 8,
		"rarity": "uncommon",
		"description": "Deal 13 damage. Apply 1 Vulnerable. Lose 8 Crowd Heat.",
		"flavor_text": "CON-CHAIR-TO!",
	})
	_reg({
		"id": "arm_drag",
		"card_name": "Arm Drag",
		"type": "Grapple",
		"cost": 0,
		"damage": 3,
		"draw_cards": 1,
		"rarity": "common",
		"description": "Deal 3 damage. Draw 1 card.",
		"flavor_text": "Quick, technical, and keeps the chain going.",
	})
	_reg({
		"id": "swinging_neckbreaker",
		"card_name": "Swinging Neckbreaker",
		"type": "Grapple",
		"cost": 1,
		"damage": 8,
		"momentum_gain": 1,
		"rarity": "common",
		"description": "Deal 8 damage. Gain 1 Momentum.",
		"flavor_text": "Snap and drop.",
	})
	_reg({
		"id": "leg_drop",
		"card_name": "Leg Drop",
		"type": "Aerial",
		"cost": 1,
		"damage": 7,
		"bonus_damage_if_downed": 6,
		"rarity": "common",
		"description": "Deal 7 damage. Deals 6 extra damage if the target is Downed.",
		"flavor_text": "Drop the leg across the fallen opponent.",
	})
	_reg({
		"id": "submission_escape",
		"card_name": "Technical Escape",
		"type": "Reversal",
		"cost": 0,
		"block": 4,
		"draw_cards": 1,
		"rarity": "common",
		"archetype": "technician",
		"description": "Gain 4 Block. Draw 1 card.",
		"flavor_text": "Slip out before the hold is locked in.",
	})
	_reg({
		"id": "dive_to_outside",
		"card_name": "Suicide Dive",
		"type": "Aerial",
		"cost": 2,
		"damage": 13,
		"self_damage": 3,
		"heat_gain": 15,
		"momentum_gain": 2,
		"rarity": "uncommon",
		"archetype": "high_flyer",
		"description": "Deal 13 damage. Take 3 self-damage. Gain 15 Crowd Heat and 2 Momentum.",
		"flavor_text": "No regard for your own body.",
	})
	_reg({
		"id": "fire_up",
		"card_name": "Fire Up",
		"type": "Psychology",
		"cost": 1,
		"apply_pumped": 2,
		"heat_gain": 10,
		"rarity": "uncommon",
		"archetype": "powerhouse",
		"description": "Gain 2 Pumped (+1 attack damage and Momentum on attacks). Gain 10 Crowd Heat.",
		"flavor_text": "Feel the power surge.",
	})
	_reg({
		"id": "bear_hug",
		"card_name": "Bear Hug",
		"type": "Submission",
		"cost": 2,
		"damage": 9,
		"apply_weak": 2,
		"rarity": "uncommon",
		"archetype": "powerhouse",
		"description": "Deal 9 damage. Apply 2 Weak.",
		"flavor_text": "Squeeze the fight out of them.",
	})
	_reg({
		"id": "heel_hook",
		"card_name": "Heel Hook",
		"type": "Submission",
		"cost": 1,
		"damage": 5,
		"submission_damage": 6,
		"apply_exposed": 1,
		"rarity": "uncommon",
		"archetype": "technician",
		"description": "Deal 5 damage. Apply 1 Exposed. Deals 6 extra damage if target is Vulnerable, Exposed or Downed.",
		"flavor_text": "Torque the ankle and take the base away.",
	})
	_reg({
		"id": "stomp",
		"card_name": "Stomp a Mudhole",
		"type": "Strike",
		"cost": 1,
		"damage": 3,
		"bonus_damage_if_downed": 9,
		"rarity": "common",
		"description": "Deal 3 damage. Deals 9 extra damage if the target is Downed.",
		"flavor_text": "Stomp them in the corner!",
	})


func shuffle(items: Array, rng: RandomNumberGenerator) -> void:
	for i in range(items.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var tmp = items[i]
		items[i] = items[j]
		items[j] = tmp


func _register_expansion() -> void:
	var targets := {
		"Head": ["jab","big_boot","chop","superkick","headlock","sleeper_hold","rope_hung_stunner"],
		"Legs": ["single_leg","leg_drop","heel_hook","sharpshooter","figure_four","boston_crab","dropkick"],
		"Arms": ["arm_drag","armbar","chain_wrestling","counter_grapple"],
		"Torso": ["power_slam","body_slam","powerbomb_sig","crossbody","bear_hug","powerbomb_symphony"],
	}
	for location in targets:
		for id in targets[location]:
			cards[id].target = location
	# Targeted moves share one effect vocabulary with the original roster.
	_move("Irish Whip", "Grapple", 1, 4, "", {"position":"Ropes","draw_cards":1})
	_move("Clothesline", "Strike", 1, 6, "Head", {"momentum_gain":1})
	_move("Corner Whip", "Grapple", 1, 5, "Torso", {"position":"Corner"})
	_move("Toss Outside", "Grapple", 1, 6, "Torso", {"position":"Ringside"})
	_move("Inside Cradle", "Grapple", 1, 3, "Legs", {"position":"Centre","apply_exposed":2})
	_move("Back Elbow", "Strike", 1, 6, "Head", {"block":2})
	_move("Snapmare", "Grapple", 1, 5, "Head", {"apply_downed":true})
	_move("Dragon Screw", "Grapple", 1, 5, "Legs", {"apply_weak":1})
	_move("Knee Lift", "Strike", 1, 6, "Torso", {"heat_gain":8})
	_move("Hammerlock", "Submission", 1, 4, "Arms", {"submission_damage":5,"block":2})
	_move("Ankle Lock", "Submission", 2, 9, "Legs", {"submission_damage":9})
	_move("Abdominal Stretch", "Submission", 1, 4, "Torso", {"submission_damage":6,"heat_gain":5})
	_move("Chinlock", "Submission", 1, 5, "Head", {"submission_damage":4,"momentum_gain":1})
	_move("Wrist Control", "Grapple", 1, 3, "Arms", {"draw_cards":1,"block":3})
	_move("Rolling Escape", "Reversal", 1, 0, "", {"position":"Centre","block":7})
	_move("Sidestep", "Reversal", 1, 0, "", {"block":5,"apply_exposed":1})
	_move("Turn the Tables", "Reversal", 2, 7, "Arms", {"block":9,"heat_gain":8})
	_move("Second Rope Dive", "Aerial", 2, 12, "Torso", {"heat_gain":14,"momentum_gain":1})
	_move("Flying Forearm", "Aerial", 1, 5, "Head", {"draw_cards":1})
	_move("Crowd Chant", "Psychology", 1, 0, "", {"heat_gain":15,"apply_pumped":2})
	_move("Rally Cry", "Psychology", 1, 0, "", {"heal":4,"draw_cards":1,"exhaust":true})
	_move("Fake Injury", "Dirty", 0, 0, "", {"block":5,"heat_loss":8,"exhaust":true})
	_move("Rope Rake", "Dirty", 1, 6, "Head", {"apply_vulnerable":1,"heat_loss":6})
	_move("Grandstand", "Psychology", 0, 0, "", {"heat_gain":12,"momentum_gain":2,"exhaust":true})
	_move("Avalanche", "Strike", 2, 14, "Torso", {"position":"Corner"}, "powerhouse")
	_move("Press Slam", "Grapple", 2, 13, "Arms", {"apply_downed":true}, "powerhouse")
	_move("Shoulder Block", "Strike", 1, 6, "Torso", {"block":4}, "powerhouse")
	_move("Spinning Slam", "Grapple", 2, 13, "Torso", {"momentum_gain":3}, "powerhouse")
	_move("Bear Trap", "Submission", 2, 10, "Torso", {"submission_damage":8,"block":3}, "powerhouse")
	_move("No Sell", "Reversal", 1, 0, "", {"block":10,"heat_gain":10,"exhaust":true}, "powerhouse")
	_move("Rope Walk", "Aerial", 1, 5, "Arms", {"position":"Ropes","heat_gain":10}, "high_flyer")
	_move("Shooting Star", "Aerial", 2, 15, "Torso", {"self_damage":2,"apply_downed":true}, "high_flyer")
	_move("Corkscrew", "Aerial", 1, 5, "Legs", {"draw_cards":1,"heat_gain":6}, "high_flyer")
	_move("Satellite Kick", "Strike", 1, 7, "Head", {"momentum_gain":1}, "high_flyer")
	_move("Vault", "Reversal", 1, 0, "", {"block":6,"position":"Corner","draw_cards":1}, "high_flyer")
	_move("Tope", "Aerial", 2, 13, "Torso", {"position":"Ringside","heat_gain":18}, "high_flyer")
	_move("Bow and Arrow", "Submission", 2, 9, "Torso", {"submission_damage":9,"apply_weak":1}, "technician")
	_move("Leg Lace", "Submission", 1, 4, "Legs", {"submission_damage":6,"draw_cards":1}, "technician")
	_move("Crucifix", "Grapple", 1, 5, "Arms", {"apply_exposed":2}, "technician")
	_move("Bridge Escape", "Reversal", 1, 0, "", {"block":7,"momentum_gain":2}, "technician")
	_move("Dragon Sleeper", "Submission", 2, 10, "Head", {"submission_damage":8,"apply_exposed":1}, "technician")
	_move("Arm Wrench", "Grapple", 1, 5, "Arms", {"apply_vulnerable":1}, "technician")
	_move("Tights Pull", "Dirty", 1, 5, "Legs", {"apply_exposed":3,"heat_loss":8}, "heel")
	_move("Blind Tag", "Dirty", 1, 6, "Head", {"apply_stunned":1,"heat_loss":10,"exhaust":true}, "heel")
	_move("Foot on Ropes", "Reversal", 1, 0, "", {"position":"Ropes","block":8,"draw_cards":1}, "heel")
	_move("Distract the Official", "Psychology", 0, 0, "", {"draw_cards":1,"heat_loss":5,"exhaust":true}, "heel")
	_move("Cheap Pinch", "Dirty", 1, 4, "Arms", {"apply_weak":2,"draw_cards":1}, "heel")
	_move("Corner Choke", "Dirty", 2, 14, "Head", {"position":"Corner","apply_exposed":1}, "heel")


func _move(title: String, kind: String, cost: int, damage: int, target: String, effects: Dictionary, style := "") -> void:
	var data := {"id":title.to_snake_case(), "card_name":title, "type":kind,
		"cost":cost, "damage":damage, "target":target, "archetype":style}
	data.merge(effects)
	data.rarity = "rare" if effects.has("exhaust") or damage >= 14 else ("uncommon" if style != "" or cost == 2 else "common")
	var parts: Array[String] = []
	if damage:
		parts.append("%d damage" % damage)
	var text := {"block":"+%d Block","draw_cards":"Draw %d","momentum_gain":"+%d Momentum",
		"heat_gain":"+%d Heat","heat_loss":"-%d Heat","apply_weak":"%d Weak",
		"apply_exposed":"%d Exposed","apply_stunned":"%d Stun","apply_vulnerable":"%d Vulnerable",
		"apply_pumped":"%d Pumped","submission_damage":"+%d vs hurt targets",
		"self_damage":"%d recoil","heal":"Heal %d","position":"Move to %s"}
	for key in effects:
		parts.append(text[key] % effects[key] if text.has(key) else ("Downed" if key == "apply_downed" else "Exhaust"))
	data.description = ". ".join(parts) + "."
	if data.id == "distract_the_official":
		data.description += " Hide the next foul this turn."
	_reg(data)
