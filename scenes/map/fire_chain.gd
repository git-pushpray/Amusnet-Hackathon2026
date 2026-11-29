extends Node2D
## The fire chain (an Apocalypse thread). Christmas garlands hang on cables strung across the street.
## Woken, the cat runs over the roofs to the corner shop, walks out on the cable over the side street
## and bats its garland until the cable comes off the antenna and drops, live, at the brick house on the
## corner. With the power line the skidding bus snaps, it sets that house alight: the house the rider
## is bringing the pizza to. The fire grows slowly. A fire engine comes and the firefighters hose it from
## the hydrant, unless the crow steals the hydrant's valve wheel (choice "hydrant"): the water stops for
## good, the fire takes the house and the next one, and the people near it run in panic. The crow can
## leave the wheel on any roof it touches.
##
## street.gd calls: setup(), before_bus(), line_down(), bus_gone(), rider_watches(), before_grate(),
## drop_valve_now(). dominoes.gd calls cat_to_cable() from the fleeing cat and the hydrant_* consequences.

signal cable_fell
signal spraying_started
signal water_stopped
signal fire_out
signal panic_started

const FIRE := "res://assets/city/fire/"
const ANIM := "res://assets/consequences/"
## The cable over the side street: from the corner shop's roof antenna to the utility pole's crossbar.
const ANTENNA := Vector2(1906, 73)
const POLE := "Props/wc_utility_pole_1"       # the corner pole in front of the brick house
const POLE_2 := "Props/wc_utility_pole_2"     # the next one, by the bus shelter
const POLE_TIDY := "res://assets/city/large/utility_pole_tidy.png"  # the same pole without its loose hanging wires
const INSULATOR_L := Vector2(50, 19)  # the crossbar's outer insulators, in the pole texture's pixels
const INSULATOR_R := Vector2(90, 19)
const CAT_STOP_X := 1886.0          # the cat's roof run ends here, before the antenna
const GARLAND_K := 0.5              # where on the cable the big garland hangs (0 antenna .. 1 pole)
const CAT_K := 0.4                  # where the cat stops to bat it
const CAT_WALK := 16.0              # px/s on the cable
const SWATS := 3
const BUS_WAIT := 25.0              # longest the bus waits for the cable to come down
const HOUSE := "house_brick_corner"
const NEXT_HOUSE := "house_rose"
const HYDRANT := Vector2(1834, 224)  # feet of the hydrant, at the kerb in front of the corner shop
const HYDRANT_REACH := 41.0
const TRUCK_STOP := 1724.0          # the engine's middle once parked
const TRUCK_Y := 266.0              # its tyres, on the road in front of the pavement
const TRUCK_SCALE := 0.8
const HOSE_AT := 1962.0             # the firefighter on the hose stands here, facing the house
const VALVE_MAN_AT := 1820.0        # the one at the hydrant
const PARK_AT := HOSE_AT + 48.0     # the fire out, the engine pulls up to the house to pack up
const PERSON := 0.65                # people are drawn at 0.65, like the villagers
const GROW := 1.0 / 32.0            # heat per second while nobody fights it
const RAGE := 1.0 / 18.0            # heat per second once the water is gone
const DOUSE := 1.0 / 24.0           # heat per second the hose takes back: out in about ten seconds, which is the time to choose
## Watchers with a sheet of their own for when the fire is out (the busker's crowd uses the same ones).
const CHEERS := {"man_green": "clap", "girl_winter": "cheer"}
const CHEER_ONCE := ["man_green"]  # these cheer one round, then turn and walk off
const SOOT_SECONDS := 30.0          # a house left to burn at full heat is fully sooted in about this long
const ARRIVE_AFTER := 6.0           # seconds from the first flame to the siren
const PANIC_REACH := 150.0          # villagers this near the burning house panic
## Flames on the house, in its own pixels: [point, heat it starts at, full size]. They come one after
## another as the heat rises, so the fire grows from the base by the fallen cable up to the roof.
const FLAMES := [
	[Vector2(8, 164), 0.0, 0.42], [Vector2(20, 156), 0.08, 0.5], [Vector2(26, 142), 0.18, 0.55],
	[Vector2(74, 142), 0.3, 0.55], [Vector2(50, 150), 0.38, 0.5], [Vector2(26, 96), 0.46, 0.6],
	[Vector2(54, 98), 0.55, 0.55], [Vector2(80, 96), 0.62, 0.6], [Vector2(28, 52), 0.7, 0.75],
	[Vector2(58, 34), 0.78, 0.9], [Vector2(86, 52), 0.84, 0.75]]
const SPREAD := [[Vector2(10, 70), 0.88, 0.6], [Vector2(34, 36), 0.93, 0.75], [Vector2(60, 60), 0.97, 0.6]]
## Ornaments: file, size.
const ORNAMENTS := ["bauble_red", "bauble_green", "star", "bell", "candy_cane", "snowflake"]
const GARLANDS := ["garland_bow", "garland_bell", "garland_lights"]
const BULB_COLOURS: Array[Color] = [Color("#ff4a4a"), Color("#ffd24a"), Color("#4ae06a"), Color("#4ab4ff"), Color("#ff8af0")]
const CABLE_COLOUR := Color(0.1, 0.09, 0.12)


