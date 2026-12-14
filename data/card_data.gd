class_name CardData
extends Resource

@export var id: String = ""
@export var card_name: String = ""
@export var type: String = "Strike" # Strike, Grapple, Aerial, Submission, Reversal, Psychology, Dirty, Signature, Finisher, Special
@export var cost: int = 1
@export var description: String = ""
@export var rarity: String = "common" # common, uncommon, rare, signature, finisher
@export var archetype: String = "" # "" = neutral, or powerhouse/high_flyer/technician/heel/brawler

# Core effects
@export var damage: int = 0
@export var self_damage: int = 0
@export var block: int = 0
@export var heal: int = 0
@export var stamina_gain: int = 0
@export var draw_cards: int = 0
@export var momentum_gain: int = 0
@export var momentum_cost: int = 0
@export var heat_gain: int = 0
@export var heat_loss: int = 0

# Status applications (duration in turns/stacks)
@export var apply_vulnerable: int = 0
@export var apply_stunned: int = 0
@export var apply_downed: bool = false
@export var apply_exposed: int = 0
@export var apply_weak: int = 0
@export var apply_pumped: int = 0
@export var self_vulnerable: int = 0
@export var self_exposed: int = 0

# Special flags / behaviors
@export var is_pin: bool = false
@export var is_submission: bool = false
@export var submission_damage: int = 0
@export var is_reversal: bool = false
@export var is_finisher: bool = false
@export var is_signature: bool = false
@export var exhaust: bool = false
@export var bonus_damage_if_downed: int = 0
@export var bonus_damage_if_vulnerable: int = 0
@export var bonus_momentum_if_high_heat: int = 0
@export var crowd_threshold_heat: int = 0
@export var crowd_bonus_damage: int = 0
@export var crowd_bonus_momentum: int = 0
@export var crowd_bonus_block: int = 0
@export var finisher_threshold: int = 7
@export var draw_type: String = "" # if set, draw a card of this type from deck
@export var copy_next_attack: bool = false
@export var upgrade: String = ""
@export var target: String = ""
@export var position: String = ""
@export var flavor_text: String = ""

func clone_card() -> CardData:
	return duplicate(true) as CardData

func get_type_color() -> Color:
	match type:
		"Strike":
			return Color("#e86a5a")
		"Grapple":
			return Color("#e8a44a")
		"Aerial":
			return Color("#5dc8e8")
		"Submission":
			return Color("#8bcb6e")
		"Reversal":
			return Color("#6ea8ff")
		"Psychology":
			return Color("#d4a8ff")
		"Dirty":
			return Color("#a8a08a")
		"Signature":
			return Color("#f2c94c")
		"Finisher":
			return Color("#ff6b9d")
		"Special":
			return Color("#b8d4e8")
		_:
			return Color("#cccccc")

func get_type_icon() -> String:
	match type:
		"Strike":
			return "STR"
		"Grapple":
			return "GRP"
		"Aerial":
			return "AIR"
		"Submission":
			return "SUB"
		"Reversal":
			return "REV"
		"Psychology":
			return "PSY"
		"Dirty":
			return "DRT"
		"Signature":
			return "SIG"
		"Finisher":
			return "FIN"
		"Special":
			return "SPC"
		_:
			return "???"

func distracts_ref() -> bool:
	return id in ["ref_distract", "distract_the_official"]


func upgraded(path: String) -> CardData:
	if upgrade != "" or path not in ["Power", "Flow"] or is_pin:
		return null
	var c := clone_card()
	c.upgrade = path
	c.card_name += " +"
	if path == "Power":
		if damage > 0:
			c.damage += 2
			c.description += " +2 damage."
		else:
			c.block += 4
			c.description += " +4 Block."
	elif is_finisher:
		c.finisher_threshold -= 1
		c.description = c.description.replace("Requires %d" % finisher_threshold, "Requires %d" % c.finisher_threshold)
	else:
		c.momentum_gain += 1
		c.heat_gain += 6
		c.description += " +1 Momentum, +6 Heat."
	return c
