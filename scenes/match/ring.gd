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
var move_style := "strike"
var windup := 0.0

func select_move(label: String, kind: String) -> void:
	var n := label.to_lower()
	move_style = "strike"
	if kind == "Grapple" or "slam" in n or "suplex" in n or "ddt" in n:
		move_style = "throw"
	if kind == "Submission":
		move_style = "hold"
	if kind == "Aerial":
		move_style = "aerial"
	elif "kick" in n or "boot" in n:
		move_style = "kick"
	elif "chop" in n or "lariat" in n or "clothesline" in n:
		move_style = "sweep"
	if kind == "Pin":
		move_style = "pin"
	if "suplex" in n:
		move_style = "suplex"
	elif "powerbomb" in n:
		move_style = "powerbomb"
	elif "dropkick" in n:
		move_style = "aerial"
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
	if sound == "bump":
		side = direction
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
		windup = sin(PI * clampf(progress / .28, 0.0, 1.0))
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
		var scale_factor := minf(h / 195, 1.58)
		var center_x: float = w * (0.5 - 0.14 * dir)
		var contact := action_pose
		var attacker := dir == side
		var close_gap := minf(w * .14, 48.0 * scale_factor)
		var drift := dir * close_gap * contact if attacker else side * 9.0 * contact
		var foot := Vector2(center_x + drift, h * .80)
		draw_ellipse_shadow(foot)
		var turn := 0.0
		var lift := 0.0
		if move_style in ["throw","suplex","powerbomb"] and action_active:
			if attacker:
				turn = -dir * .23 * contact
			else:
				var phase := action_clock / ACTION_DURATION
				lift = (75.0 if move_style == "powerbomb" else 48.0) * smoothstep(.18,.43,phase) * (1.0-smoothstep(.48,.64,phase)) * scale_factor
				turn = side * (2.8 if move_style == "suplex" else 1.5) * contact
		elif move_style == "aerial" and attacker:
			lift = 35.0 * contact * scale_factor
			turn = dir * .55 * contact
		elif move_style == "pin" or move_style == "hold":
			turn = dir * (1.15 if attacker else -1.35) * contact
			foot.y -= 12.0 * contact * scale_factor
		else:
			turn = dir * (.10 if attacker else -.23) * contact
		if attacker:
			foot.x -= dir * 12.0 * windup * scale_factor
		foot.y -= lift
		draw_set_transform(foot, turn, Vector2(dir,1) * scale_factor)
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


# Joint-driven illustration: each limb follows an articulated pose, with
# tapered silhouettes and inset lighting instead of rigid overlapping blocks.
func _limb(a: Vector2, b: Vector2, wa: float, wb: float, col: Color) -> void:
	var n := (b-a).normalized().orthogonal()
	_outline_shape(PackedVector2Array([a+n*wa,b+n*wb,b-n*wb,a-n*wa]),col,1.8)
	draw_colored_polygon(PackedVector2Array([a+n*wa*.8,b+n*wb*.8,b+n*wb*.2,a+n*wa*.2]),col.lightened(.18))
	draw_colored_polygon(PackedVector2Array([a-n*wa*.8,b-n*wb*.8,b-n*wb*.3,a-n*wa*.3]),col.darkened(.20))

func _joint(p: Vector2, radius: float, col: Color) -> void:
	draw_circle(p,radius+1.1,INK,true,-1.0,true)
	draw_circle(p,radius,col,true,-1.0,true)