## A hanging cable: a verlet rope pinned at both ends, so it sags, sways in the wind, dips under the
## cat and swings down once an end comes loose.
class Rope:
	var pts := PackedVector2Array()
	var old := PackedVector2Array()
	var seg := 0.0
	var pin_a := true
	var pin_b := true
	var a := Vector2.ZERO
	var b := Vector2.ZERO
	var floor_y := 226.0
	var load_k := -1.0      # where a weight (the cat) presses on it, 0..1
	var load_px := 0.0
	var line: Line2D
	var phase := 0.0

	func _init(from: Vector2, to: Vector2, slack: float, count: int) -> void:
		a = from
		b = to
		seg = from.distance_to(to) * slack / float(count - 1)
		for i in count:
			var p := from.lerp(to, i / float(count - 1))
			pts.append(p)
			old.append(p)
		for i in 240:  # let it settle into its sag before it is ever drawn
			step(1.0 / 60.0, 0.0)

	func step(dt: float, wind: float) -> void:
		var g := Vector2(wind, 420.0) * dt * dt
		for i in pts.size():
			var p := pts[i]
			var v := (p - old[i]) * 0.985
			old[i] = p
			pts[i] = p + v + g
		if load_k >= 0.0:
			var i := clampi(roundi(load_k * (pts.size() - 1)), 1, pts.size() - 2)
			pts[i].y += load_px * dt * 4.0
		for _n in 14:
			if pin_a:
				pts[0] = a
			if pin_b:
				pts[pts.size() - 1] = b
			for i in pts.size() - 1:
				var d := pts[i + 1] - pts[i]
				var l := d.length()
				if l < 0.0001:
					continue
				var fix := d * (l - seg) / l * 0.5
				var lock_i := (i == 0 and pin_a)
				var lock_j := (i + 1 == pts.size() - 1 and pin_b)
				if lock_i and not lock_j:
					pts[i + 1] -= fix * 2.0
				elif lock_j and not lock_i:
					pts[i] += fix * 2.0
				elif not lock_i:
					pts[i] += fix
					pts[i + 1] -= fix
		if guide_pivot >= 0:
			_guide(dt)
		for i in pts.size():
			if pts[i].y > floor_y:
				pts[i].y = floor_y
				old[i].x = lerpf(old[i].x, pts[i].x, 0.4)  # friction on the pavement

	## Once an end is free the cable falls from the end still fixed (guide_pivot), swings, and is drawn
	## into its resting shape: hanging off the pole, then lying along the pavement in guide_dir. The pull
	## grows over GUIDE_RAMP seconds, so the swing and the whip are seen before it settles.
	var guide_pivot := -1
	var guide_dir := 1.0
	var guide_t := 0.0
	const GUIDE_RAMP := 1.6

	func release(free_end: int, dir: float) -> void:
		if free_end == 0:
			pin_a = false
			guide_pivot = pts.size() - 1
		else:
			pin_b = false
			guide_pivot = 0
		guide_dir = dir
		guide_t = 0.0
		var whip := Vector2(dir * 2.2, -0.6)  # the torn end is flung towards where it will lie
		old[free_end] -= whip
		old[free_end - 1 if free_end > 0 else 1] -= whip * 0.6

	func _guide(dt: float) -> void:
		guide_t += dt
		var k := clampf((guide_t - 0.35) / GUIDE_RAMP, 0.0, 1.0) * 5.0 * dt
		if k <= 0.0:
			return
		var top: Vector2 = pts[guide_pivot]
		var drop := floor_y - top.y
		var n := pts.size()
		for j in n:
			if j == guide_pivot:
				continue
			var s := absf(j - guide_pivot) * seg
			var want: Vector2
			if s < drop:
				want = top + Vector2(guide_dir * s * 0.12, s)
			else:
				want = Vector2(top.x + guide_dir * (drop * 0.12 + (s - drop) * 0.92), floor_y)
			pts[j] += (want - pts[j]) * minf(k, 1.0)

	func point(k: float) -> Vector2:
		var f := clampf(k, 0.0, 1.0) * (pts.size() - 1)
		var i := mini(int(f), pts.size() - 2)
		return pts[i].lerp(pts[i + 1], f - i)

	func slope(k: float) -> float:
		var f := clampf(k, 0.0, 1.0) * (pts.size() - 1)
		var i := mini(int(f), pts.size() - 2)
		return (pts[i + 1] - pts[i]).angle()


## Draws the cables' light bulbs: two-pixel dots that blink in turn, bright at dusk.
class Bulbs extends Node2D:
	var chain: Node
	func _process(_d: float) -> void:
		queue_redraw()
	func _draw() -> void:
		var t := Time.get_ticks_msec() / 1000.0
		for r: Rope in chain.ropes:
			if r.line == null or not r.line.visible or r.has_meta(&"plain"):
				continue
			var live: bool = r.get_meta(&"live", true)
			var n := 0
			var k := 0.06
			while k < 0.95:
				var p := r.point(k) + Vector2(0, 1)
				var c: Color = BULB_COLOURS[n % BULB_COLOURS.size()]
				var on := live and fmod(t * 1.6 + n * 0.37 + r.phase, 1.0) < 0.62
				if r.has_meta(&"flicker") and randf() < 0.35:
					on = false
				draw_rect(Rect2(p.round() - Vector2(0, 0), Vector2(1, 2)), c if on else c.darkened(0.7))
				n += 1
				k += 7.0 / maxf(r.a.distance_to(r.b), 1.0)


var street: Node2D
var dominoes: Node
var ropes: Array = []
var hangers: Array = []      # [rope, k, sprite, swing amplitude]
var key_rope: Rope
var garland: Sprite2D        # the big garland the cat plays with
var cable_down := false
var _line_down := false
var _bus_gone := false
var burning := false
var heat := 0.0
var state := &""             # "", growing, hosed, raging, out
var _flames: Array = []      # [sprite, heat at which it starts, size]
var _house: Sprite2D
var _next: Sprite2D
var _glow: Sprite2D
var _windows: Sprite2D
var _smoke: Array[Sprite2D] = []
var _embers: Sprite2D
var _soot := 0.0       # 0 the house as it was .. 1 charred; it only grows
var _next_soot := 0.0
var _truck: Sprite2D
var _gone := false  # the crew has packed up and the engine has left
var _hose_from := Vector2.ZERO  # the hose's far end while it is gathered up; zero: on the hydrant
var _beacons: Array[Sprite2D] = []
var _hose_man: AnimatedSprite2D
var _valve_man: AnimatedSprite2D
var _hose: Line2D
var _stream: Line2D
var _aim := Vector2.ZERO
var _spray_k := 0.0          # 0..1 how far the water reaches
var _drops: CPUParticles2D
var hydrant: Sprite2D
var wheel: Sprite2D
var carrying := false
var _was_above := false
var valve_gone := false
var hydrant_decided := false
var hydrant_closed := false  # the crow has gone down the grate: the chance has passed
var _onlookers: Array[AnimatedSprite2D] = []
var _panic := false
var _clock := 0.0
var _garland_swing := 0.0
var _garland_v := 0.0
var _cat_on := false


func setup(owner_street: Node2D) -> void:
	street = owner_street
	dominoes = street.dominoes
	_house = dominoes._building(HOUSE)
	_next = dominoes._building(NEXT_HOUSE)
	_tidy_poles()
	_string_cables()
	var bulbs := Bulbs.new()
	bulbs.chain = self
	bulbs.material = street.city_lights.bright
	street.get_node("Props").add_child(bulbs)
	_make_hydrant()
	_make_fire()


# ---------------------------------------------------------------- cables and garlands

## The poles in front of the brick house and the bus shelter lose their loose hanging wires, and the old
## static power line and the swaying cable strip across the house give way to one real wire between
## the two poles' crossbars (service_rope), the one the skidding bus snaps.
var pole_left := Vector2.ZERO    # the corner pole's left insulator: where the garland cable is fixed
var pole_right := Vector2.ZERO
var service_rope: Rope


