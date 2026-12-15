extends Control

var left := Color.WHITE
var right := Color.WHITE
var hero_id := ""
var rival_id := ""
const INK := Color("#100e21")
const GOLD := Color("#ffd05b")
const ICE := Color("#65cfff")
const ROSE := Color("#ff5369")
const ACTION_DURATION := 1.05
var pop := 0.0
var impact := 0.0
var action_pose := 0.0
var action_clock := ACTION_DURATION
var action_active := false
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
		action_clock = 0.0
		action_pose = 0.0
		impact = 0.0
		action_active = true
	if sound == "crowd":
		pop = 1.0
	if not GameState.muted:
		if sounds.is_empty():
			_prepare_sounds()
		player.stream = sounds[sound]
		player.play()


func _process(delta: float) -> void:
	clock += delta
	if action_active:
		action_clock = minf(action_clock + delta, ACTION_DURATION)
		var progress := action_clock / ACTION_DURATION
		# Clear wind-up, a held contact beat, then a readable recovery. The
		# impact flash is shorter than the full body motion.
		if progress < 0.28:
			action_pose = 0.24 * smoothstep(0.0, 0.28, progress)
		elif progress < 0.48:
			action_pose = lerpf(0.24, 1.0, smoothstep(0.28, 0.48, progress))
		elif progress < 0.62:
			action_pose = 1.0
		else:
			action_pose = 1.0 - smoothstep(0.62, 1.0, progress)
		impact = smoothstep(0.39, 0.49, progress) * (1.0 - smoothstep(0.61, 0.77, progress))
		if action_clock >= ACTION_DURATION:
			action_active = false
			action_pose = 0.0
			impact = 0.0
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
		var center_x: float = w * (0.5 - 0.14 * dir)
		var drift := w * (0.018 if dir == side else 0.024) * action_pose
		var foot := Vector2(center_x + side * drift, h * 0.80)
		draw_ellipse_shadow(foot)
		var turn := -dir * 0.035 + (0.055 if dir == side else -0.045) * action_pose
		draw_set_transform(foot, turn, Vector2(dir,1) * minf(h / 195, 1.58))
		_fighter(left if dir == 1 else right, dir, hero_id if dir == 1 else rival_id)
		draw_set_transform(Vector2.ZERO)
	if impact > 0.12:
		var hit := Vector2(w*(.5+.085*side), h*.47)
		for i in 9:
			var ray := Vector2.UP.rotated(i*TAU/9)
			draw_line(hit+ray*9, hit+ray*29, Color(1,.84,.53,impact),2.0,true)


func draw_ellipse_shadow(foot: Vector2) -> void:
	draw_set_transform(foot,0,Vector2(1,0.22))
	draw_circle(Vector2.ZERO,40,Color("#171625"))
	draw_set_transform(Vector2.ZERO)


func _outline_shape(points: PackedVector2Array, fill: Color, width := 2.5) -> void:
	draw_colored_polygon(points, fill)
	for i in range(points.size()):
		draw_line(points[i], points[(i + 1) % points.size()], INK, width, true)