func _fighter(tint: Color, dir: int, id: String) -> void:
	var p := action_pose if dir == side else 0.0
	var recoil := action_pose if dir != side else 0.0
	var heavy := id in ["powerhouse","chainsaw_malone","the_immortal","iron_jaw"]
	var agile := id in ["high_flyer","masked_menace","north"]
	var broad := 1.24 if heavy else (.85 if agile else 1.0)
	var skin := Color("#efaa78")
	if id in ["technician","iron_jaw","quinn","chainsaw_malone"]:
		skin = Color("#a95d3d")
	elif id in ["the_taxman","north","velvet"]:
		skin = Color("#c77b56")
	var shade := skin.darkened(.24)
	var bob := sin(clock * (5.0 if agile else 2.8) + dir) * (1.7 if agile else .9)
	var hip := Vector2(-recoil*4,-48+bob)
	var chest := hip+Vector2(3+p*5-recoil*8,-35)
	var head := chest+Vector2(3,-17)
	var gear := tint.darkened(.26)
	for leg: int in [-1,1]:
		var root := hip+Vector2(leg*8*broad,2)
		var knee := Vector2(leg*16,-25)
		var ankle := Vector2(leg*20,-6)
		if leg == 1 and move_style in ["kick","aerial"]:
			knee = knee.lerp(hip+Vector2(23,-12),p)
			ankle = ankle.lerp(hip+Vector2(48,-17),p)
		var flesh := skin if leg == 1 else shade
		_limb(root,knee,9*broad,6.5*broad,flesh)
		_joint(knee,7*broad,gear)
		_limb(knee,ankle,6.0*broad,5.0*broad,gear)
		_limb(ankle,ankle+Vector2(10,2),5.5,4.0,gear)
		_draw_gear_trim(knee,ankle,tint)
	var rear := chest+Vector2(-13*broad,3)
	var elbow := rear+Vector2(-10,17)
	var fist := elbow+Vector2(13,-13)
	_limb(rear,elbow,7*broad,5.5,shade)
	_limb(elbow,fist,5.5,4.5,shade)
	_joint(fist,5.0,shade)
	_limb(chest,head,6,5,shade)
	_outline_shape(PackedVector2Array([chest+Vector2(-18*broad,0),chest+Vector2(-8,-5),chest+Vector2(11,-5),chest+Vector2(19*broad,2),chest+Vector2(15*broad,16),hip+Vector2(11,-3),hip+Vector2(-12,-3),chest+Vector2(-15*broad,16)]),skin,2.3)
	for x: int in [-1,1]:
		draw_line(chest+Vector2(x*3,11),chest+Vector2(x*13*broad,8),shade,2,true)
		for j in 3:
			draw_line(chest+Vector2(x*3,17+j*5),chest+Vector2(x*8,18+j*5),shade,1.2,true)
	_outline_shape(PackedVector2Array([hip+Vector2(-14*broad,-7),hip+Vector2(14*broad,-7),hip+Vector2(13*broad,8),hip+Vector2(0,12),hip+Vector2(-13*broad,8)]),gear,2)
	draw_line(hip+Vector2(-12*broad,-5),hip+Vector2(12*broad,-5),tint.lightened(.45),3,true)
	_outline_shape(PackedVector2Array([head+Vector2(-8,-8),head+Vector2(2,-11),head+Vector2(9,-7),head+Vector2(10,0),head+Vector2(12,2),head+Vector2(8,4),head+Vector2(6,9),head+Vector2(-3,10),head+Vector2(-9,4)]),skin,1.7)
	draw_circle(head+Vector2(-6,0),2.6,shade,true,-1.0,true)
	var masked := id in ["high_flyer","masked_menace","north","the_immortal"]
	var hair := Color("#d9a83e") if id in ["heel","golden_boy"] else INK
	if masked:
		draw_arc(head,8.5,PI,TAU,20,tint,5,true)
		draw_line(head+Vector2(-5,-2),head+Vector2(8,-2),gear,5,true)
	else:
		draw_arc(head,8.5,PI,TAU,20,hair,5,true)
	draw_line(head+Vector2(1,-3),head+Vector2(8,-4),INK,2,true)
	draw_circle(head+Vector2(6,-1),1.7,Color.WHITE)
	draw_circle(head+Vector2(7,-1),.85,INK)
	draw_line(head+Vector2(4,5),head+Vector2(8,4),shade,1.5,true)
	var shoulder := chest+Vector2(13*broad,3)
	var lead_elbow := shoulder+Vector2(9,16)
	var lead_fist := lead_elbow+Vector2(9,-13)
	if dir == side:
		lead_elbow.x -= 8.0*windup
		lead_fist.x -= 14.0*windup
	if move_style in ["strike","sweep","throw","hold","pin","suplex","powerbomb"]:
		lead_elbow = lead_elbow.lerp(shoulder+Vector2(18,-2 if move_style == "sweep" else 5),p)
		lead_fist = lead_fist.lerp(shoulder+Vector2(35,-7 if move_style == "sweep" else 2),p)
	_joint(shoulder,8*broad,skin)
	_limb(shoulder,lead_elbow,7*broad,5.5,skin)
	_joint(lead_elbow,5.5,skin)
	_limb(lead_elbow,lead_fist,5.5,4.5,skin)
	_joint(lead_fist,5.8,skin)
	_draw_gear_trim(lead_fist,lead_elbow,Color("#eee8db"))

func _draw_gear_trim(a: Vector2,b: Vector2,col: Color) -> void:
	var n := (b-a).normalized().orthogonal()*4.0
	var c := a.lerp(b,.23)
	draw_line(c-n,c+n,col,2.5,true)