func _tidy_poles() -> void:
	var tidy: Texture2D = load(POLE_TIDY)
	var pole: Sprite2D = street.get_node(POLE)
	var pole_2: Sprite2D = street.get_node(POLE_2)
	for p: Sprite2D in [pole, pole_2]:
		p.texture = tidy
	var trim: float = pole.region_rect.position.x if pole.region_enabled else 0.0
	pole_left = pole.position + INSULATOR_L - Vector2(trim, 0)
	pole_right = pole.position + INSULATOR_R - Vector2(trim, 0)
	street.get_node("Props/wc_overhead_cables_sway_1").hide()
	street.power_cable.hide()
	service_rope = _rope(pole_right, pole_2.position + INSULATOR_L - Vector2(trim, 0), 1.03, 20)
	service_rope.set_meta(&"plain", true)  # a power line: no bulbs


## A point on the wire between the poles, 0 at the corner pole .. 1 at the next (balloons, lanterns, the short).
func wire_point(k: float) -> Vector2:
	return service_rope.point(k)


## The skidding bus clips the corner pole: it shudders, sparks fly off the crossbar and the wire to the
## next pole tears off there; it swings down from the corner pole and lands live in front of the house.
func snap_service_wire() -> void:
	var pole: Sprite2D = street.get_node(POLE)
	var base := pole.position
	var shake := pole.create_tween()
	for i in 6:
		shake.tween_property(pole, "position:x", base.x + (1.5 if i % 2 == 0 else -1.5) * (1.0 - i / 6.0), 0.05)
	shake.tween_property(pole, "position:x", base.x, 0.05)
	dominoes._sparks(pole_right)
	dominoes._sparks(service_rope.b)
	Audio.sfx(&"cable_zap")
	service_rope.release(service_rope.pts.size() - 1, 1.0)
	_spark_end(service_rope, service_rope.pts.size() - 1)


## The cable over the side street, and festive ones across the façades further up the street.
func _string_cables() -> void:
	key_rope = _rope(ANTENNA, pole_left, 1.04, 26)
	garland = _hang(key_rope, GARLAND_K, "garland_lights", 0.62, 1.0)
	_hang(key_rope, 0.22, "bauble_red", 0.32, 1.6)
	_hang(key_rope, 0.72, "star", 0.34, 1.4)
	_hang(key_rope, 0.86, "bauble_green", 0.32, 1.6)
	# façade to façade, at the first floor line, between neighbours up the street
	var spans := [["bakery", "pizza", 0.40, 0.44], ["pizza", "grocery", 0.38, 0.42], ["grocery", "flowershop", 0.40, 0.36],
		["flowershop", "bookshop", 0.36, 0.40], ["bookshop", "cornershop", 0.40, 0.42]]
	var n := 0
	for s: Array in spans:
		var left: Sprite2D = dominoes._building(s[0])
		var right: Sprite2D = dominoes._building(s[1])
		if left == null or right == null:
			continue
		var from := left.position + Vector2(left.texture.get_width() * 0.62, left.texture.get_height() * float(s[2]))
		var to := right.position + Vector2(right.texture.get_width() * 0.38, right.texture.get_height() * float(s[3]))
		var r := _rope(from, to, 1.05, 18)
		_hang(r, 0.5, GARLANDS[n % GARLANDS.size()], 0.5, 1.0)
		_hang(r, 0.26, ORNAMENTS[n % ORNAMENTS.size()], 0.28, 1.6)
		_hang(r, 0.74, ORNAMENTS[(n + 2) % ORNAMENTS.size()], 0.28, 1.6)
		n += 1


func _rope(from: Vector2, to: Vector2, slack: float, count: int) -> Rope:
	var r := Rope.new(from, to, slack, count)
	r.phase = randf()
	r.line = Line2D.new()
	r.line.width = 1.0
	r.line.default_color = CABLE_COLOUR
	r.line.antialiased = false
	r.line.points = r.pts
	street.get_node("Props").add_child(r.line)
	ropes.append(r)
	return r


## Hangs an ornament from the rope at k; it swings on its hook.
func _hang(r: Rope, k: float, file: String, size: float, swing: float) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = load(FIRE + file + ".png")
	s.centered = false
	s.offset = Vector2(-s.texture.get_width() / 2.0, -2.0)  # hook at the top middle
	s.scale = Vector2.ONE * size
	street.get_node("Props").add_child(s)
	hangers.append([r, k, s, swing, randf() * TAU])
	return s


func _physics_ropes(delta: float) -> void:
	var wind := sin(_clock * 0.7) * 6.0 + sin(_clock * 1.9) * 3.0
	for r: Rope in ropes:
		r.step(minf(delta, 1.0 / 30.0), wind)
		r.line.points = r.pts
	_garland_v += (-_garland_swing * 30.0 - _garland_v * 2.2) * delta
	_garland_swing += _garland_v * delta
	for h: Array in hangers:
		var r: Rope = h[0]
		var s: Sprite2D = h[2]
		if not is_instance_valid(s):
			continue
		s.position = r.point(h[1])
		var sway: float = sin(_clock * 1.3 + h[4]) * 0.08 * h[3]
		if s == garland:
			sway += _garland_swing
		s.rotation = sway if r.pin_a and r.pin_b else r.slope(h[1]) * 0.6 + sway


# ---------------------------------------------------------------- the cat and the cable

## Woken, the cat runs over the roofs to the corner shop instead of away.
func takes_cat() -> bool:
	return not cable_down


## The cat sits by the antenna until the cable is on screen, walks out to the garland, bats it until
## the cable comes off the antenna, and leaps back onto the roof to watch.
func cat_to_cable(cat: Sprite2D) -> void:
	dominoes._still(cat, "cat_knock_pot", 0)
	cat.offset = Vector2.ZERO
	cat.flip_h = false
	while not _on_screen(ANTENNA.x + 40.0):
		await street.ticked
	await _wait(0.4)
	_cat_on = true
	dominoes._cat_climb(cat)
	await dominoes._leap(cat, key_rope.point(0.02) - Vector2(0, 8), 8.0, 0.35)
	dominoes._sheet(cat, "cat_bolt", 6.0)  # a slow, careful walk on the wire
	cat.offset = Vector2(0, 5)
	var k := 0.02
	var length := key_rope.a.distance_to(key_rope.b)
	key_rope.load_px = 40.0
	while k < CAT_K:
		k = minf(k + CAT_WALK / length * street.get_process_delta_time(), CAT_K)
		key_rope.load_k = k
		cat.position = key_rope.point(k) - Vector2(0, 7)
		cat.rotation = key_rope.slope(k) * 0.5
		await street.ticked
	cat.rotation = 0.0
	cat.offset = Vector2.ZERO
	for i in SWATS:
		var swat: Tween = dominoes._sheet(cat, "cat_knock_pot", 12.0)
		_follow_cat(cat, k, swat)
		await _wait(0.25)
		_garland_v += 2.6 + i * 1.2  # each swat swings it harder
		Audio.sfx(&"crow_peck")
		if i == SWATS - 2:
			key_rope.set_meta(&"flicker", true)  # the bulbs stutter
			dominoes._sparks(key_rope.point(GARLAND_K))
			Audio.sfx(&"cable_zap")
		await swat.finished
		await _wait(0.35)
	Audio.sfx(&"cat_meow")
	_drop_cable()
	key_rope.load_k = -1.0
	dominoes._cat_climb(cat)
	var roof := Vector2(CAT_STOP_X - 6.0, dominoes._roof_at(CAT_STOP_X - 6.0, street.GROUND))
	await dominoes._leap(cat, roof - Vector2(0, 8), 14.0, 0.4)
	dominoes._still(cat, "cat_knock_pot", 0)
	cat.flip_h = false
	_cat_on = false