func _fighter(tint: Color, dir: int, id: String) -> void:
	# Simple, connected comic-book shapes read better at match scale than a
	# stack of outlined circles and tubes. Local +X faces the opponent.
	var pose := action_pose if dir == side else 0.0
	var recoil := action_pose if dir != side else 0.0
	var bob := sin(clock * 2.0 + dir) * 0.45
	var skin := Color("#efaa78")
	if id in ["technician", "iron_jaw", "quinn", "chainsaw_malone"]:
		skin = Color("#a95d3d")
	elif id in ["the_taxman", "north", "velvet"]:
		skin = Color("#c77b56")
	var shade := skin.darkened(.2)
	var hip_y := -46.0 + bob
	var shoulder_y := -81.0 + bob
	var torso_x := -recoil * 2.0
	var hair := INK
	if id in ["heel", "golden_boy"]:
		hair = Color("#d9a83e")
	elif id in ["technician", "chainsaw_malone"]:
		hair = Color("#c6c4bf")
	elif id in ["tommy_turnbuckle", "rookie_reynolds"]:
		hair = Color("#a8482a")

	# Far leg: a single bent silhouette with a boot cap, not separately
	# outlined bone segments that visually collide at the knee and ankle.
	_outline_shape(PackedVector2Array([
		Vector2(-9, hip_y), Vector2(-19, hip_y + 14), Vector2(-22, hip_y + 25),
		Vector2(-17, hip_y + 35), Vector2(-9, hip_y + 34),
		Vector2(-9, hip_y + 25), Vector2(-5, hip_y + 13), Vector2(5, hip_y + 1)]), skin)
	_outline_shape(PackedVector2Array([
		Vector2(-18, hip_y + 31), Vector2(-9, hip_y + 31),
		Vector2(-7, -7), Vector2(-7, -3), Vector2(-27, -3), Vector2(-25, -7)]),
		tint.darkened(.28), 2)

	# Rear guard arm; the torso overlaps its shoulder joint cleanly.
	_outline_shape(PackedVector2Array([
		Vector2(torso_x - 15, shoulder_y + 3), Vector2(torso_x - 8, shoulder_y + 2),
		Vector2(torso_x - 13, shoulder_y + 13), Vector2(torso_x - 22, shoulder_y + 20),
		Vector2(torso_x - 17, shoulder_y + 26), Vector2(torso_x - 23, shoulder_y + 29),
		Vector2(torso_x - 31, shoulder_y + 22), Vector2(torso_x - 29, shoulder_y + 16)]), skin)
	draw_line(Vector2(torso_x - 22, shoulder_y + 23), Vector2(torso_x - 17, shoulder_y + 27), Color("#f5eee7"), 3, true)

	# Neck and one tapered chest shape connect shoulder, waist and hips.
	_outline_shape(PackedVector2Array([
		Vector2(torso_x - 5, shoulder_y - 2), Vector2(torso_x + 8, shoulder_y - 2),
		Vector2(torso_x + 7, shoulder_y + 9), Vector2(torso_x - 5, shoulder_y + 9)]), skin, 2)
	_outline_shape(PackedVector2Array([
		Vector2(torso_x - 18, shoulder_y + 1), Vector2(torso_x - 7, shoulder_y - 3),
		Vector2(torso_x + 9, shoulder_y - 3), Vector2(torso_x + 20, shoulder_y + 3),
		Vector2(torso_x + 18, shoulder_y + 16), Vector2(torso_x + 12, hip_y - 2),
		Vector2(torso_x + 8, hip_y + 1), Vector2(torso_x - 11, hip_y + 1),
		Vector2(torso_x - 16, shoulder_y + 17)]), skin, 3)
	draw_line(Vector2(torso_x - 11, shoulder_y + 5), Vector2(torso_x + 1, shoulder_y + 9), skin.lightened(.16), 2, true)
	draw_line(Vector2(torso_x + 2, shoulder_y + 13), Vector2(torso_x + 4, hip_y - 4), shade, 1.5, true)

	# Trunks define the waist and hide the leg/torso joins.
	_outline_shape(PackedVector2Array([
		Vector2(-15, hip_y - 7), Vector2(15, hip_y - 7),
		Vector2(16, hip_y + 4), Vector2(8, hip_y + 9),
		Vector2(-10, hip_y + 9), Vector2(-16, hip_y + 3)]), tint.darkened(.12), 2.5)
	draw_line(Vector2(-13, hip_y - 5), Vector2(13, hip_y - 5), GOLD if id == "heel" else tint.lightened(.35), 2.2, true)

	# Near leg sits in front of the far one. Knee pad and boot are clean inset
	# details with no extra limb circles at the joints.
	_outline_shape(PackedVector2Array([
		Vector2(5, hip_y + 8), Vector2(16, hip_y + 16), Vector2(20, hip_y + 27),
		Vector2(18, hip_y + 38), Vector2(9, hip_y + 39),
		Vector2(7, hip_y + 30), Vector2(1, hip_y + 20), Vector2(-7, hip_y + 11)]), skin)
	_outline_shape(PackedVector2Array([
		Vector2(9, hip_y + 16), Vector2(19, hip_y + 15),
		Vector2(20, hip_y + 23), Vector2(9, hip_y + 24)]), tint, 2)
	_outline_shape(PackedVector2Array([
		Vector2(10, hip_y + 32), Vector2(18, hip_y + 32),
		Vector2(20, -7), Vector2(28, -3), Vector2(7, -3), Vector2(8, -7)]),
		tint.darkened(.28), 2)
	draw_line(Vector2(11, -9), Vector2(18, -9), tint.lightened(.38), 2)

	# Head is one readable oval with a small ear, hair cap or mask, and only a
	# few facial marks. The previous many-part face was too noisy at this size.
	var head := Vector2(torso_x + 3, shoulder_y - 18 - bob)
	var masked := id in ["high_flyer", "masked_menace", "the_immortal", "north"]
	draw_circle(head + Vector2(-8, 1), 3.3, shade)
	draw_circle(head, 11.5, INK)
	draw_circle(head + Vector2(1, 0), 9.2, skin)
	if masked:
		_outline_shape(PackedVector2Array([
			head + Vector2(-8, -5), head + Vector2(-2, -10), head + Vector2(8, -6),
			head + Vector2(8, 1), head + Vector2(2, 0), head + Vector2(-2, 4),
			head + Vector2(-8, 1)]), tint, 1.8)
		draw_line(head + Vector2(-6, -2), head + Vector2(1, -3), Color.WHITE, 1.8, true)
	else:
		_outline_shape(PackedVector2Array([
			head + Vector2(-9, -2), head + Vector2(-10, -7), head + Vector2(-5, -12),
			head + Vector2(3, -12), head + Vector2(9, -7), head + Vector2(7, -3),
			head + Vector2(1, -6), head + Vector2(-3, -4)]), hair, 1.5)
		draw_line(head + Vector2(-1, -1), head + Vector2(6, -2), INK, 2, true)
		draw_circle(head + Vector2(5, -1), 1.4, Color.WHITE)
		draw_line(head + Vector2(6, 5), head + Vector2(9, 4), INK, 1.4, true)

	# Lead arm is one continuous shape. It slowly extends during the strike,
	# then folds back to guard during recovery.
	var fist_x := 20.0 + pose * 24.0
	var fist_y := shoulder_y + 17.0 - pose * 9.0
	_outline_shape(PackedVector2Array([
		Vector2(torso_x + 10, shoulder_y + 2), Vector2(torso_x + 17, shoulder_y + 2),
		Vector2(torso_x + 25, shoulder_y + 10), Vector2(torso_x + 23, shoulder_y + 16),
		Vector2(torso_x + fist_x - 2, fist_y - 4), Vector2(torso_x + fist_x + 5, fist_y - 4),
		Vector2(torso_x + fist_x + 8, fist_y + 2), Vector2(torso_x + fist_x + 3, fist_y + 7),
		Vector2(torso_x + fist_x - 4, fist_y + 4), Vector2(torso_x + 16, shoulder_y + 20),
		Vector2(torso_x + 9, shoulder_y + 13)]), skin, 2.8)
	# A small wrist wrap is inset on the forearm rather than another outlined part.
	draw_line(Vector2(torso_x + fist_x - 5, fist_y - 3), Vector2(torso_x + fist_x - 5, fist_y + 3), Color("#f5eee7"), 2.5, true)
