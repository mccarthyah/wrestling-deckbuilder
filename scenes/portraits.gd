extends RefCounted

const HEROES := ["powerhouse", "high_flyer", "technician", "heel"]
const RIVALS := [
	"rookie_reynolds", "tommy_turnbuckle", "iron_jaw", "masked_menace",
	"the_taxman", "chainsaw_malone", "golden_boy", "the_immortal",
	"quinn", "north", "velvet", "ace"
]
const ROSTER := preload("res://art/roster.png")
const OPPONENTS := preload("res://art/rivals.png")


static func face(id: String) -> AtlasTexture:
	var hero := id in HEROES
	var sheet: Texture2D = ROSTER if hero else OPPONENTS
	var columns := 2 if hero else 4
	var index := HEROES.find(id) if hero else RIVALS.find(id)
	if index < 0:
		push_error("Missing wrestler portrait for " + id)
		return null
	var cell := sheet.get_size() / Vector2(columns, 2 if hero else 3)
	var tile := AtlasTexture.new()
	tile.atlas = sheet
	tile.region = Rect2(Vector2(index % columns, floori(float(index) / columns)) * cell, cell).grow(-3)
	tile.filter_clip = true
	return tile


static func picture(id: String, edge: int) -> TextureRect:
	var art := TextureRect.new()
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	art.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	art.custom_minimum_size = Vector2.ONE * edge
	art.texture = face(id)
	return art


static func headline() -> FontVariation:
	var font := FontVariation.new()
	font.base_font = ThemeDB.fallback_font
	font.variation_embolden = 0.055
	font.variation_transform = Transform2D(Vector2(1, 0), Vector2(-0.13, 1), Vector2.ZERO)
	return font