## Keeps the cat on its spot of the swaying wire while a swat plays.
func _follow_cat(cat: Sprite2D, k: float, swat: Tween) -> void:
	while swat and swat.is_valid() and swat.is_running():
		cat.position = key_rope.point(k) - Vector2(0, 8)
		await street.ticked


## The cable comes off the antenna: it swings down from the pole, its end crackling where it lands.
func _drop_cable() -> void:
	if cable_down:
		return
	cable_down = true
	key_rope.release(0, 1.0)  # it swings down from the pole and settles along the pavement in front of the house
	key_rope.set_meta(&"live", false)
	dominoes._sparks(ANTENNA)
	Audio.sfx(&"cable_zap")
	cable_fell.emit()
	_spark_end(key_rope, 0)
	_try_ignite()


## The torn end of `rope` (point `i`) fizzes, and sparks now and then once it lies on the pavement.
func _spark_end(rope: Rope, i: int) -> void:
	var fizz: Sprite2D = dominoes._anim_prop("cable_spark_end", rope.pts[i], 0.6, 12.0)
	street.city_lights.keep_bright(fizz)
	fizz.z_index = 1
	var next_burst := 0.0
	while is_instance_valid(fizz) and heat < 0.999 and state != &"out":
		fizz.position = rope.pts[i]
		if _clock > next_burst and rope.pts[i].y > street.GROUND - 4.0:
			next_burst = _clock + randf_range(0.7, 1.6)
			dominoes._sparks(rope.pts[i] + Vector2(0, -3))
		await street.ticked
	if is_instance_valid(fizz):
		fizz.queue_free()


## The bus waits for the cable: the woken cat is on its way to it, or on it.
func before_bus() -> void:
	if cable_down or dominoes.picked.get(&"cat") != &"act":
		return
	var give_up := _clock + BUS_WAIT
	while not cable_down and _clock < give_up:
		await street.ticked
	if not cable_down:  # the cat never made it (left far behind): the wind takes the garland's cable
		_drop_cable()
	while key_rope.pts[0].y < street.GROUND - 30.0:  # let it land before the bus comes
		await street.ticked


func line_down() -> void:
	_line_down = true
	_try_ignite()


func bus_gone() -> void:
	_bus_gone = true
	_try_ignite()


## Fire needs the fallen garland cable and either the snapped power line or, if the bus has been and
## gone without snapping it, the garland cable alone.
func _try_ignite() -> void:
	if burning or not cable_down or not (_line_down or _bus_gone):
		return
	burning = true
	state = &"growing"
	dominoes._sparks(_house.position + Vector2(8, 160))
	Audio.loop(&"fire_crackle", true)
	Audio.volume(&"fire_crackle", 0.1)
	_rescue()


# ---------------------------------------------------------------- the fire

func _make_fire() -> void:
	var props := street.get_node("Props")
	_glow = Sprite2D.new()
	var g := GradientTexture2D.new()
	g.fill = GradientTexture2D.FILL_RADIAL
	g.fill_from = Vector2(0.5, 0.5)
	g.fill_to = Vector2(1.0, 0.5)
	g.width = 64
	g.height = 64
	var grad := Gradient.new()
	grad.colors = PackedColorArray([Color(1.0, 0.55, 0.2, 0.55), Color(1.0, 0.35, 0.1, 0.0)])
	g.gradient = grad
	_glow.texture = g
	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	add.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	_glow.material = add
	_glow.position = _house.position + Vector2(52, 100)
	_glow.modulate.a = 0.0
	props.add_child(_glow)
	_windows = Sprite2D.new()
	_windows.texture = load(FIRE + "../buildings/house_brick/house_brick_lights.png")
	_windows.centered = false
	_windows.position = _house.position
	_windows.material = add
	_windows.modulate = Color(1.0, 0.4, 0.12, 0.0)
	props.add_child(_windows)
	for spec: Array in FLAMES:
		_flame(_house.position + spec[0], spec[1], spec[2])
	if _next:
		for spec: Array in SPREAD:
			_flame(_next.position + spec[0], spec[1], spec[2])
	for i in 3:
		var smoke := Sprite2D.new()
		smoke.position = _house.position + Vector2(24 + i * 28, 10 - i * 4)
		smoke.scale = Vector2.ONE * (0.8 + i * 0.15)
		smoke.modulate.a = 0.0
		props.add_child(smoke)
		dominoes._sheet(smoke, "smoke_dark", 10.0 + i)
		smoke.frame = i * 9
		_smoke.append(smoke)
	_embers = Sprite2D.new()
	_embers.texture = load(FIRE + "embers.png")
	_embers.hframes = 32
	_embers.position = _house.position + Vector2(56, 20)
	_embers.modulate.a = 0.0
	_embers.material = street.city_lights.bright
	props.add_child(_embers)


func _flame(at: Vector2, from: float, size: float) -> void:
	var f := Sprite2D.new()
	f.texture = load(FIRE + "flame.png")
	f.hframes = 8
	f.centered = false
	f.offset = Vector2(-24, -58)
	f.position = at
	f.scale = Vector2.ZERO
	f.flip_h = randf() < 0.5
	f.material = street.city_lights.bright
	f.visible = false
	street.get_node("Props").add_child(f)
	_flames.append([f, from, size, randf() * 8.0, randf_range(9.0, 13.0)])


