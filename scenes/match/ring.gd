extends Control

var left := Color.WHITE
var right := Color.WHITE
var hero_id := ""
var rival_id := ""
const INK := Color("#100e21")
const GOLD := Color("#ffd05b")
const ICE := Color("#65cfff")
const ROSE := Color("#ff5369")
var pop := 0.0
var impact := 0.0
var side := 1
var clock := 0.0
var player := AudioStreamPlayer.new()
# WAV data is immutable and shared across bouts. Playback remains per ring.
static var sounds := {}
static var spectator: ImageTexture

func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	clip_contents = true
	add_child(player)
	if spectator == null:
		# One white silhouette shared by every tint and every bout. Adjacent
		# texture draws can batch, unlike separate circle and line primitives.
		var mask := Image.create(9, 18, false, Image.FORMAT_RGBA8)
		mask.fill(Color.TRANSPARENT)
		mask.fill_rect(Rect2i(0, 9, 9, 9), Color.WHITE)
		for y in 8:
			for x in 9:
				if Vector2(x - 4, y - 3.5).length_squared() <= 16.0:
					mask.set_pixel(x, y, Color.WHITE)
		spectator = ImageTexture.create_from_image(mask)


static func _prepare_sounds() -> void:
	# Short, locally synthesized bell, mat impact and audience swells.
	for sound in ["bell","bump","crowd"]:
		var stream := AudioStreamWAV.new()
		stream.format = AudioStreamWAV.FORMAT_16_BITS
		stream.mix_rate = 22050
		var bytes := PackedByteArray()
		var frames := 4800 if sound == "bump" else 18000
		bytes.resize(frames * 2)
		var noise := RandomNumberGenerator.new()
		noise.seed = 901
		var smooth := 0.0
		for i in frames:
			var t := float(i) / stream.mix_rate
			smooth = 0.73 * smooth + 0.27 * noise.randf_range(-1,1)
			var wave := 0.55 * (sin(TAU*796*t) + 0.35*sin(TAU*1720*t)) * exp(-6*t)
			if sound == "bump":
				wave = (sin(TAU*(105-200*t)*t)*0.75 + smooth*0.25) * exp(-25*t)
			elif sound == "crowd":
				wave = smooth * sin(PI*i/frames)
			bytes.encode_s16(i*2, int(wave*16000))
		stream.data = bytes
		sounds[sound] = stream


func cue(sound: String, direction := 1) -> void:
	side = direction
	if sound == "bump":
		impact = 1.0
	if sound == "crowd":
		pop = 1.0
	if not GameState.muted:
		if sounds.is_empty():
			_prepare_sounds()
		player.stream = sounds[sound]
		player.play()


func _process(delta: float) -> void:
	clock += delta
	impact = maxf(0, impact - delta * 4)
	pop = maxf(0, pop - delta)
	queue_redraw()


func _arena(w: float, h: float) -> void:
	draw_rect(Rect2(Vector2.ZERO,size), INK)
	for row in 3:
		var y := h * (.19 + .105 * row)
		draw_line(Vector2(0,y), Vector2(w,y), Color("#292642"), h * .05)
		draw_line(Vector2(0,y), Vector2(w,y), Color("#514a72"), 2)
	for side_x in [0.16, 0.84]:
		var lamp := Vector2(w*side_x, .061*h)
		var light := ICE if side_x < .5 else ROSE
		var target := Vector2(w - lamp.x, .60*h)
		draw_polygon(PackedVector2Array([lamp-Vector2(33,0),lamp+Vector2(33,0),
				target+Vector2(.28*w,0),target-Vector2(.28*w,0)]),
			PackedColorArray([Color(light,.4),Color(light,.4),Color(light,0),Color(light,0)]))
		for i in range(-2,3):
			var p := lamp + Vector2(i*17,0)
			draw_circle(p,13,Color(light,.16))
			draw_circle(p,7,light)
			draw_circle(p,5,Color.WHITE)


