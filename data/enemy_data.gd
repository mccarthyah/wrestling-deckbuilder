class_name EnemyData
extends RefCounted

var id: String = ""
var display_name: String = ""
var title: String = ""
var description: String = ""
var tier: int = 1 # 1=opener, 2=midcard, 3=main event, 4=champion
var max_condition: int = 50
var max_stamina: int = 2
var base_momentum: int = 0
var color: Color = Color("#c85a5a")
var portrait_color: Color = Color("#5a2a2a")
var ai_style: String = "balanced" # balanced, aggressive, technical, dirty, powerhouse, aerial
var moves: Array[Dictionary] = []
var taunt_line: String = ""
var defeat_line: String = ""


static func make_move(name: String, type: String, damage: int = 0, block: int = 0, momentum: int = 0, heat: int = 0, apply_vulnerable: int = 0, apply_stunned: int = 0, apply_downed: bool = false, apply_weak: int = 0, apply_exposed: int = 0, heal: int = 0, is_pin: bool = false, is_finisher: bool = false, finisher_threshold: int = 6, submission_damage: int = 0, weight: int = 10, flavor: String = "") -> Dictionary:
	return {
		"name": name,
		"type": type,
		"damage": damage,
		"block": block,
		"momentum_gain": momentum,
		"heat_gain": heat,
		"apply_vulnerable": apply_vulnerable,
		"apply_stunned": apply_stunned,
		"apply_downed": apply_downed,
		"apply_weak": apply_weak,
		"apply_exposed": apply_exposed,
		"heal": heal,
		"is_pin": is_pin,
		"is_finisher": is_finisher,
		"finisher_threshold": finisher_threshold,
		"submission_damage": submission_damage,
		"weight": weight,
		"flavor": flavor,
	}


static func get_enemy(id: String) -> EnemyData:
	for e in get_all_enemies():
		if e.id == id:
			return e
	return get_all_enemies()[0]


static func get_enemies_for_tier(tier: int) -> Array[EnemyData]:
	var result: Array[EnemyData] = []
	for e in get_all_enemies():
		if e.tier == tier:
			result.append(e)
	return result


