class_name WrestlerData
extends RefCounted

var id: String = ""
var display_name: String = ""
var archetype: String = ""
var tagline: String = ""
var description: String = ""
var max_condition: int = 60
var max_stamina: int = 3
var starting_momentum: int = 0
var starting_heat: int = 10
var color: Color = Color.WHITE
var portrait_color: Color = Color.WHITE
var strengths: Array[String] = []
var weaknesses: Array[String] = []


static func get_playable_wrestlers() -> Array[WrestlerData]:
	var list: Array[WrestlerData] = []

	var powerhouse := WrestlerData.new()
	powerhouse.id = "powerhouse"
	powerhouse.display_name = "BRICKHOUSE BRUNO"
	powerhouse.archetype = "powerhouse"
	powerhouse.tagline = "The Human Demolition Site"
	powerhouse.description = "A mountain of muscle who wins with crushing slams and raw power. High condition, heavy hits, slower setup."
	powerhouse.max_condition = 75
	powerhouse.max_stamina = 3
	powerhouse.starting_momentum = 0
	powerhouse.starting_heat = 10
	powerhouse.color = Color("#e86a5a")
	powerhouse.portrait_color = Color("#8b2e2e")
	powerhouse.strengths = ["Big damage", "High condition", "Devastating slams"]
	powerhouse.weaknesses = ["Expensive cards", "Slow momentum build"]
	list.append(powerhouse)

	var high_flyer := WrestlerData.new()
	high_flyer.id = "high_flyer"
	high_flyer.display_name = "SKY DANCER"
	high_flyer.archetype = "high_flyer"
	high_flyer.tagline = "Gravity Is Just a Suggestion"
	high_flyer.description = "A daredevil aerial artist who builds momentum fast and pops the crowd. Fragile, but explosive."
	high_flyer.max_condition = 52
	high_flyer.max_stamina = 3
	high_flyer.starting_momentum = 1
	high_flyer.starting_heat = 20
	high_flyer.color = Color("#5dc8e8")
	high_flyer.portrait_color = Color("#1f5f7a")
	high_flyer.strengths = ["Fast momentum", "Crowd heat", "Card draw"]
	high_flyer.weaknesses = ["Low condition", "Self-damage risks"]
	list.append(high_flyer)

	var technician := WrestlerData.new()
	technician.id = "technician"
	technician.display_name = "THE PROFESSOR"
	technician.archetype = "technician"
	technician.tagline = "Every Hold Has a Counter"
	technician.description = "A mat wizard who controls the pace with submissions, reversals, and efficient chains. Wins by outsmarting opponents."
	technician.max_condition = 62
	technician.max_stamina = 3
	technician.starting_momentum = 0
	technician.starting_heat = 10
	technician.color = Color("#8bcb6e")
	technician.portrait_color = Color("#3f6a2f")
	technician.strengths = ["Efficient cards", "Submissions", "Defense + draw"]
	technician.weaknesses = ["Lower burst damage", "Needs setup"]
	list.append(technician)

	var heel := WrestlerData.new()
	heel.id = "heel"
	heel.display_name = '"DIRTY" DANNY VICE'
	heel.archetype = "heel"
	heel.tagline = "Win If You Can, Lose If You Must, But Always Cheat"
	heel.description = "A rule-bending villain who uses dirty tactics, cheap shots, and mind games. The crowd boos, but the wins count."
	heel.max_condition = 58
	heel.max_stamina = 3
	heel.starting_momentum = 1
	heel.starting_heat = 0
	heel.color = Color("#d4a86a")
	heel.portrait_color = Color("#6a4a1f")
	heel.strengths = ["Dirty tricks", "Stuns & debuffs", "Fast momentum spikes"]
	heel.weaknesses = ["Loses crowd heat", "Risky reputation"]
	list.append(heel)

	return list


static func get_by_archetype(archetype: String) -> WrestlerData:
	for w in get_playable_wrestlers():
		if w.archetype == archetype:
			return w
	return get_playable_wrestlers()[0]