func _canvas(w: float, h: float) -> void:
	var a := Vector2(.13*w,.55*h)
	var b := Vector2(.87*w,.55*h)
	var c := Vector2(.99*w,.91*h)
	var d := Vector2(.01*w,.91*h)
	draw_polygon(PackedVector2Array([a,b,c,d]), PackedColorArray([
		Color("#6b83a5"),Color("#866783"),Color("#4c405f"),Color("#424b6b")]))
	draw_polyline(PackedVector2Array([d,a,b,c,d]),Color("#afb3cb"),3,true)
	# A foreshortened centre crest sits beneath the wrestlers.
	draw_set_transform(Vector2(.5*w,.72*h),0,Vector2(w/590,h/960))
	var mark := Color("#cec6e07a")
	draw_arc(Vector2.ZERO,86,0,TAU,48,mark,5,true)
	draw_arc(Vector2.ZERO,77,0,TAU,48,mark,2,true)
	draw_string(ThemeDB.fallback_font,Vector2(-70,22),"RB",HORIZONTAL_ALIGNMENT_CENTER,140,66,mark)
	draw_set_transform(Vector2.ZERO)
	for i in 3:
		var y := (.27+i*.095)*h
		var rope: Color = [ROSE, Color("#e8dcec"), ICE][i]
		draw_line(Vector2(a.x,y+2),Vector2(b.x,y+2),INK,5)
		draw_line(Vector2(a.x,y),Vector2(b.x,y),rope,3)
	for x in [a.x,b.x]:
		var pad := ICE if x < .5*w else ROSE
		draw_rect(Rect2(x-6,.21*h,12,.35*h),INK)
		draw_rect(Rect2(x-4,.21*h,4,.34*h),Color("#9c96ae"))
		for i in 3:
			var y := (.27+i*.095)*h
			draw_rect(Rect2(x-13,y-11,26,22),INK)
			draw_rect(Rect2(x-10,y-8,20,16),pad.darkened(.23))
			draw_rect(Rect2(x-10,y-8,20,4),pad)
	draw_rect(Rect2(d.x,d.y,c.x-d.x,h-d.y),Color("#221e36"))
	for i in 2:
		var col := ICE if i == 0 else ROSE
		var x := d.x if i == 0 else .67*w
		draw_rect(Rect2(x,d.y,.32*w,4),col)
		draw_rect(Rect2(x,d.y+8,.32*w,2),col.darkened(.4))
	draw_string(ThemeDB.fallback_font,Vector2(0,h*.975),"R O P E B R E A K",HORIZONTAL_ALIGNMENT_CENTER,w,16,GOLD)


func _draw() -> void:
	var w := size.x
	var h := size.y
	if w < 1 or h < 1:
		return
	_arena(w,h)
	var arms := PackedVector2Array()
	var tints := PackedColorArray()
	for row in 3:
		for i in 35:
			var x := (i + 0.5 + 0.5 * (row % 2)) * (w - 8.0) / 35.0
			var y := h * (0.16 + 0.105 * row) + sin(clock*4+i*2.4+row)*(2+pop*7)
			var tint := Color("#494269").lerp(ICE if x < w*.5 else ROSE, .17*(i%3)).lightened(pop * 0.35 + (sin(i*12.3+row)*.07))
			if (i+row*2)%5 == 1:
				arms.append(Vector2(x,y+6))
				arms.append(Vector2(x+6,y-5-pop*12))
				tints.append(tint)
			draw_texture(spectator, Vector2(x-4.5,y-4), tint)
	draw_multiline_colors(arms, tints, 2.5)
	_canvas(w,h)
	for dir: int in [1,-1]:
		var x: float = w*(0.5-0.14*dir)+side*impact*(w*.14 if dir==side else 12)
		var foot := Vector2(x,h*.80)
		draw_ellipse_shadow(foot)
		draw_set_transform(foot, -dir*0.08 + side*impact*0.21, Vector2(dir,1)*minf(h/195,1.58))
		_fighter(left if dir == 1 else right, dir, hero_id if dir == 1 else rival_id)
		draw_set_transform(Vector2.ZERO)
	if impact > 0.55:
		var hit := Vector2(w*(.5+.085*side), h*.47)
		for i in 9:
			var ray := Vector2.UP.rotated(i*TAU/9)
			draw_line(hit+ray*9, hit+ray*29, Color(1,.84,.53,impact),2.0,true)


func draw_ellipse_shadow(foot: Vector2) -> void:
	draw_set_transform(foot,0,Vector2(1,0.22))
	draw_circle(Vector2.ZERO,40,Color("#171625"))
	draw_set_transform(Vector2.ZERO)


func _outline_shape(points: PackedVector2Array, fill: Color, width := 3.0) -> void:
	draw_colored_polygon(points, fill)
	for i in points.size():
		draw_line(points[i], points[(i + 1) % points.size()], INK, width, true)


func _stroke(a: Vector2, b: Vector2, color: Color, width: float, edge := INK) -> void:
	draw_line(a, b, edge, width + 4.0, true)
	draw_line(a, b, color, width, true)
	draw_circle(a, width * .5, color)
	draw_circle(b, width * .5, color)