func _update_fire(delta: float) -> void:
	match state:
		&"growing":
			heat = minf(heat + GROW * delta, 0.7)  # left alone it takes the walls, not yet the roof
		&"hosed":
			heat = maxf(heat - DOUSE * delta, 0.0)
			if heat <= 0.0:
				_put_out()
		&"raging":
			heat = minf(heat + RAGE * delta, 1.0)
	if not burning and state != &"out":
		return
	var flick := 0.85 + 0.15 * sin(_clock * 17.0) * sin(_clock * 7.3)
	for spec: Array in _flames:
		var f: Sprite2D = spec[0]
		var k := smoothstep(spec[1], spec[1] + 0.14, heat)
		f.visible = k > 0.03
		if f.visible:
			f.scale = Vector2.ONE * spec[2] * k * (0.92 + 0.08 * sin(_clock * 9.0 + spec[3]))
			f.frame = int(_clock * spec[4] + spec[3]) % 8
	_glow.modulate.a = clampf(heat * 1.3, 0.0, 1.0) * flick
	_glow.scale = Vector2.ONE * (1.2 + heat * 2.6)
	_windows.modulate.a = smoothstep(0.15, 0.6, heat) * flick
	for i in _smoke.size():
		if state == &"out":
			break  # _put_out's last steam fades on its own
		var target := smoothstep(0.1 + i * 0.2, 0.4 + i * 0.2, heat) * 0.9
		_smoke[i].modulate.a = move_toward(_smoke[i].modulate.a, target, delta * 0.4)
		if state == &"hosed":
			_smoke[i].modulate = Color(1.6, 1.6, 1.7, _smoke[i].modulate.a)  # steam
	_embers.modulate.a = smoothstep(0.55, 0.85, heat)
	_embers.frame = int(_clock * 12.0) % 32
	# soot only builds up: the house darkens steadily while it burns, faster the hotter it is, and keeps
	# what it has when the hose wins (it never pales again or jumps to black)
	if burning:
		_soot = minf(_soot + delta * (0.35 + heat) / SOOT_SECONDS, 1.0)
		_next_soot = move_toward(_next_soot, maxf(_next_soot, smoothstep(0.85, 1.0, heat)), delta / SOOT_SECONDS * 4.0)
	_house.self_modulate = Color.WHITE.lerp(Color(0.62, 0.5, 0.48), _soot)
	if _next:
		_next.self_modulate = Color.WHITE.lerp(Color(0.66, 0.52, 0.5), _next_soot)
	Audio.volume(&"fire_crackle", clampf(0.15 + heat, 0.0, 1.0) * clampf(1.0 - absf(_camera_x() - _house.position.x) / 700.0, 0.15, 1.0))


func _put_out() -> void:
	state = &"out"
	burning = false
	Audio.loop(&"fire_crackle", false)
	Audio.loop(&"hose_spray", false)
	_spray_to(0.0, 1.2)
	fire_out.emit()
	_celebrate()


## The firefighters have won, and it must read at a glance: a last cloud of steam rolls off the
## house, the firefighters hop, the watchers clap and cheer, the rider gets up off the kerb.
func _celebrate() -> void:
	for i in _smoke.size():
		var s := _smoke[i]
		s.modulate = Color(1.6, 1.6, 1.7, s.modulate.a)
		var puff := s.create_tween()
		puff.tween_property(s, "modulate:a", 0.85, 0.6)
		puff.tween_interval(1.5 + i * 0.8)
		puff.tween_property(s, "modulate:a", 0.0, 8.0).set_trans(Tween.TRANS_SINE)
	Audio.sfx(&"destiny_ordinary")
	await _wait(0.9)
	for man in [_hose_man, _valve_man]:
		if is_instance_valid(man):
			man.play("idle")
			_hop(man, 2)
	for who in _onlookers:
		if not is_instance_valid(who) or String(who.animation) == "panic":
			continue
		var cheer := CHEERS.get(who.get_meta(&"strip"), "") as String
		if who.get_meta(&"strip") in CHEER_ONCE:
			_cheer_and_leave(who, cheer)
		elif cheer != "":
			who.play(cheer)
		else:
			_hop(who, 3)
	var rider: AnimatedSprite2D = street.rider
	if rider.visible and String(rider.animation) in ["sit_shock", "sit_loop"]:
		rider.play_backwards("sit_shock")  # stands back up; frame 0 is him on his feet
	await _wait(2.0)
	_pack_up()


