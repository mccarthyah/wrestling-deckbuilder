extends Control

# Layered, beveled plates for the title screen and the champion's badge.
const LIGHT := Color("#ffdf87")
const GOLD := Color("#eeb84d")
const SHADE := Color("#91602e")
const DARK := Color("#181522")
const INK := Color("#302636")

func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE


func _plate(radius: float, count: int, tint: Color, ratio := 1.0) -> void:
	var points := PackedVector2Array()
	for i in count:
		var a := TAU * i / count - PI/2
		points.append(Vector2(cos(a)*ratio,sin(a))*radius)
	draw_colored_polygon(points,tint)


func _draw() -> void:
	var mid := size * .5
	var scale_factor := minf(size.x/510, size.y/350)
	var angle := -.18
	draw_set_transform(mid,angle, Vector2.ONE*scale_factor)
	draw_rect(Rect2(-239,-54,478,108), DARK)
	for side in [-1,1]:
		for y in [-45,45]:
			draw_dashed_line(Vector2(135*side,y),Vector2(235*side,y),SHADE,1,4)
		for x in [207,222]:
			for y in [-19,0,19]:
				draw_circle(Vector2(x*side,y),3,GOLD)
		draw_set_transform(mid+Vector2(158*side*scale_factor,0).rotated(angle),angle,Vector2.ONE*scale_factor)
		_plate(62,8,SHADE,.72)
		_plate(58,8,GOLD,.72)
		_plate(50,8,INK,.72)
		_plate(29,4,LIGHT,.68)
		_plate(18,4,Color("#ce4851"),.6)
		draw_set_transform(mid,angle,Vector2.ONE*scale_factor)
	for step in [[132,DARK],[123,SHADE],[117,LIGHT],[110,GOLD],[99,SHADE],[95,DARK],[84,GOLD],[79,INK]]:
		_plate(step[0],12,step[1],1.14)
	for i in 24:
		var a := i*PI/12
		draw_circle(Vector2(118*cos(a),103*sin(a)),3,LIGHT)
	for i in [-1,0,1]:
		_star(Vector2(33*i,-38+abs(i)*4),13 if i==0 else 8)
	var font := ThemeDB.fallback_font
	draw_string(font,Vector2(-90,12),"R B",HORIZONTAL_ALIGNMENT_CENTER,180,40,LIGHT)
	draw_line(Vector2(-55,23),Vector2(55,23),GOLD,2)
	draw_string(font,Vector2(-90,44),"WORLD",HORIZONTAL_ALIGNMENT_CENTER,180,15,LIGHT)
	draw_set_transform(Vector2.ZERO)


func _star(origin: Vector2, radius: float) -> void:
	var points := PackedVector2Array()
	for i in 10:
		points.append(origin + Vector2.UP.rotated(i*PI/5)*radius*(1 if i%2==0 else .45))
	draw_colored_polygon(points,LIGHT)