func _fighter(tint: Color, dir: int, id: String) -> void:
	# A planted, side-facing wrestling guard: broad shoulders, a real waist,
	# separated legs and bent arms. The local +X axis always faces the opponent;
	# _draw mirrors it for the other corner.
	var bob := sin(clock * 4.2 + dir) * 1.1
	var breath := sin(clock * 2.8 + dir) * 1.0
	var skin := Color("#efaa78")
	if id in ["technician", "iron_jaw", "quinn", "chainsaw_malone"]:
		skin = Color("#a95d3d")
	elif id in ["the_taxman", "north", "velvet"]:
		skin = Color("#c77b56")
	var highlight := skin.lightened(.15)
	var shadow := skin.darkened(.22)
	var hip := Vector2(0, -47 + bob)
	var torso_top := Vector2(1, -83 + bob + breath)
	var head := Vector2(4, -101 + bob + breath)
	var knee_back := Vector2(-14, -25 + bob)
	var knee_front := Vector2(13, -27 + bob)
	var ankle_back := Vector2(-17, -7)
	var ankle_front := Vector2(16, -7)
	var attack := impact if side == dir else 0.0
	var hair := INK
	if id in ["heel", "golden_boy"]:
		hair = Color("#d9a83e")
	elif id in ["technician", "chainsaw_malone"]:
		hair = Color("#c6c4bf")
	elif id in ["tommy_turnbuckle", "rookie_reynolds"]:
		hair = Color("#a8482a")

	# Far leg and boot sit behind the hips. Skin-tone thighs and colored boots
	# read as a wrestler instead of two disconnected colored sticks.
	_stroke(hip + Vector2(-7, -1), knee_back, skin, 15)
	_stroke(knee_back, ankle_back + Vector2(0, 5), tint.darkened(.12), 11)
	_outline_shape(PackedVector2Array([
		Vector2(ankle_back.x - 9, -10), Vector2(ankle_back.x + 7, -10),
		Vector2(ankle_back.x + 13, -3), Vector2(ankle_back.x - 12, -3)]),
		tint.darkened(.28), 3)
	draw_line(Vector2(ankle_back.x - 7, -8), Vector2(ankle_back.x + 3, -8), Color("#eee6dc"), 2)

	# Rear arm in a compact guard, drawn behind the torso.
	var rear_shoulder := torso_top + Vector2(-12, 4)
	var rear_elbow := torso_top + Vector2(-23, 18)
	var rear_hand := torso_top + Vector2(-11, 28)
	_stroke(rear_shoulder, rear_elbow, skin, 13)
	_stroke(rear_elbow, rear_hand, skin, 11)
	_stroke(rear_hand, rear_hand + Vector2(5, 1), Color("#f6ede3"), 9)

	# Chest and tapered abdomen with a visible shoulder line and subtle muscle
	# shading. The torso stays broad up top and narrows naturally into trunks.
	var torso := PackedVector2Array([
		torso_top + Vector2(-19, 0), torso_top + Vector2(8, -2),
		torso_top + Vector2(22, 7), torso_top + Vector2(18, 23),
		hip + Vector2(13, -3), hip + Vector2(-13, -3),
		torso_top + Vector2(-20, 20)])
	_outline_shape(torso, skin, 3.5)
	draw_line(torso_top + Vector2(-12, 6), torso_top + Vector2(3, 11), highlight, 3, true)
	draw_line(torso_top + Vector2(5, 15), torso_top + Vector2(8, 21), shadow, 2, true)
	draw_line(torso_top + Vector2(2, 23), hip + Vector2(2, -7), shadow, 1.5, true)
	# Neck and clavicle catch light, giving the head a cleaner connection.
	_stroke(torso_top + Vector2(0, -3), head + Vector2(-1, 10), skin, 10)
	draw_line(torso_top + Vector2(-13, 5), torso_top + Vector2(1, 8), highlight, 2, true)

	# Trunks, waistband and colored side piping identify each corner's kit.
	_outline_shape(PackedVector2Array([
		hip + Vector2(-15, -9), hip + Vector2(15, -9),
		hip + Vector2(17, 3), hip + Vector2(8, 9),
		hip + Vector2(-11, 8), hip + Vector2(-17, 1)]),
		tint.darkened(.12), 3)
	draw_line(hip + Vector2(-14, -7), hip + Vector2(14, -7), GOLD if id == "heel" else tint.lightened(.35), 3, true)
	draw_line(hip + Vector2(11, -3), hip + Vector2(14, 3), tint.lightened(.4), 2, true)

	# Near leg sets the stance; a padded knee and high-laced boot add readable
	# wrestling gear at the small on-screen scale.
	_stroke(hip + Vector2(7, 1), knee_front, skin, 16)
	_outline_shape(PackedVector2Array([
		knee_front + Vector2(-8, -6), knee_front + Vector2(8, -6),
		knee_front + Vector2(9, 5), knee_front + Vector2(-7, 6)]), tint, 2.5)
	_stroke(knee_front + Vector2(1, 5), ankle_front + Vector2(0, 4), tint.darkened(.08), 11)
	draw_line(Vector2(ankle_front.x - 5, -12), Vector2(ankle_front.x + 5, -12), tint.lightened(.4), 2)
	_outline_shape(PackedVector2Array([
		Vector2(ankle_front.x - 8, -10), Vector2(ankle_front.x + 8, -10),
		Vector2(ankle_front.x + 14, -3), Vector2(ankle_front.x - 11, -3)]),
		tint.darkened(.28), 3)
	draw_line(Vector2(ankle_front.x - 6, -8), Vector2(ankle_front.x + 3, -8), Color("#eee6dc"), 2)

	# Head: ears, jaw, hairline, one clear eye and nose in a 3/4 profile.
	var mask := id in ["high_flyer", "masked_menace", "the_immortal", "north"]
	draw_circle(head + Vector2(-9, 1), 4, shadow)
	draw_circle(head, 12, INK)
	draw_circle(head + Vector2(1, 0), 9.5, tint if mask else skin)
	if mask:
		var mask_shape := PackedVector2Array([
			head + Vector2(-8, -6), head + Vector2(0, -10), head + Vector2(9, -6),
			head + Vector2(8, 2), head + Vector2(2, 1), head + Vector2(-2, 5),
			head + Vector2(-8, 2)])
		_outline_shape(mask_shape, tint.lightened(.12), 2)
		draw_line(head + Vector2(-7, -2), head + Vector2(1, -3), Color.WHITE, 2, true)
		draw_line(head + Vector2(2, 5), head + Vector2(8, 4), skin, 3, true)
	else:
		# swept-back hair cap; the silhouette changes slightly by persona
		var fringe := PackedVector2Array([
			head + Vector2(-9, -1), head + Vector2(-10, -8), head + Vector2(-4, -13),
			head + Vector2(4, -12), head + Vector2(10, -7), head + Vector2(8, -3),
			head + Vector2(1, -6), head + Vector2(-3, -3)])
		_outline_shape(fringe, hair, 1.5)
		if id in ["powerhouse", "iron_jaw", "chainsaw_malone"]:
			draw_arc(head + Vector2(-1, 3), 9, .35, 2.9, 12, hair, 3, true)
		draw_line(head + Vector2(-1, -1), head + Vector2(6, -2), INK, 2.5, true)
		draw_circle(head + Vector2(5, -1), 1.7, Color.WHITE)
		draw_line(head + Vector2(8, 1), head + Vector2(12, 3), shadow, 2, true)
		draw_line(head + Vector2(5, 6), head + Vector2(9, 5), INK, 1.5, true)
	if id in ["quinn", "tommy_turnbuckle", "chainsaw_malone"]:
		draw_line(head + Vector2(-6, -4), head + Vector2(8, -7), tint.lightened(.42), 2.5, true)

	# Near arm frames the face in a guard, then shoots forward on impact.
	var front_shoulder := torso_top + Vector2(14, 3)
	var front_elbow := torso_top + Vector2(22, 18)
	var reach := 31.0 + attack * 22.0
	var front_fist := torso_top + Vector2(reach, 21 - attack * 9.0)
	_stroke(front_shoulder, front_elbow, skin, 15)
	_stroke(front_elbow, front_fist - Vector2(4, 0), skin, 12)
	_stroke(front_fist - Vector2(5, 0), front_fist + Vector2(3, 0), Color("#f6ede3"), 10)
	draw_circle(front_fist + Vector2(6, -1), 6.5, INK)
	draw_circle(front_fist + Vector2(6, -1), 4.7, skin)
	draw_circle(front_fist + Vector2(7, -3), 1.8, highlight)
	# Small knee and boot details keep the silhouette legible against the mat.
	draw_line(knee_front + Vector2(-5, 1), knee_front + Vector2(5, 1), tint.lightened(.45), 1.5, true)