## Job done: the valve is shut, the valve man gathers the hose up to the hose man while the engine
## rolls forward to the house (so this plays in view of the grate), the hose man stows the roll at
## the back, the crew climbs into the cab, the beacons go dark and the engine drives off.
func _pack_up() -> void:
	if _truck == null or not is_instance_valid(_hose_man) or not is_instance_valid(_valve_man):
		_gone = true  # out before the engine came: nothing to pack
		return
	if _stream:  # the jet is already off; _update_stream would follow the hose man into the cab
		_stream.queue_free()
		_stream = null
	await _closing_valve()
	var roll_in := _truck.create_tween()
	roll_in.tween_property(_truck, "position:x", PARK_AT, 3.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	var meet := Vector2(_hose_man.position.x - 14.0, street.GROUND)
	dominoes._walk(_valve_man, meet, 40.0, "walk")
	while is_instance_valid(_valve_man) and absf(_valve_man.position.x - meet.x) > 0.5:
		_hose_from = _valve_man.position + Vector2(4, -9)  # the free end, in his hands
		await street.ticked
	_hose.queue_free()  # _hose_follow stops with it
	var roll := Sprite2D.new()
	roll.texture = load(FIRE + "hose_roll.png")
	roll.scale = Vector2.ONE * 0.5
	roll.position = Vector2(0, -26)  # held in front of him
	_hose_man.add_child(roll)
	if roll_in.is_running():
		await roll_in.finished
	var back := PARK_AT - _truck.texture.get_width() * TRUCK_SCALE * 0.4
	var cab := PARK_AT + _truck.texture.get_width() * TRUCK_SCALE * 0.3
	await dominoes._walk(_hose_man, Vector2(back, street.GROUND), 40.0, "walk")
	var stow := roll.create_tween()  # into the locker
	stow.tween_property(roll, "modulate:a", 0.0, 0.3)
	await stow.finished
	roll.queue_free()
	_board(_valve_man, cab - 6.0)
	await _board(_hose_man, cab + 4.0)
	for beacon in _beacons:
		beacon.queue_free()
	_beacons.clear()
	await _wait(0.6)
	var drive := _truck.create_tween()
	drive.tween_property(_truck, "position:x", PARK_AT + 640.0, 4.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await drive.finished
	_truck.queue_free()
	_truck = null
	_gone = true


## The valve man turns the wheel shut, then waits by the hydrant.
func _closing_valve() -> void:
	_valve_man.flip_h = false
	_valve_man.play("turn_valve")
	wheel.create_tween().tween_property(wheel, "rotation", wheel.rotation - TAU * 1.5, 1.2)
	await _valve_man.animation_finished
	if is_instance_valid(_valve_man):
		_valve_man.play("idle")


## Walks to the cab door and climbs in: gone behind the engine's side.
func _board(man: AnimatedSprite2D, door: float) -> void:
	await dominoes._walk(man, Vector2(door, street.GROUND), 40.0, "walk")
	var climb := man.create_tween().set_parallel()
	climb.tween_property(man, "position:y", man.position.y - 3.0, 0.25)
	climb.tween_property(man, "modulate:a", 0.0, 0.25)
	await climb.finished
	man.queue_free()


## Little jumps for joy.
## One round of the cheer, then off along the pavement the way they were not facing, and gone.
func _cheer_and_leave(who: AnimatedSprite2D, cheer: String) -> void:
	who.play(cheer)
	await who.animation_looped
	if not is_instance_valid(who) or String(who.animation) != cheer:
		return  # something else took them over meanwhile
	var away := 1.0 if who.flip_h else -1.0
	await dominoes._walk(who, Vector2(_camera_x() + away * 300.0, street.GROUND), 26.0, "walk")
	if is_instance_valid(who):
		_onlookers.erase(who)
		who.queue_free()


func _hop(who: Node2D, times: int) -> void:
	var ground := who.position.y
	var hop := who.create_tween()
	for i in times:
		hop.tween_property(who, "position:y", ground - 4.0, 0.14).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		hop.tween_property(who, "position:y", ground, 0.14).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		hop.tween_interval(0.12)


# ---------------------------------------------------------------- the fire engine

## The siren comes up the street, the engine parks, one firefighter connects the hose at the hydrant
## and the other turns the water on the house.
func _rescue() -> void:
	await _wait(ARRIVE_AFTER)
	if state == &"out":
		return
	_truck = Sprite2D.new()
	_truck.texture = load(FIRE + "fire_truck.png")
	_truck.centered = false
	_truck.offset = Vector2(-_truck.texture.get_width() / 2.0, -_truck.texture.get_height() + 1.0)
	_truck.scale = Vector2.ONE * TRUCK_SCALE
	_truck.z_index = 9
	_truck.position = Vector2(minf(_camera_x() - 330.0, TRUCK_STOP - 300.0), TRUCK_Y)
	street.get_node("Props").add_child(_truck)
	street.city_lights.add_actor(_truck)
	for x in [0.62, 0.9]:
		var beacon := Sprite2D.new()
		beacon.texture = _glow.texture
		beacon.material = _glow.material
		beacon.scale = Vector2.ONE * 0.18
		beacon.position = Vector2((x - 0.5) * _truck.texture.get_width(), -_truck.texture.get_height() + 3.0)
		_truck.add_child(beacon)
		_beacons.append(beacon)
	Audio.sfx(&"fire_siren")
	var drive := _truck.create_tween()
	drive.tween_property(_truck, "position:x", TRUCK_STOP, 3.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	await drive.finished
	Audio.sfx(&"bike_brake")
	# people stop on the pavement to watch
	_onlooker("woman_blue", Vector2(_house.position.x + 150.0, street.GROUND), true)
	_onlooker("man_green", Vector2(_house.position.x + 172.0, street.GROUND), true)
	_onlooker("girl_winter", Vector2(TRUCK_STOP - 70.0, street.GROUND), false)
	if _panic:
		for who in _onlookers:
			_flee(who)
	_hose_man = _firefighter(Vector2(TRUCK_STOP + 20.0, street.GROUND))
	_valve_man = _firefighter(Vector2(TRUCK_STOP - 8.0, street.GROUND))
	_hose = Line2D.new()
	_hose.width = 1.0
	_hose.default_color = Color(0.55, 0.16, 0.12)
	_hose.antialiased = false
	street.get_node("Props").add_child(_hose)
	_hose_follow()
	_valve_man_connects()
	await dominoes._walk(_hose_man, Vector2(HOSE_AT, street.GROUND), 34.0, "walk")
	_hose_man.flip_h = false
	while not _valve_man.has_meta(&"connected"):
		await street.ticked
	if valve_gone:
		_baffled(_hose_man)
		return
	_hose_man.play("spray")
	_make_stream()
	_spray_to(1.0, 0.8)
	Audio.loop(&"hose_spray", true)
	Audio.volume(&"hose_spray", 0.6)
	if state == &"growing":
		state = &"hosed"
	spraying_started.emit()
	_hydrant_choice()


func _valve_man_connects() -> void:
	await dominoes._walk(_valve_man, Vector2(VALVE_MAN_AT, street.GROUND), 30.0, "walk")
	_valve_man.flip_h = false
	if valve_gone:
		_valve_man.set_meta(&"connected", true)
		_baffled(_valve_man)
		return
	_valve_man.play("turn_valve")
	var turn := wheel.create_tween()
	turn.tween_property(wheel, "rotation", TAU * 1.5, 1.2)
	await _valve_man.animation_finished
	_valve_man.play("idle")
	_valve_man.set_meta(&"connected", true)


func _firefighter(at: Vector2) -> AnimatedSprite2D:
	var frames := SpriteFrames.new()
	frames.remove_animation("default")
	var feet := {}
	for spec: Array in [["walk", 10.0, true], ["spray", 10.0, true], ["baffled", 8.0, false], ["turn_valve", 8.0, false], ["idle", 1.0, true]]:
		var tex: Texture2D = load(FIRE + "firefighter_" + spec[0] + ".png")
		var cell := tex.get_height()
		frames.add_animation(spec[0])
		frames.set_animation_speed(spec[0], spec[1])
		frames.set_animation_loop(spec[0], spec[2])
		for i in tex.get_width() / cell:
			var at_ := AtlasTexture.new()
			at_.atlas = tex
			at_.region = Rect2(i * cell, 0, cell, cell)
			frames.add_frame(spec[0], at_)
		feet[spec[0]] = Vector2(cell / 2.0, 58.0 if cell == 68 else 47.0)
	var man := AnimatedSprite2D.new()
	man.sprite_frames = frames
	man.centered = false
	man.scale = Vector2.ONE * PERSON
	man.position = at
	man.animation_changed.connect(func(): man.offset = -feet[String(man.animation)])
	street.get_node("Props").add_child(man)
	street.city_lights.add_actor(man)
	man.play("walk")
	man.offset = -feet["walk"]
	return man


## Throws up his arms and stays at a loss.
func _baffled(man: AnimatedSprite2D) -> void:
	if man == null:
		return
	man.flip_h = false
	man.play("baffled")
	await man.animation_finished
	if is_instance_valid(man):
		man.play("idle")


func _nozzle() -> Vector2:
	return _hose_man.position + Vector2(12, -13) * (PERSON / 0.65)


func _hose_follow() -> void:
	while is_instance_valid(_hose):
		var from := HYDRANT + Vector2(3, -6) if _hose_from == Vector2.ZERO else _hose_from
		var to := _hose_man.position + (Vector2(4, -11) if _hose_man.animation == &"spray" else Vector2(-3, -9))
		var pts := PackedVector2Array([from, Vector2(from.x + 4.0, street.GROUND - 1.0)])
		var ground_to := Vector2(to.x - 6.0, street.GROUND - 1.0)
		if ground_to.x > from.x + 6.0:
			pts.append(ground_to)
		pts.append(to)
		_hose.points = pts
		await street.ticked


func _make_stream() -> void:
	_stream = Line2D.new()
	_stream.width = 2.0
	_stream.default_color = Color(0.72, 0.86, 1.0, 0.9)
	_stream.antialiased = false
	_stream.material = street.city_lights.bright
	street.get_node("Props").add_child(_stream)
	_drops = CPUParticles2D.new()
	_drops.amount = 40
	_drops.lifetime = 0.6
	_drops.direction = Vector2(-0.3, -1)
	_drops.spread = 60.0
	_drops.initial_velocity_min = 25.0
	_drops.initial_velocity_max = 55.0
	_drops.gravity = Vector2(0, 260)
	_drops.scale_amount_min = 1.0
	_drops.scale_amount_max = 1.0
	_drops.color = Color(0.8, 0.9, 1.0, 0.9)
	_drops.material = street.city_lights.bright
	street.get_node("Props").add_child(_drops)


## The jet aims at the windows, wandering over the fire; `_spray_k` is how far it reaches.
func _update_stream() -> void:
	if _stream == null:
		return
	var from := _nozzle()
	var target := _house.position + Vector2(36 + 22 * sin(_clock * 0.6), 118 - 30 * (0.5 + 0.5 * sin(_clock * 0.37)))
	var lit: Array[Vector2] = []  # the jet sweeps over the flames that are burning
	for spec: Array in _flames:
		var f: Sprite2D = spec[0]
		if f.visible and f.scale.x > 0.15 and f.position.x < _house.position.x + 104.0:
			lit.append(f.position + Vector2(0, -10))
	if not lit.is_empty():
		var sweep := (0.5 + 0.5 * sin(_clock * 0.5)) * (lit.size() - 1)
		var i := mini(int(sweep), lit.size() - 1)
		target = lit[i].lerp(lit[mini(i + 1, lit.size() - 1)], sweep - i)
	_aim = target if _aim == Vector2.ZERO else _aim.lerp(target, 0.06)  # eased, so the jet never jumps
	target = _aim
	var pts := PackedVector2Array()
	var n := 14
	var reach := int(round(n * _spray_k))
	for i in reach + 1:
		var t := i / float(n)
		var p := from.lerp(target, t) + Vector2(0, -26.0 * 4.0 * t * (1.0 - t)) + Vector2(0, randf_range(-0.5, 0.5))
		pts.append(p)
	_stream.points = pts if pts.size() > 1 else PackedVector2Array()
	_drops.emitting = _spray_k > 0.95
	_drops.position = target


func _spray_to(k: float, seconds: float) -> void:
	var t := create_tween()
	t.tween_property(self, "_spray_k", k, seconds)
	if k == 0.0:  # it sputters out: a few last spurts
		t.tween_property(self, "_spray_k", 0.35, 0.12)
		t.tween_property(self, "_spray_k", 0.0, 0.25)
		t.tween_property(self, "_spray_k", 0.2, 0.1)
		t.tween_property(self, "_spray_k", 0.0, 0.3)


# ---------------------------------------------------------------- the hydrant and its valve

func _make_hydrant() -> void:
	hydrant = Sprite2D.new()
	hydrant.texture = load("res://assets/city/details/fire_hydrant.png")
	hydrant.centered = false
	hydrant.scale = Vector2.ONE * 0.55
	hydrant.offset = Vector2(-16, -31)
	hydrant.position = HYDRANT
	var lit := ShaderMaterial.new()
	lit.shader = load("res://scenes/map/outline.gdshader")
	hydrant.material = lit
	street.get_node("Props").add_child(hydrant)
	street.city_lights.add_actor(hydrant)
	wheel = Sprite2D.new()
	wheel.texture = load(FIRE + "valve_wheel.png")
	wheel.scale = Vector2.ONE * 0.3
	wheel.position = HYDRANT + Vector2(0, -15)
	street.get_node("Props").add_child(wheel)
	street.city_lights.add_actor(wheel)


## While the hose is on, the hydrant is a choice: steal its valve wheel, or leave it.
func _hydrant_choice() -> void:
	while not hydrant_decided and not hydrant_closed and state == &"hosed":
		var outlined: bool = street._crow_centre().distance_to(HYDRANT + Vector2(0, -8)) < HYDRANT_REACH
		hydrant.material.set_shader_parameter("active", outlined)
		if street._interact_pressed(outlined):
			hydrant_decided = true
			if await street._offer(hydrant, "Steal", &"hydrant") == 1:
				await _steal_valve()
			street.control = true
			return
		await street.ticked
	hydrant.material.set_shader_parameter("active", false)


## The crow lands on the hydrant, twists the wheel off with its beak and keeps it.
func _steal_valve() -> void:
	await street._land(HYDRANT.x - 9.0)
	for i in 2:
		street._bird("09_pecking_walnut_on_tree")
		var w := wheel.create_tween()
		w.tween_property(wheel, "rotation", wheel.rotation - 1.2, 0.3)
		await street.crow.animation_finished
	Audio.sfx(&"valve_clank")
	valve_gone = true
	carrying = true
	street._bird("01_perched_idle")


## The street's _offer() calls dominoes.chosen(); these are the consequences it plays.
func stop_water() -> void:
	while not valve_gone:  # the ring closes before the beak has twisted the wheel off
		await street.ticked
	state = &"raging"
	Audio.loop(&"hose_spray", false)
	_spray_to(0.0, 0.2)
	await _wait(0.9)
	if _hose_man:
		_baffled(_hose_man)
	if _valve_man:  # he tries the bare spindle, then gives up
		_valve_man.play("turn_valve")
		await _valve_man.animation_finished
		_baffled(_valve_man)
	water_stopped.emit()


## The crow carries the wheel in its beak, and drops it on the first roof it touches.
func _carry_valve() -> void:
	var c: Vector2 = street._crow_centre()
	var right: bool = not street.crow.flip_h and not String(street.crow.animation) in street.FLY_LEFT
	wheel.position = c + Vector2(9 if right else -9, 2)
	var roof: float = dominoes._roof_at(c.x, street.GROUND)
	var above: bool = roof < street.GROUND - 20.0 and c.y < roof - 9.0
	# coming down onto a roof from above it (flying in front of a wall does not count)
	if _was_above and not above and street.airborne and roof < street.GROUND - 20.0 and c.y < roof + 6.0:
		_leave_valve(Vector2(c.x + (9 if right else -9), roof))
	_was_above = above


func _leave_valve(on: Vector2) -> void:
	carrying = false
	var y: float = dominoes._roof_at(on.x, street.GROUND)
	var fall := wheel.create_tween()
	fall.tween_property(wheel, "position", Vector2(on.x, y - 3.0), 0.35).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	fall.parallel().tween_property(wheel, "rotation", wheel.rotation + 2.0, 0.35)
	Audio.sfx(&"valve_clank")


## The crow needs its beak for the walnut: whatever it still carries is left where it is.
func drop_valve_now() -> void:
	if carrying:
		_leave_valve(street._crow_centre())


# ---------------------------------------------------------------- people

## The rider reaches the corner, gets off and sinks onto the kerb with his head in his hands.
func rider_watches() -> void:
	var biker: AnimatedSprite2D = street.biker
	var rider: AnimatedSprite2D = street.rider
	var frames: SpriteFrames = rider.sprite_frames
	if not frames.has_animation("sit_shock"):
		var tex: Texture2D = load(FIRE + "rider_sit_shock.png")
		for spec: Array in [["sit_shock", 0, 13, 8.0, false], ["sit_loop", 9, 13, 3.0, true]]:
			frames.add_animation(spec[0])
			frames.set_animation_speed(spec[0], spec[3])
			frames.set_animation_loop(spec[0], spec[4])
			for i in range(spec[1], spec[2]):
				var cell := AtlasTexture.new()
				cell.atlas = tex
				cell.region = Rect2(i * 64, 0, 64, 64)
				frames.add_frame(spec[0], cell)
	street._bike("22_getting_off_bicycle")
	await biker.animation_finished
	street._bike("bike_parked")
	street.take_pizza_out()
	rider.position = biker.position + street.STAND
	rider.flip_h = false
	rider.offset = street.FOOT_FEET
	rider.scale = Vector2.ONE * 0.65
	rider.show()
	rider.play("38_surprised")
	await rider.animation_finished
	rider.offset = Vector2(-32, -62)
	rider.play("sit_shock")
	await rider.animation_finished
	rider.play("sit_loop")


## Villagers stand and watch the fire while it is fought.
func _onlooker(strip: String, at: Vector2, face_left: bool) -> AnimatedSprite2D:
	var anims := {"idle": "npc:" + strip, "walk": "npc:" + strip, "panic": "fire:" + strip}
	if CHEERS.has(strip):
		anims[CHEERS[strip]] = "watcher_" + CHEERS[strip]
	var who: AnimatedSprite2D = dominoes._actor(anims, at, 0.5)
	who.flip_h = face_left
	who.play("idle")
	who.set_meta(&"strip", strip)
	_onlookers.append(who)
	return who


## The water is gone: everyone near the house runs, and more come, see it and run.
func start_panic() -> void:
	if _panic:
		return
	_panic = true
	Audio.sfx(&"crowd_panic")
	for who in _onlookers:
		if is_instance_valid(who):
			_flee(who)
	panic_started.emit()
	var strips := ["man_green", "woman_blue", "man_fur", "girl_winter", "woman_red_cloak"]
	var n := 0
	while is_inside_tree() and not dominoes.reached.has(&"ending"):
		await _wait(randf_range(2.2, 3.6))
		if absf(_camera_x() - _house.position.x) > 520.0:
			continue
		var from_left := n % 2 == 0
		var x := _camera_x() + (-270.0 if from_left else 270.0)
		var who := _onlooker(strips[n % strips.size()], Vector2(x, street.GROUND), not from_left)
		n += 1
		_walk_up_and_flee(who, from_left)


func _walk_up_and_flee(who: AnimatedSprite2D, from_left: bool) -> void:
	var stop := _house.position.x + 52.0 + (-PANIC_REACH if from_left else PANIC_REACH)
	await dominoes._walk(who, Vector2(stop, street.GROUND), 26.0, "walk")
	if is_instance_valid(who):
		Audio.sfx(&"person_scream")  # one latecomer: a single scream, not the whole crowd again
		await _flee(who)


## Runs away from the fire, arms up, until off screen.
func _flee(who: AnimatedSprite2D) -> void:
	if not is_instance_valid(who):
		return
	var away := -1.0 if who.position.x < _house.position.x + 52.0 else 1.0
	who.flip_h = away < 0.0
	who.play("panic")
	var to := Vector2(_camera_x() + away * 320.0, street.GROUND)
	var run := who.create_tween()
	run.tween_property(who, "position", to, absf(to.x - who.position.x) / 80.0)
	await run.finished
	if is_instance_valid(who):
		who.queue_free()


# ---------------------------------------------------------------- the street's checkpoints

## The crow lands on the grate: from here the walnut leads away, so the hydrant is no longer offered.
func close_hydrant() -> void:
	hydrant_closed = true
	hydrant.material.set_shader_parameter("active", false)


## The grate opens only once the firefighters are at work, so the fire has its moment.
func before_grate() -> void:
	if state == &"out":
		await _until_gone()
		return
	if not burning:
		return
	var give_up := _clock + 25.0
	while state == &"growing" and _clock < give_up:
		await street.ticked
	# the hose at work and the hydrant behind it: wait for the fire to go out (or, valve stolen, to rage)
	give_up = _clock + 30.0
	while state == &"hosed" and _clock < give_up:
		await street.ticked
	if state == &"out":
		await _until_gone()  # the win, then the crew packing up and driving off
	else:
		await _wait(3.0)  # the blaze has its moment


func _until_gone() -> void:
	var give_up := _clock + 25.0
	while not _gone and _clock < give_up:
		await street.ticked


func _process(delta: float) -> void:
	_clock += delta
	_physics_ropes(delta)
	_update_fire(delta)
	_update_stream()
	if carrying:
		_carry_valve()
	for i in _beacons.size():
		_beacons[i].modulate = (Color(1, 0.2, 0.2) if i == 0 else Color(0.4, 0.6, 1.0)) * (1.0 if fmod(_clock * 3.0 + i * 0.5, 1.0) < 0.5 else 0.15)


func _on_screen(x: float) -> bool:
	return absf(x - _camera_x()) < 230.0


func _camera_x() -> float:
	return street.camera.get_screen_center_position().x


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, false).timeout
