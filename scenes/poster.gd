extends Control

const Portraits := preload("res://scenes/portraits.gd")
const Belt := preload("res://scenes/belt.gd")


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	# Crop each quadrant independently so the gutter stays centred on wide screens.
	for i in 4:
		var art := Portraits.picture(Portraits.HEROES[i], 0)
		add_child(art)
		art.anchor_left = 0.5 * (i % 2)
		art.anchor_top = 0.5 if i > 1 else 0.0
		art.anchor_right = art.anchor_left + 0.5
		art.anchor_bottom = art.anchor_top + 0.5
		art.offset_left = 4
		art.offset_top = 4
		art.offset_right = -4
		art.offset_bottom = -4
	var belt := Belt.new()
	add_child(belt)
	belt.anchor_left = .27
	belt.anchor_right = .73
	belt.anchor_top = .32
	belt.anchor_bottom = .68


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("#080811"))
	draw_line(Vector2(-3, 0), Vector2(-3, size.y), Color("#ffca54"), 5)
