extends Control

var left := Color.WHITE
var right := Color.WHITE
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


func _draw() -> void:
	var w := size.x
	var h := size.y
	draw_rect(Rect2(Vector2.ZERO,size),Color("#171626"))
	var arms := PackedVector2Array()
	var tints := PackedColorArray()
	for row in 3:
		for i in 35:
			var x := (i + 0.5 + 0.5 * (row % 2)) * (w - 8.0) / 35.0
			var y := h * (0.16 + 0.105 * row) + sin(clock*4+i*2.4+row)*(2+pop*7)
			var tint := Color("#444064").lightened(pop * 0.35 + (sin(i*12.3+row)*.07))
			if (i+row*2)%5 == 1:
				arms.append(Vector2(x,y+6))
				arms.append(Vector2(x+6,y-5-pop*12))
				tints.append(tint)
			draw_texture(spectator, Vector2(x-4.5,y-4), tint)
	draw_multiline_colors(arms, tints, 2.5)
	draw_colored_polygon(PackedVector2Array([Vector2(0.13*w,0.56*h),Vector2(.87*w,.56*h),Vector2(.98*w,.95*h),Vector2(.02*w,.95*h)]),Color("#39374e"))
	for x in [0.13*w,0.87*w]:
		draw_line(Vector2(x,.23*h),Vector2(x,.57*h),Color("#9691a2"),7)
	for i in 3:
		var y := (.26+i*.10)*h
		draw_line(Vector2(w*.13,y),Vector2(w*.87,y),Color("#e55260") if i == 0 else Color("#b1aaca"),2)
	for dir: int in [1,-1]:
		var x: float = w*(0.5-0.14*dir)+side*impact*(w*.14 if dir==side else 12)
		var foot := Vector2(x,h*.80)
		draw_ellipse_shadow(foot)
		draw_set_transform(foot, -dir*0.08 + side*impact*0.21, Vector2(dir,1)*minf(h/195,1.35))
		_fighter(left if dir == 1 else right, dir)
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


func _fighter(tint: Color, dir: int) -> void:
	var suit := Color("#110f1c")
	var bob := 2.0*sin(clock*4.8+dir)
	var hip := Vector2(0,-43+bob)
	var shoulder := hip + Vector2(4,-36)
	for d: int in [-1,1]:
		var knee := Vector2(d*17+5,-23)
		var ankle := Vector2(d*24,-5)
		draw_polyline(PackedVector2Array([hip,knee,ankle]),suit,15,true)
		draw_line(knee,ankle,tint,11,true)
		draw_line(ankle-Vector2(5,0),ankle+Vector2(11,0),suit,10)
	draw_line(hip,shoulder,tint,32,true)
	draw_line(hip-Vector2(16,0),hip+Vector2(16,0),suit,12)
	var head := shoulder+Vector2(4,-18)
	draw_circle(head,14,suit)
	draw_circle(head,11,tint)
	draw_line(head-Vector2(3,1),head+Vector2(11,-1),suit,5)
	draw_circle(head+Vector2(6,0),2,Color.WHITE)
	for d: int in [-1,1]:
		var arm := shoulder+Vector2(10*d,0)
		var elbow := arm+Vector2(5,20)
		var fist := shoulder+Vector2(24+d*11+(impact*22 if side==dir else 0),-4+6*d)
		draw_polyline(PackedVector2Array([arm,elbow,fist]),suit,12,true)
		draw_circle(arm,8,tint)
		draw_circle(fist,7,Color("#f4e2cc"))