static func get_all_enemies() -> Array[EnemyData]:
	var list: Array[EnemyData] = []

	# --- TIER 1: OPENERS ---
	var rookie := EnemyData.new()
	rookie.id = "rookie_reynolds"
	rookie.display_name = "ROOKIE REYNOLDS"
	rookie.title = "The Eager Rookie"
	rookie.description = "Fresh out of wrestling school. Full of heart, short on experience."
	rookie.tier = 1
	rookie.max_condition = 50
	rookie.max_stamina = 2
	rookie.ai_style = "balanced"
	rookie.color = Color("#7fb3d5")
	rookie.portrait_color = Color("#3a5f7a")
	rookie.taunt_line = "This is my big break!"
	rookie.defeat_line = "I'll... I'll be back after more training..."
	rookie.moves = [
		make_move("Wild Punch", "Strike", 5, 0, 1, 0, 0, 0, false, 0, 0, 0, false, false, 6, 0, 14, "A sloppy but enthusiastic swing."),
		make_move("Basic Slam", "Grapple", 6, 0, 1, 0, 0, 0, false, 0, 0, 0, false, false, 6, 0, 12, "Textbook, barely."),
		make_move("Nervous Guard", "Reversal", 0, 5, 0, 0, 0, 0, false, 0, 0, 0, false, false, 6, 0, 8, "Covers up and hopes for the best."),
		make_move("Rookie Dropkick", "Aerial", 7, 0, 1, 5, 0, 0, false, 0, 0, 0, false, false, 6, 0, 8, "Surprisingly decent!"),
		make_move("Desperate Pin", "Special", 0, 0, 0, 0, 0, 0, false, 0, 0, 0, true, false, 6, 0, 3, "Goes for it way too early."),
	]
	list.append(rookie)

	var jobber := EnemyData.new()
	jobber.id = "tommy_turnbuckle"
	jobber.display_name = "TOMMY TURNBUCKLE"
	jobber.title = "The Perennial Underdog"
	jobber.description = "He's lost 200 matches. But tonight... probably 201."
	jobber.tier = 1
	jobber.max_condition = 47
	jobber.max_stamina = 2
	jobber.ai_style = "balanced"
	jobber.color = Color("#aab7b8")
	jobber.portrait_color = Color("#566573")
	jobber.taunt_line = "The crowd loves an underdog! ...Right?"
	jobber.defeat_line = "At least I got paid."
	jobber.moves = [
		make_move("Elbow", "Strike", 5, 0, 1, 0, 0, 0, false, 0, 0, 0, false, false, 6, 0, 14, "A solid elbow."),
		make_move("Headlock", "Submission", 4, 0, 0, 0, 0, 0, false, 1, 0, 0, false, false, 6, 0, 10, "Holds on for dear life."),
		make_move("Block", "Reversal", 0, 6, 0, 0, 0, 0, false, 0, 0, 0, false, false, 6, 0, 10, "Braces for impact."),
		make_move("Lucky Lariat", "Strike", 8, 0, 1, 5, 0, 0, false, 0, 0, 0, false, false, 6, 0, 6, "Every now and then he lands one."),
		make_move("Hopeful Pin", "Special", 0, 0, 0, 0, 0, 0, false, 0, 0, 0, true, false, 6, 0, 3, "Maybe this time?"),
	]
	list.append(jobber)

	# --- TIER 2: MIDCARD ---
	var brawler := EnemyData.new()
	brawler.id = "iron_jaw"
	brawler.display_name = "IRON JAW McGRAW"
	brawler.title = "The Southside Brawler"
	brawler.description = "A tough-as-nails bar fighter who hits hard and doesn't go down easy."
	brawler.tier = 2
	brawler.max_condition = 65
	brawler.max_stamina = 2
	brawler.ai_style = "aggressive"
	brawler.color = Color("#cd6155")
	brawler.portrait_color = Color("#7b241c")
	brawler.taunt_line = "C'mon! Hit me harder than that!"
	brawler.defeat_line = "Alright... alright... you got me."
	brawler.moves = [
		make_move("Haymaker", "Strike", 9, 0, 1, 0, 0, 0, false, 0, 0, 0, false, false, 6, 0, 14, "A fist like a cinder block."),
		make_move("Headbutt", "Strike", 7, 0, 2, 0, 0, 0, false, 0, 0, 0, false, false, 6, 0, 10, "Not pretty. Very effective."),
		make_move("Brawl Guard", "Reversal", 0, 6, 0, 0, 0, 0, false, 0, 0, 0, false, false, 6, 0, 8, "Toughs it out."),
		make_move("Street Slam", "Grapple", 11, 0, 1, 0, 1, 0, false, 0, 0, 0, false, false, 6, 0, 10, "Slams you like a barstool."),
		make_move("Mounted Punches", "Strike", 6, 0, 1, 5, 0, 0, false, 0, 0, 0, false, false, 6, 0, 8, "Raining down fists."),
		make_move("Pin Attempt", "Special", 0, 0, 0, 0, 0, 0, false, 0, 0, 0, true, false, 6, 0, 4, "Hooks the leg."),
	]
	list.append(brawler)

	var luchador := EnemyData.new()
	luchador.id = "masked_menace"
	luchador.display_name = "EL MASCARADO"
	luchador.title = "The Masked Menace"
	luchador.description = "A masked high-flyer whose speed and aerial attacks dazzle the crowd."
	luchador.tier = 2
	luchador.max_condition = 61
	luchador.max_stamina = 3
	luchador.ai_style = "aerial"
	luchador.color = Color("#5dade2")
	luchador.portrait_color = Color("#1a5276")
	luchador.taunt_line = "¡Mira esto!"
	luchador.defeat_line = "My mask... my pride..."
	luchador.moves = [
		make_move("Hurricanrana", "Aerial", 8, 0, 2, 10, 0, 0, false, 0, 0, 0, false, false, 6, 0, 14, "Spins through the air!"),
		make_move("Dropkick", "Aerial", 7, 0, 1, 8, 0, 0, false, 0, 0, 0, false, false, 6, 0, 12, "Quick and clean."),
		make_move("Arm Drag", "Grapple", 4, 3, 1, 0, 0, 0, false, 0, 0, 0, false, false, 6, 0, 10, "Technical and fast."),
		make_move("Plancha", "Aerial", 10, 0, 2, 12, 0, 0, false, 0, 1, 0, false, false, 6, 0, 8, "Flies to the outside!"),
		make_move("Lucha Roll-Up", "Special", 0, 0, 1, 5, 0, 0, false, 0, 1, 0, true, false, 6, 0, 5, "A sneaky cradle!"),
		make_move("Flip Escape", "Reversal", 0, 7, 1, 5, 0, 0, false, 0, 0, 0, false, false, 6, 0, 7, "Acrobatic escape."),
	]
	list.append(luchador)

	var technician := EnemyData.new()
	technician.id = "the_taxman"
	technician.display_name = "THE TAXMAN"
	technician.title = "The IRS (I Really Stretch)"
	technician.description = "A methodical technician who takes opponents apart piece by piece. No wasted motion."
	technician.tier = 2
	technician.max_condition = 62
	technician.max_stamina = 2
	technician.ai_style = "technical"
	technician.color = Color("#7dcea0")
	technician.portrait_color = Color("#1e8449")
	technician.taunt_line = "Your debt comes due tonight."
	technician.defeat_line = "This... this doesn't add up..."
	technician.moves = [
		make_move("Armbar", "Submission", 6, 0, 0, 0, 1, 0, false, 0, 0, 0, false, false, 6, 5, 12, "Wrenches the arm."),
		make_move("Snap Suplex", "Grapple", 9, 0, 1, 0, 0, 0, false, 0, 0, 0, false, false, 6, 0, 12, "Clean and crisp."),
		make_move("Kneebar", "Submission", 7, 0, 0, 0, 0, 0, false, 1, 1, 0, false, false, 6, 6, 10, "Targets the base."),
		make_move("Wrist Lock", "Submission", 4, 4, 1, 0, 0, 0, false, 1, 0, 0, false, false, 6, 0, 10, "Controls the pace."),
		make_move("Counter", "Reversal", 0, 7, 1, 0, 0, 0, false, 0, 0, 0, false, false, 6, 0, 8, "Always one step ahead."),
		make_move("Pin Attempt", "Special", 0, 0, 0, 0, 0, 0, false, 0, 0, 0, true, false, 6, 0, 4, "A textbook cover."),
	]
	list.append(technician)

	# --- TIER 3: MAIN EVENTERS ---
	var chainsaw := EnemyData.new()
	chainsaw.id = "chainsaw_malone"
	chainsaw.display_name = "CHAINSAW MALONE"
	chainsaw.title = "The Hardcore Icon"
	chainsaw.description = "A hardcore legend who brings chaos, weapons, and zero regard for the rules."
	chainsaw.tier = 3
	chainsaw.max_condition = 79
	chainsaw.max_stamina = 2
	chainsaw.ai_style = "aggressive"
	chainsaw.color = Color("#a04040")
	chainsaw.portrait_color = Color("#4a1a1a")
	chainsaw.taunt_line = "PAIN IS MY LOVE LANGUAGE!"
	chainsaw.defeat_line = "Heh... worth it..."
	chainsaw.moves = [
		make_move("Chair Shot", "Dirty", 12, 0, 1, -5, 1, 0, false, 0, 0, 0, false, false, 6, 0, 12, "THWACK!"),
		make_move("Powerbomb", "Grapple", 14, 0, 2, 0, 0, 0, true, 0, 0, 0, false, false, 6, 0, 10, "Through the table energy."),
		make_move("Wild Swing", "Strike", 10, 0, 1, 0, 0, 0, false, 0, 0, 0, false, false, 6, 0, 10, "Pure violence."),
		make_move("Bite", "Dirty", 5, 0, 0, -8, 0, 0, false, 1, 0, 0, false, false, 6, 0, 6, "Absolutely illegal."),
		make_move("Hardcore Comeback", "Psychology", 0, 6, 2, 10, 0, 0, false, 0, 0, 5, false, false, 6, 0, 6, "The crowd feeds the chaos."),
		make_move("Cover in the Wreckage", "Special", 0, 0, 0, 0, 0, 0, false, 0, 0, 0, true, false, 6, 0, 5, "A lazy, brutal pin."),
	]
	list.append(chainsaw)

	var golden := EnemyData.new()
	golden.id = "golden_boy"
	golden.display_name = "GOLDEN BOY GRIFFIN"
	golden.title = "The Chosen One"
	golden.description = "A cocky, gifted prodigy who thinks the championship is his birthright. Infuriatingly good."
	golden.tier = 3
	golden.max_condition = 75
	golden.max_stamina = 3
	golden.ai_style = "dirty"
	golden.color = Color("#f4d03f")
	golden.portrait_color = Color("#7d6608")
	golden.taunt_line = "You don't deserve to be in MY ring."
	golden.defeat_line = "This is ROBBERY! My agent will hear about this!"
	golden.moves = [
		make_move("Superkick", "Strike", 11, 0, 2, 10, 0, 0, false, 0, 0, 0, false, false, 6, 0, 12, "Picture perfect."),
		make_move("Neckbreaker", "Grapple", 9, 0, 1, 0, 0, 0, false, 0, 0, 0, false, false, 6, 0, 10, "Smooth as silk."),
		make_move("Eye Poke", "Dirty", 3, 0, 1, -5, 2, 0, false, 0, 0, 0, false, false, 6, 0, 8, "While the ref's back is turned."),
		make_move("Rope-Leverage Choke", "Dirty", 7, 0, 1, -5, 0, 0, false, 1, 0, 0, false, false, 6, 0, 8, "Uses the five count. All of it."),
		make_move("Showboat", "Psychology", 0, 4, 2, 15, 0, 0, false, 0, 0, 0, false, false, 6, 0, 7, "Poses for the cameras."),
		make_move("Arrogant Cover", "Special", 0, 0, 0, -5, 0, 0, false, 0, 0, 0, true, false, 6, 0, 5, "A cocky one-foot pin."),
	]
	list.append(golden)

	# --- TIER 4: CHAMPION ---
	var champ := EnemyData.new()
	champ.id = "the_immortal"
	champ.display_name = "THE IMMORTAL"
	champ.title = "World Heavyweight Champion"
	champ.description = "The long-reigning champion. Bigger, stronger, smarter, meaner. Everyone falls."
	champ.tier = 4
	champ.max_condition = 98
	champ.max_stamina = 3
	champ.ai_style = "powerhouse"
	champ.color = Color("#f2c94c")
	champ.portrait_color = Color("#7a5a10")
	champ.taunt_line = "This is MY house. You're just visiting."
	champ.defeat_line = "...The... the streak... is over..."
	champ.moves = [
		make_move("Title Shot Lariat", "Strike", 12, 0, 2, 5, 0, 0, false, 0, 0, 0, false, false, 6, 0, 12, "A championship-level clothesline."),
		make_move("Gorilla Press", "Grapple", 14, 0, 1, 5, 0, 0, false, 0, 1, 0, false, false, 6, 0, 10, "Presses you overhead and drops you."),
		make_move("Big Boot", "Strike", 10, 0, 1, 0, 0, 0, false, 0, 0, 0, false, false, 6, 0, 10, "A boot that stops momentum cold."),
		make_move("Championship Chinlock", "Submission", 8, 0, 1, 0, 0, 0, false, 2, 0, 0, false, false, 6, 5, 8, "Wears you down with veteran cruelty."),
		make_move("Power-Up", "Psychology", 0, 8, 2, 10, 0, 0, false, 0, 0, 0, false, false, 6, 0, 6, "Hulks up. The crowd can't believe it."),
		make_move("Immortal Slam", "Grapple", 18, 0, 2, 10, 0, 0, true, 0, 0, 0, false, true, 6, 0, 5, "THE FINISHER. The end is near."),
		make_move("Champion's Pin", "Special", 0, 0, 0, 0, 0, 0, false, 0, 0, 0, true, false, 6, 0, 5, "Hooks the leg with authority."),
	]
	list.append(champ)

	# Additional opponents mix techniques from different schools.
	for profile in [
		["quinn", "QUICKSTEP QUINN", "The Counterpuncher", 1, 49, "technical", [jobber.moves[1], rookie.moves[1], rookie.moves[2], rookie.moves[3], jobber.moves[4]]],
		["north", "NORTH STAR", "The Comeback Kid", 2, 64, "balanced", [brawler.moves[1], luchador.moves[2], brawler.moves[3], technician.moves[2], luchador.moves[5], brawler.moves[5]]],
		["velvet", "VELVET VIPER", "The Submission Queen", 3, 78, "technical", [technician.moves[0], technician.moves[2], golden.moves[1], chainsaw.moves[4], technician.moves[5]]],
		["ace", "ACE ATLAS", "King of Flight", 3, 74, "aerial", [luchador.moves[0], luchador.moves[3], golden.moves[0], luchador.moves[5], luchador.moves[4]]],
	]:
		var rival := EnemyData.new()
		rival.id = profile[0]
		rival.display_name = profile[1]
		rival.title = profile[2]
		rival.tier = profile[3]
		rival.max_condition = profile[4]
		rival.ai_style = profile[5]
		rival.moves.assign(profile[6])
		rival.description = "Watch for " + rival.moves[0].name + " and " + rival.moves[1].name + "."
		rival.taunt_line = "Bring your best."
		rival.color = Color("#db96ef") if rival.ai_style == "technical" else Color("#82d4ca")
		list.append(rival)
	return list
