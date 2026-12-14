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


func _fighter(tint: Color, dir: int, id: String) -> void:
	var skin := Color("#f6a269")
	if id in ["technician","iron_jaw","quinn"]:
		skin = Color("#ac5733")
	var hip := Vector2(0,-43+2*sin(clock*4.8+dir))
	var shoulder := hip + Vector2(4,-36)
	for d: int in [-1,1]:
		var knee := Vector2(d*17+5,-23)
		var ankle := Vector2(d*24,-5)
		draw_polyline(PackedVector2Array([hip,knee,ankle]),INK,18,true)
		draw_line(hip,knee,skin,12,true)
		draw_line(knee,ankle,tint,12,true)
		draw_circle(knee,9,INK)
		draw_circle(knee,6,tint.darkened(.3))
		draw_line(ankle-Vector2(7,0),ankle+Vector2(11,0),INK,11)
		draw_line(ankle-Vector2(7,3),ankle+Vector2(7,-3),tint,4)
	draw_line(hip,shoulder,INK,36,true)
	draw_line(hip,shoulder,tint,30,true)
	draw_colored_polygon(PackedVector2Array([shoulder+Vector2(-10,0),shoulder+Vector2(18,0),
		shoulder+Vector2(13,21)]),skin)
	draw_line(hip-Vector2(16,0),hip+Vector2(16,0),INK,14)
	draw_line(hip-Vector2(16,5),hip+Vector2(16,-5),GOLD,3)
	var head := shoulder+Vector2(4,-16)
	var mask := id in ["high_flyer","masked_menace","the_immortal","north"]
	var hair := INK
	if id in ["heel","golden_boy"]:
		hair = GOLD
	elif id in ["technician","chainsaw_malone"]:
		hair = Color("#d2cbc2")
	elif id in ["tommy_turnbuckle","rookie_reynolds"]:
		hair = Color("#a84723")
	draw_circle(head,16,INK)
	draw_circle(head,13,tint if mask else skin)
	if mask:
		draw_polyline(PackedVector2Array([head+Vector2(-10,-9),head+Vector2(2,0),head+Vector2(7,-11)]),Color.WHITE,4,true)
		draw_line(head+Vector2(2,8),head+Vector2(10,6),skin,5)
	elif id != "iron_jaw":
		draw_arc(head,11,PI*.85,TAU-.72,12,hair,7,true)
		draw_circle(head+Vector2(4,-11),5,hair)
	if id in ["powerhouse","technician","iron_jaw","chainsaw_malone"]:
		draw_arc(head,10,.52,2.85,12,hair,7,true)
	if id in ["quinn","tommy_turnbuckle","chainsaw_malone"]:
		draw_line(head-Vector2(14,6),head+Vector2(12,-6),tint,5)
	draw_line(head-Vector2(2,2),head+Vector2(12,0),INK,5)
	draw_circle(head+Vector2(7,-1),2,GOLD if id == "heel" else Color.WHITE)
	for d: int in [-1,1]:
		var arm := shoulder+Vector2(13*d,0)
		var elbow := arm+Vector2(6,20)
		var fist := shoulder+Vector2(32+d*9+(impact*22 if side==dir else 0),-1+2*d)
		var joints := PackedVector2Array([arm,elbow,fist])
		draw_polyline(joints,INK,17,true)
		draw_polyline(joints,skin,12,true)
		draw_circle(arm,10,INK)
		draw_circle(arm,8,skin)
		draw_circle(elbow,8,INK)
		draw_circle(elbow,6,tint)
		draw_line(elbow.lerp(fist,.42),fist,Color("#f7efe2"),12,true)
		draw_circle(fist,9,INK)
		draw_circle(fist,7,skin)
		draw_circle(fist+Vector2(1,-3),3,skin.lightened(.32))
