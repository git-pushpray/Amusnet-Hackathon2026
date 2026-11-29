extends Node2D
## Walnut story along the park and street; the player flies the crow with WASD.

const GROUND := 224.0                # sidewalk line
const RIDE_SPEED := 45.0              # the rider's one speed, from riding in on the left to riding away: well
									 # under the crow's flight (SPEED), so the crow catches him easily
const PEDAL := RIDE_SPEED / 55.0     # the cycling sheets were drawn for 55 px/s; pedal to match
const ROAD := Vector2(960, GROUND)   # where the cat's push leaves the walnut, on the pavement
const PECKS_TO_DROP := 3             # the third peck at the bag makes the rider brake and lose the walnut
const APPROACH_X := 1700.0           # left alone, the rider waits here until the crow catches up
const LIGHT_SIGHT := 160.0           # how near the crow must be before the corner light changes
const STOPPIE_X := 1896.0            # the rider's hard stop at the crossing, short of the bus lane
const FRONT_WHEEL := Vector2(12, 0) * BIKE  # front tyre's ground point from the rider's wheels' point
const RIDE_Y := GROUND               # the rider's wheels, on the pavement
const BIKE := 1.56                   # biker is drawn at 0.78; the anchors below were authored at 0.5
const HEAD := Vector2(-1, -30) * BIKE       # walnut on the rider's head, from the wheels' ground point
const BAG := Vector2(-8.5, -22.5) * BIKE    # walnut on top of the delivery bag
const BAG_AIR := BAG + Vector2(0, -3.25 * BIKE)  # first frame of the bag bounce, as a centre-pivot position
const INTRO_PACE := 0.7               # the opening runs 30% faster
const BAG_FOLLOW_SECONDS := 2.5 * INTRO_PACE
const CROW_CAMERA_RETURN_SECONDS := 1.6 * INTRO_PACE
const STAND := Vector2(-10, 2)       # standing rider's feet beside the parked bike
const DOOR := Vector2(44, 118)       # door_opening overlay inside house_brick.png
const BAG_INSIDE_W := 14.0         # the bag's inside width within the rim on the 96x80 bike sheets
const BAG_SIDE_RUN := 5            # fewer frames than this on one back-wall side is a tracing flicker, not a turn
const BIKE_OFFSET := Vector2(-48, -75)    # biker cell offset so the position is the wheels' ground point
const CRASH_OFFSET := Vector2(-48, -95)   # the same for the 184x100 crash cells, ground row 95
const CRASH_SHEETS := ["41_hit_by_walnut_crash", "44_getting_up_after_crash", "45_lifting_bike_back_up"]
const PIZZA_LEANING := preload("res://assets/delivery_man/pizza_box_leaning.png")  # leaning on the bag's back wall
const WALNUT_IN_BAG := preload("res://assets/delivery_man/walnut_in_bag.png")       # at the rider's scale
const CRASH_PACE := 0.5              # the crash, getting up and back on play at half speed
const CRASH_HIT := 8                 # crash frame the walnut meets his helmet; his head snaps down on 9
const CRASH_DOWN := 33               # crash frame he lies still, the walnut landing on his bag
const DOORSTEP := Vector2(7, 38)     # rider's feet at the door, from the door's top-left: on the top step
const DOORSTEP_SCALE := 0.4          # smaller on the top step, further back than the kerb
const FOOT_FEET := Vector2(-24, -62)      # 48x64 on-foot cell offset so the position is the feet
const BACK_FEET := Vector2(-34, -65)      # 68x68 back-view cell offset, the same
const PIZZA_SIGHT := 240.0           # how near the crow must be before the door opens
const DOOR_OPENING := preload("res://assets/city/buildings/house_brick/door_opening.png")
const DOOR_CLOSING := preload("res://assets/city/buildings/house_brick/door_closing.png")
const BAG_REACH := 86.0              # outline and E range for the bag: outlined means E works
const BAG_PERCH := Vector2(-6, 1)    # the crow's feet on the bag, from the top of its rim
const PECK_FLIGHT := 240.0           # px/s the crow closes in on the bag before a peck
const CAT_SPEED := 55.0
const DOG_SPEED := 80.0
const DOG_RUN := 150.0                # the dog's dash across the street in front of the braked bus
const PECK_REACH := 16.0             # horizontal distance at which a low crow pecks the dropped walnut on
const PECK_HOP := 160.0              # how far one peck sends it
const ANIMALS := "res://assets/city/animals/"
const CONSEQUENCES := "res://assets/consequences/"  # the animation brief's sheets
const DOG_SMALL := 0.55               # scale of the brief's 40x32 dog sheets next to the 64 px ones
const CAT_SCALE := 0.4               # the cat sheets are 64 px cells
const CAT_FEET := 27.0               # paws, in sheet pixels below the cell centre
# frame ranges of cat_wake.png (32 frames): curled -> standing, pawing and batting, then stretch, yawn and curl up
const CAT_WAKE_UP := Vector2i(0, 6)
const CAT_PLAY := Vector2i(7, 15)
const CAT_BACK_TO_SLEEP := Vector2i(16, 31)
const CENTRE := Vector2(-12, -12)    # walnut cell offsets for centre and ground pivots
const BASE := Vector2(-12, -21)
const CART_STOP := 1036.0            # the walnut rolls up against the balloon cart's front wheel
const CART_REACH := 138.0
const CURB_X := 1928.0               # end of the pavement at the crossroad
const CROSS_SIGHT := 120.0           # how near the crow must be before the walnut tips into the cross road
const SEWER := Vector2(2156, 243)    # the winter map's sewer grate, at the kerb past the side street
const UNDER := Vector2(2156, 482)    # walnut on the sewer ledge below the grate
const HORIZON := 150.0               # vanishing line of the cross road, as in tools/gen_crossroad_art.py
const VANISH_X := 1975.0             # the middle of the winter map's side street
const BUS_F := 74.0                  # at depth 1 the bus's tyres are on the GROUND line
const CREST := 189.0                 # the back street at the end of the side street, the brow the bus comes over
const CREST_DIP := 3.0               # how fast the bus sinks behind the brow with distance
const BUS_FAR := 5.5                 # depth where it starts, still hidden behind the brow
const BUS_GONE := 0.25               # depth where it has passed the camera
const BUS_SPEED := 1.2               # depth per second
const BUS_GROW := 1.6 / 74.0         # bus scale per pixel below the horizon, 1.6 on the crow's line
const BUS_DRIFT := 0.0               # the side street runs straight back, so the bus comes straight down it
const LANE_X := VANISH_X - BUS_DRIFT * (GROUND - HORIZON)  # the bus lane where it crosses the crow's line
## The pigeon's feet points over the town square, ending on the last roof: lamp tops, the town tree's
## tip and roofs. Lamps and the tree are read from the scene, so moving them moves the perch too.
const PIGEON_ROOFS := {&"town_hall": Vector2(2630, 83), &"apartment": Vector2(3165, 16), &"last": Vector2(3262, 49)}
const LAMP_TOP := Vector2(32, 1)  # a street lamp's cap, from its sprite position
var pigeon_perches: Array[Vector2] = []
const PIGEON_CELL := Vector2i(32, 32)
## The power cable at the crossroad, from the far corner's light pole to the blue house (top-left of power_cable).
const POWER_CABLE := Vector2(2005, 140)
const PIGEON_SCALE := 0.75
const PIGEON_FEET := Vector2(-16, -27)  # sprite cell offset so the position is the feet
const PIGEON_BEAK := Vector2(10, -16)   # beak from the feet, facing right, at cell scale
const PIGEON_SPEED := 120.0
const PIGEON_SPOOK := 72.0              # how near the crow gets before the pigeon flies on
const BRANCH := Vector2(124.5, 96.0) # walnut stem on the underside of the small branch
const PERCH := Vector2(114, 104)     # crow feet on the branch, a beak's reach from the walnut
const FEET := Vector2(-24, -42)      # crow cell offset, perched pivot
const PECK_HIT := 4                  # frame of 22_pecking_delivery_bag where the beak first meets the walnut
const MID := Vector2(-24, -24)       # crow cell offset, flight pivot
const PIVOT_STEP := Vector2(0, 9)    # distance between the two pivots at crow scale 0.5
const SPEED := 90.0
const FLY_DIRS: Array[String] = [     # by steering angle, clockwise from right
	"fly_dir_1_right", "fly_dir_8_down_right", "fly_dir_7_down", "fly_dir_6_down_left",
	"fly_dir_5_left", "fly_dir_4_up_left", "fly_dir_3_up", "fly_dir_2_up_right"]
const FLY_LEFT: Array[String] = ["fly_dir_4_up_left", "fly_dir_5_left", "fly_dir_6_down_left"]
const CAT_REACH := 138.0
const LEFT := -222.0
const RIGHT := 3354.0
const TOP := 12.0
const WALNUT_GROUND_ANIMATIONS := [
	&"rolling_right", &"bouncing_on_pavement", &"gradually_stopping", &"being_pushed", &"fast_rolling",
]
const WALNUT_ROLLING := [&"rolling_right", &"rolling_left", &"fast_rolling", &"slow_rolling"]
const WALNUT_SOUNDS := {  # walnut animation -> one-shot sound when it starts
	&"bouncing_on_pavement": &"walnut_bounce",
	&"bounce_on_delivery_bag": &"walnut_bounce",
	&"falling_through_sewer_grate": &"walnut_grate",
}

## Per-frame wait for the story. Unlike the tree's signal it stops once a restart removes this node.
signal ticked
## The cat has nudged the resting walnut.
signal pushed
## The beak meets the bag; count is how many pecks have landed so far.
signal bag_pecked(count: int)
signal started

## Hold the opening (crow perched, walnut on the branch) until start() is called.
@export var wait_for_start := false

@onready var walnut: AnimatedSprite2D = $Walnut
@onready var walnut_sparkle = $WalnutSparkle
@onready var crow: AnimatedSprite2D = $Crow
@onready var camera: Camera2D = $Camera
@onready var movement_hint: Sprite2D = $TutorialLayer/MovementHint
@onready var cat: Sprite2D = $Cat
@onready var cat_spot: Vector2 = cat.position
@onready var biker: AnimatedSprite2D = $Biker
@onready var rider: AnimatedSprite2D = $Rider  # the rider on foot, beside the parked bike
@onready var bus: Sprite2D = $Bus
@onready var shatter: ColorRect = owner.get_node("Shatter/Glass")
@onready var ring = owner.get_node("ChoiceRing")    # owner is the main scene

var pivots := {}
var beaks := {}      # crow animation -> per-frame walnut position inside the cell
var holding := false # walnut is in the crow's beak
var control := false # player steers the crow
var airborne := false
var follow: Node2D
var done := false
var riding := false  # walnut travels with the rider
var nut_at := HEAD   # walnut position relative to the rider while riding
var ride_to := -150.0
var ride_speed := RIDE_SPEED
var perched := true
var _perch_surfaces: Array[PackedVector2Array] = []
var returning_camera := false
var cat_alert := false  # the last peck has sent the walnut to the cat
const GUIDE_ARROW := preload("res://art/ui/chalk_chevron.png")
var arrow: Sprite2D
var _guide_idle := 0.0
var _guide_phase := 0.0
var _movement_hint_fade: Tween
var _guide_crossing := false
var _guide_grate := false
var _hydrant_guide_time := 5.0
var waiting_for_walnut := false
var sunk := false       # the walnut has dropped through the crossroad grate
var pigeon: Sprite2D    # placeholder: the static pigeon detail, flapping is faked with squash and tilt
var pigeon_carry := false
var jolt: Tween         # the rider's speed burst after a peck
var bag_pecks := 0      # pecks that have landed on the bag (read by the rider's consequences)
var at_light := false   # the rider is stopped at the crossing, out of the bus's way
var light_started := false
var tugging := false    # the balloon choice or tug is playing out
var cat_anim: Tween         # steps the cat sprite through its sheet
var rider_busy := false     # a one-shot consequence sheet is playing on the rider
var rider_next := ""        # what he goes back to after it
var rider_balloon := false  # he bought a balloon and tied it to his bag
var bag := {}               # biker sheet -> per frame [top x, top y, inside x0, y0, x1, y1, back wall side], cell pixels
var bag_masks := {}         # biker sheet -> its bag's inside, laid out like the sheet
var nut_in := false         # the walnut is inside the bag; only an event takes it out
var pizza_in := true        # the pizza box is inside the bag
var bag_seen := false       # the bag shows its inside: from when he pedals off after the crash
var _balloon_prop: Sprite2D # that balloon, for the sheets that do not draw it
var _ring_closed_frame := -1  # process frame the last choice closed on
var power_cable: Sprite2D
const BUS_BRAKE := preload("res://assets/consequences/bus_brake.png")
const BUS_SKID := preload("res://assets/consequences/bus_skid.png")
const CRASH_FEATHERS := preload("res://assets/city/fx/crash_feathers.png")
var bus_frame := 0           # 64 px column of the bus sheet being shown


func _ready() -> void:
	Audio.reset()  # a reload after a crash or an ending starts on the main theme again
	shatter.material.set_shader_parameter("feathers", CRASH_FEATHERS)
	if get_tree().has_meta(&"fade_after_crash"):
		_fade_in_after_crash()
	_load_sprites()
	for roof: Line2D in $Buildings.find_children("RoofSurface*", "Line2D"):
		var points := PackedVector2Array()
		for point in roof.points:
			points.append(to_local(roof.to_global(point)))
		_perch_surfaces.append(points)
	for lamp: Sprite2D in $Props.find_children("wc_street_lamp_*", "Sprite2D", false):
		_perch_surfaces.append(PackedVector2Array([lamp.position + Vector2(27, 2), lamp.position + Vector2(35, 2)]))
	_spawn_npcs()
	add_child(dominoes)
	dominoes.setup(self, owner.get_node("CharacterFrameHUD"))  # ring.hud is not ready yet
	add_child(interactions)
	interactions.setup(self)
	add_child(mouse_sequence)
	mouse_sequence.setup(self)
	add_child(errands)
	errands.setup(self)
	pigeon_perches = _pigeon_perches()
	follow = walnut
	_cat_play("cat_sleep", 6.0, true)
	cat.show()
	_make_arrow()
	_make_pigeon()
	biker.material.set_shader_parameter("pizza_tex", PIZZA_LEANING)
	biker.material.set_shader_parameter("nut_tex", WALNUT_IN_BAG)
	power_cable = Sprite2D.new()
	power_cable.centered = false
	power_cable.position = POWER_CABLE
	$Props.add_child(power_cable)
	dominoes._still(power_cable, "power_cable")
	add_child(city_lights)
	city_lights.setup(self)
	add_child(fire_chain)
	fire_chain.setup(self)
	RenderingServer.frame_pre_draw.connect(_attach)
	_story()


const NpcScript := preload("res://scenes/map/npc.gd")
## Villagers on the pavement: strip, start x, end x, speed. Ranges are kept apart so they never bunch up.
const NPCS := [
	["man_fur", 40.0, 330.0, 16.0],
	["girl_winter", 380.0, 640.0, 18.0],
	["man_green", 690.0, 960.0, 15.0],
	["woman_blue", 1010.0, 1280.0, 17.0],
	["boy_winter", 1330.0, 1500.0, 22.0],
	["woman_red_cloak", -220.0, -60.0, 14.0],
]

var npcs: Array[AnimatedSprite2D] = []
const Dominoes := preload("res://scenes/map/dominoes.gd")
var dominoes := Dominoes.new()
const CityLights := preload("res://scenes/map/city_lights.gd")
var city_lights := CityLights.new()
const Roadmap := preload("res://scenes/map/roadmap.gd")  # ROADMAP switches, all off
const Interactions := preload("res://scenes/map/interactions.gd")
var interactions := Interactions.new()
const MouseSequence := preload("res://scenes/map/mouse_sequence.gd")
var mouse_sequence := MouseSequence.new()
const Errands := preload("res://scenes/map/errands.gd")
var errands := Errands.new()  # the Miracle chain: carrying things back and hanging the Christmas lights
const FireChain := preload("res://scenes/map/fire_chain.gd")
var fire_chain := FireChain.new()  # garland cables, the cat on the wire, the corner house fire, the hydrant
var bus_k := 1.0          # eases the bus to a stop for the dog and back
var walnut_flicked := false


func _spawn_npcs() -> void:
	for spec in NPCS:
		var npc := NpcScript.new()
		$Props.add_child(npc)
		npc.setup(spec[0], spec[1], spec[2], spec[3])
		npc.position.y = GROUND
		npcs.append(npc)


func _load_sprites() -> void:
	walnut.sprite_frames = load_walnut_frames(pivots)
	$Particles.sprite_frames = walnut.sprite_frames
	crow.sprite_frames = load_crow_frames(beaks)

	var shadow := SpriteFrames.new()
	_add(shadow, "fly", "res://assets/crow/37_flying_shadow_8f.png", Vector2i(48, 16), 16, true)
	$CrowShadow.sprite_frames = shadow

	var bike := SpriteFrames.new()
	var foot := SpriteFrames.new()
	var sheets := _json("res://assets/delivery_man/manifest.json")
	for key in sheets:
		var a: Dictionary = sheets[key]
		if a.frame_w == 96:
			_add(bike, key, "res://assets/delivery_man/%s.png" % key, Vector2i(96, 80), 18.0 * PEDAL if a.loop else 18.0, a.loop)
		else:  # on foot, played once each time
			_add(foot, key, "res://assets/delivery_man/%s.png" % key, Vector2i(48, 64), 18, false)
	_add(foot, "43_walking_away_back_view", "res://assets/delivery_man/43_walking_away_back_view.png", Vector2i(68, 68), 18, true)
	_add(foot, "43_back_view_standing", "res://assets/delivery_man/43_back_view_standing.png", Vector2i(68, 68), 1, false)
	_add(bike, "bike_parked", "res://assets/delivery_man/bike_parked.png", Vector2i(96, 80), 1, false)
	for sheet in ["rider_ring_bell", "rider_pizza_box_falls", "rider_buy_balloon"]:  # the consequence sheets
		_add(bike, sheet, CONSEQUENCES + sheet + ".png", Vector2i(96, 80), 12, false)
	for sheet in ["rider_pedal_hard", "rider_cycling_with_balloon"]:
		_add(bike, sheet, CONSEQUENCES + sheet + ".png", Vector2i(96, 80), 14.0 * PEDAL, true)
	for sheet in CRASH_SHEETS:  # tools/gen_getting_up.py finds the bag tops on them
		_add(bike, sheet, "res://assets/delivery_man/%s.png" % sheet, Vector2i(184, 100), 20, false)
	_add(foot, "24_walking", "res://assets/delivery_man/24_walking.png", Vector2i(48, 64), 18, true)
	bag = _json("res://assets/delivery_man/bag_tops.json")  # tools/gen_getting_up.py
	for sheet in bag:
		bag_masks[sheet] = load("res://assets/delivery_man/bag_masks/%s.png" % sheet)
		_steady_bag_side(bag[sheet])
	biker.sprite_frames = bike
	rider.sprite_frames = foot
	biker.animation_changed.connect(_rider_balloon_shown)
	biker.animation_changed.connect(func(): biker.offset = CRASH_OFFSET if String(biker.animation) in CRASH_SHEETS else BIKE_OFFSET)

	var dog := SpriteFrames.new()
	dog.remove_animation("default")
	_add(dog, "sit", ANIMALS + "dog/dog_idle.png", Vector2i(64, 64), 6, true)
	_add(dog, "look", ANIMALS + "dog/dog_notice.png", Vector2i(64, 64), 6, true, 11)  # head up, tail wagging
	_add(dog, "run", ANIMALS + "dog/dog_walk.png", Vector2i(64, 64), 40, true)  # a walk sheet: fast enough not to skate at 80-90 px/s
	_add(dog, "hide", CONSEQUENCES + "dog_hide.png", Vector2i(40, 32), 6, true)
	_add(dog, "jump", CONSEQUENCES + "dog_jump_at_balloon.png", Vector2i(40, 32), 12, true)
	_add(dog, "swipe", CONSEQUENCES + "dog_swipe_walnut.png", Vector2i(40, 32), 10, false)
	_add(dog, "front", CONSEQUENCES + "dog_run_front.png", Vector2i(40, 32), 12, true)
	$Props/Dog.sprite_frames = dog
	$Props/Dog.animation_changed.connect(_dog_size)
	$Props/Dog.play("sit")


## The brief's dog sheets are 40x32 cells drawn smaller: keep the dog the same size, paws on the same line.
func _dog_size() -> void:
	var dog: AnimatedSprite2D = $Props/Dog
	var small := String(dog.animation) in ["hide", "jump", "swipe", "front"]
	dog.scale = Vector2.ONE * (DOG_SMALL if small else 0.5)
	dog.offset = Vector2(0, 14.0 / DOG_SMALL - 16.0) if small else Vector2.ZERO


## Plays the cycling state the story asks for. With the bought balloon on the bag every cycling loop is
## rider_cycling_with_balloon; while a one-shot consequence sheet plays, the change waits for it.
func _bike(anim: String) -> void:
	if rider_balloon and anim in ["13_cycling_normal", "14_cycling_quickly", "15_cycling_slowly"]:
		anim = "rider_cycling_with_balloon"
	if rider_busy:
		rider_next = anim
		return
	biker.play(anim)


## A one-shot rider sheet from a consequence (ring the bell, lose the pizza box, buy a balloon).
func rider_once(anim: String) -> void:
	while rider_busy:
		await biker.animation_finished
	rider_next = String(biker.animation)
	rider_busy = true
	biker.play(anim)
	await biker.animation_finished
	rider_busy = false
	if biker.sprite_frames.get_animation_loop(rider_next):
		_bike(rider_next)  # back to cycling; a finished one-shot (a brake) is not replayed


func set_rider_balloon(on: bool) -> void:
	rider_balloon = on
	if on and not _balloon_prop:
		_balloon_prop = Sprite2D.new()
		_balloon_prop.texture = load("res://assets/city/destiny/balloon_single.png")
		_balloon_prop.hframes = 2
		_balloon_prop.scale = Vector2.ONE * 0.5 / biker.scale.x
		_balloon_prop.position = BAG / biker.scale.x + Vector2(0, -34)
		biker.add_child(_balloon_prop)
	if not on and String(biker.animation) == "rider_cycling_with_balloon":
		biker.play("13_cycling_normal")
	_rider_balloon_shown()


func _rider_balloon_shown() -> void:
	if _balloon_prop:
		_balloon_prop.visible = rider_balloon and not String(biker.animation) in ["rider_cycling_with_balloon", "rider_buy_balloon"]


## Walnut sheets; fills `pivot_names` with each sheet's pivot name.
static func load_walnut_frames(pivot_names: Dictionary) -> SpriteFrames:
	var w := SpriteFrames.new()
	for s in _json("res://assets/walnut/manifest.json").sheets:
		var path := "res://assets/walnut/" + String(s.image).get_file()
		_add(w, s.name, path, Vector2i(24, 24), s.fps, s.loop)
		pivot_names[s.name] = s.pivot
	return w


## Crow sheets, plus "_bare" walnut-less versions; fills `beak_points` with their per-frame walnut positions.
static func load_crow_frames(beak_points: Dictionary) -> SpriteFrames:
	var c := SpriteFrames.new()
	var manifest: Dictionary = _json("res://assets/crow/manifest.json")
	for key in manifest.directional_flight:
		var a: Dictionary = manifest.directional_flight[key]
		_add(c, key, "res://assets/crow/%s.png" % key, Vector2i(48, 48), a.fps, true)
	var anims: Dictionary = manifest.animations
	for key in anims:
		var a: Dictionary = anims[key]
		_add(c, key, "res://assets/crow/%s.png" % key, Vector2i(48, 48), a.fps, a.playback == "loop")
	for key in ["27_picking_up_walnut", "28_idle_with_walnut_in_beak", "29_flying_with_walnut", "34_final_scene_looking_around"]:
		var a: Dictionary = anims[key]
		var bare: String = key + "_bare"
		_add(c, bare, "res://assets/crow/%s__crow_only.png" % key, Vector2i(48, 48), a.fps, a.playback == "loop")
		var sheet: Image = load("res://assets/crow/%s__walnut_only.png" % key).get_image()
		var points: Array[Vector2] = []
		var last := Vector2(42, 28)
		for i in sheet.get_width() / 48:
			var used := sheet.get_region(Rect2i(i * 48, 0, 48, 48)).get_used_rect()
			if used.has_area():
				last = Vector2(used.get_center())
			points.append(last)
		beak_points[bare] = points
	return c


static func _json(path: String) -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(path))


static func _add(frames: SpriteFrames, key: String, path: String, cell: Vector2i, fps: float, loop: bool, first := 0) -> void:
	var texture: Texture2D = load(path)
	assert(texture != null, "missing sheet: " + path)
	frames.add_animation(key)
	frames.set_animation_speed(key, fps)
	frames.set_animation_loop(key, loop)
	for i in range(first, texture.get_width() / cell.x):
		var atlas := AtlasTexture.new()
		atlas.atlas = texture
		atlas.region = Rect2(i * cell.x, 0, cell.x, cell.y)
		frames.add_frame(key, atlas)


## Runs after tweens so the walnut stays in the beak or on the bicycle.
## Puts the walnut into the rider's bag, or takes it out. Inside, the walnut sprite is hidden and the
## bag's shader draws it in there.
func _in_bag(on: bool) -> void:
	nut_in = on
	walnut.visible = not on


## The pizza box leaves the bag: it slid off, or he took it out to deliver it.
func take_pizza_out() -> void:
	pizza_in = false


## The traced back-wall side (frame[6]) flips for a frame or two where his body is hard to count, which
## threw the box and the walnut from one side of the open bag to the other. A run shorter than
## BAG_SIDE_RUN takes the side of the run before it (the first, the first long run's side).
func _steady_bag_side(frames: Array) -> void:
	var runs: Array = []  # [side, start, length]
	for i in frames.size():
		var side: int = signi(int(frames[i][6]))
		if runs.is_empty() or runs[-1][0] != side:
			runs.append([side, i, 0])
		runs[-1][2] += 1
	var keep := 0
	for run: Array in runs:
		if run[2] >= BAG_SIDE_RUN:
			keep = run[0]
			break
	if keep == 0:
		return  # no steady side anywhere: leave the sheet as traced
	for run: Array in runs:
		if run[2] >= BAG_SIDE_RUN:
			keep = run[0]
		for i in range(run[1], run[1] + run[2]):
			frames[i][6] = keep
	assert(frames.all(func(f): return f[6] != 0))


## Once he pedals off after the crash, with the walnut and the pizza box in it, the bag shows its inside:
## its own pixels go dark inside a dark red rim, the box leaning on its back wall and the walnut on its
## floor at the front. Once either is out the bag is solid.
func _show_bag(frame: Array) -> void:
	var sheet := String(biker.animation)
	var open: bool = bag_seen and nut_in and pizza_in and frame[2] >= 0
	biker.material.set_shader_parameter("bag_open", open)
	if not open:
		return
	var x0: float = frame[2] + 1.0  # within the rim
	var y0: float = frame[3] + 1.0
	# the traced right edge jitters a pixel or two frame to frame (most when he stands still), so on the
	# bike sheets the inside keeps one width from its left edge; the crash sheets tilt the bag, so keep theirs
	var x1: float = frame[4] if sheet in CRASH_SHEETS else x0 + BAG_INSIDE_W
	var y1: float = frame[5]
	var box := Vector2(PIZZA_LEANING.get_size().x, minf(PIZZA_LEANING.get_size().y, y1 - y0))
	var nut := WALNUT_IN_BAG.get_size()
	var against_right: bool = frame[6] > 0
	var box_x := x1 - box.x if against_right else x0
	var nut_x := x0 if against_right else x1 - nut.x  # the front corner, away from him
	biker.material.set_shader_parameter("bag_mask", bag_masks[sheet])
	biker.material.set_shader_parameter("bag_cell", Vector2(184, 100) if sheet in CRASH_SHEETS else Vector2(96, 80))
	biker.material.set_shader_parameter("bag_rect", Vector4(frame[2], frame[3], frame[4] + 1.0, frame[5] + 1.0))
	biker.material.set_shader_parameter("pizza_rect", Vector4(box_x, y1 - box.y, box.x if against_right else -box.x, box.y))
	biker.material.set_shader_parameter("nut_rect", Vector4(nut_x, y1 - nut.y, nut.x, nut.y))
	walnut.position = biker.position + (Vector2(nut_x + nut.x / 2.0, y1) + biker.offset) * biker.scale  # where it comes out


func _attach() -> void:
	if holding and beaks.has(String(crow.animation)):
		var point: Vector2 = beaks[String(crow.animation)][crow.frame]
		if crow.flip_h:
			point.x = 48 - point.x
		walnut.position = crow.position + (crow.offset + point) * crow.scale
	if riding:
		var frames: Array = bag.get(String(biker.animation), [])
		if nut_in and biker.frame < frames.size():
			var frame: Array = frames[biker.frame]
			nut_at = (Vector2(frame[0], frame[1]) + biker.offset) * biker.scale
			walnut.position = biker.position + nut_at
			_show_bag(frame)
		else:
			walnut.position = biker.position + nut_at
			biker.material.set_shader_parameter("bag_open", false)
	else:  # off the bike the last sheet's bag mask no longer lines up and would tear through him
		biker.material.set_shader_parameter("bag_open", false)
	if errands.carrying:
		errands.attach()
	if pigeon_carry:
		var beak := PIGEON_BEAK * PIGEON_SCALE
		if pigeon.flip_h:
			beak.x = -beak.x
		walnut.position = pigeon.position + beak.rotated(pigeon.rotation)


func _process(delta: float) -> void:
	if control:
		_steer(delta)
	else:
		_last_crow = crow.position  # scripted moves are not flight speed: no spike when control returns
	biker.position.x = move_toward(biker.position.x, ride_to, ride_speed * delta)
	if not returning_camera:
		camera.position.x = follow.position.x  # camera limits clamp both ends
	$WalnutShadow.position = Vector2(walnut.position.x, GROUND)
	$WalnutShadow.visible = not holding and absf(walnut.position.y - GROUND) < 1.0 and walnut.modulate.a > 0.9
	var grounded := not holding and not riding and walnut.visible and walnut.modulate.a > 0.9
	var centre := walnut.position + (walnut.offset + Vector2(12, 12)) * walnut.scale
	var resting_on_ledge := done and walnut.animation == &"resting_underground"
	walnut_sparkle.track(centre, grounded and (walnut.animation in WALNUT_GROUND_ANIMATIONS or resting_on_ledge), delta)
	$CrowShadow.position = Vector2(crow.position.x, GROUND)
	$CrowShadow.visible = airborne
	_point_arrow(delta)
	ticked.emit()


func _steer(delta: float) -> void:
	crow_speed = crow.position.distance_to(_last_crow) / maxf(delta, 0.001)
	_last_crow = crow.position
	if Roadmap.HAZARDS:
		_check_hazards()  # ROADMAP 1.5
	var dir := Vector2(_axis(KEY_A, KEY_D), _axis(KEY_W, KEY_S)).normalized()
	# the left-facing flight loops are drawn facing left, so they remember the facing instead of flip_h
	var left := crow.flip_h or String(crow.animation) in FLY_LEFT
	if dir.x != 0.0:
		left = dir.x < 0.0
	crow.flip_h = left
	if not airborne:
		if dir.y < 0.0 or (perched and dir != Vector2.ZERO and (dir.y == 0.0 or crow.position == PERCH)):
			if movement_hint.visible and _movement_hint_fade == null:
				_movement_hint_fade = create_tween().set_ignore_time_scale().set_trans(Tween.TRANS_SINE)
				_movement_hint_fade.tween_interval(3.0)
				_movement_hint_fade.tween_property(movement_hint, "modulate:a", 0.0, 1.2)
				_movement_hint_fade.tween_callback(movement_hint.hide)
			perched = false
			crow.position -= PIVOT_STEP  # same pixels, flight pivot
			_last_crow -= PIVOT_STEP  # a pivot change, not movement: it must not read as a fast obstacle hit
			airborne = true
			follow = crow
			$CrowShadow.play("fly")
			Audio.sfx(&"crow_flap")
		else:
			if not perched:
				crow.position.x = clampf(crow.position.x + dir.x * SPEED * 0.5 * delta, LEFT, RIGHT)
			if holding:
				_pose("28_idle_with_walnut_in_beak_bare", FEET, "held_in_crow_beak")
			elif errands.carrying:
				_pose("28_idle_with_walnut_in_beak_bare", FEET)
			else:
				_pose("20_walking" if dir.x != 0.0 and not perched else "01_perched_idle", FEET)
			return
	var lowest := GROUND - PIVOT_STEP.y
	var next := (crow.position + dir * SPEED * delta).clamp(Vector2(LEFT, TOP), Vector2(RIGHT, lowest))
	var landing := _perch_landing(crow.position + PIVOT_STEP, next + PIVOT_STEP) if dir.y > 0.0 else Vector2.INF
	if landing != Vector2.INF:
		crow.position = landing
		_last_crow += PIVOT_STEP
		airborne = false
		perched = true
		crow.flip_h = left
		if holding:
			_pose("28_idle_with_walnut_in_beak_bare", FEET, "held_in_crow_beak")
		elif errands.carrying:
			_pose("28_idle_with_walnut_in_beak_bare", FEET)
		else:
			_pose("01_perched_idle", FEET)
		return
	crow.position = next
	if dir.y >= 0.0 and crow.position.y >= lowest:
		crow.position += PIVOT_STEP
		_last_crow += PIVOT_STEP
		airborne = false
		if String(crow.animation) in FLY_LEFT:
			crow.flip_h = false  # still showing for this frame
	elif holding:
		_pose("29_flying_with_walnut_bare", MID, "carried_by_flying_crow")
	elif errands.carrying:
		_pose("29_flying_with_walnut_bare", MID)
	else:
		crow.flip_h = false
		var key: String = "fly_dir_5_left" if left else "fly_dir_1_right"  # hovering
		if dir != Vector2.ZERO:
			key = FLY_DIRS[posmod(roundi(dir.angle() / (PI / 4.0)), 8)]
		_pose(key, MID)


## Land at the first roof edge or lamp top crossed by the crow's feet.
func _perch_landing(from: Vector2, to: Vector2) -> Vector2:
	var landing := Vector2.INF
	for points in _perch_surfaces:
		for edge in points.size() - 1:
			var hit: Variant = Geometry2D.segment_intersects_segment(from, to, points[edge], points[edge + 1])
			if hit is Vector2 and hit.y < landing.y:
				landing = hit
	return landing


func _axis(negative: Key, positive: Key) -> float:
	return float(Input.is_physical_key_pressed(positive)) - float(Input.is_physical_key_pressed(negative))


## Switches animations only on change, so held keys do not restart them.
func _pose(key: String, offset: Vector2, nut: String = "") -> void:
	crow.offset = offset
	if crow.animation != key:
		crow.play(key)
	if nut != "" and walnut.animation != nut:
		_nut(nut)


func _unhandled_input(event: InputEvent) -> void:
	if done and event.is_action_pressed("ui_accept"):
		get_tree().reload_current_scene()
	elif in_intro and event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_SPACE:
		_skip_intro(true)
		get_viewport().set_input_as_handled()


## Space during the opening fast-forwards it to the moment the player gets control: every tween,
## timer and animation runs INTRO_SKIP_SPEED times faster, with the sound muted meanwhile.
const INTRO_SKIP_SPEED := 12.0
var in_intro := false


func _skip_intro(on: bool) -> void:
	Engine.time_scale = INTRO_SKIP_SPEED if on else 1.0
	AudioServer.set_bus_mute(0, on)


func _exit_tree() -> void:
	if Engine.time_scale != 1.0:
		_skip_intro(false)  # never leave the next scene fast-forwarded or muted


func start() -> void:
	started.emit()


func rest_walnut_on_branch() -> void:
	walnut.pause()
	walnut.set_frame_and_progress(0, 0.0)


## A peck lands: the walnut swings once from rest, then rests again.
func _knock_walnut() -> void:
	_nut("shaking_on_branch")
	if not walnut.animation_looped.is_connected(rest_walnut_on_branch):
		walnut.animation_looped.connect(rest_walnut_on_branch, CONNECT_ONE_SHOT)


func _nut(key: String) -> void:
	var pivot: String = "ground" if key == "picked_up_by_crow" else pivots[key]
	if pivot.ends_with("ground"):
		walnut.offset = Vector2(-12, -21)
	elif pivot == "stem-top":
		walnut.offset = Vector2(-12, 0)
	else:
		walnut.offset = Vector2(-12, -12)
	walnut.play(key)
	var anim := StringName(key)  # the tables are keyed by StringName
	Audio.loop(&"walnut_roll", anim in WALNUT_ROLLING)
	if WALNUT_SOUNDS.has(anim):
		Audio.sfx(WALNUT_SOUNDS[anim])


func _bird(key: String, offset: Vector2 = FEET, sound := true) -> void:
	crow.offset = offset
	crow.play(key)
	if not sound:
		return
	if key in ["09_pecking_walnut_on_tree", "22_pecking_delivery_bag"]:
		Audio.sfx(&"crow_peck")
	elif key == "30_surprised_reaction":
		Audio.sfx(&"crow_caw")


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, false).timeout


func _pan_to_crow() -> void:
	returning_camera = true
	follow = crow
	camera.position.x = camera.get_screen_center_position().x
	var smoothing := camera.position_smoothing_enabled
	camera.position_smoothing_enabled = false
	var pan := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	pan.tween_property(camera, "position:x", crow.position.x, CROW_CAMERA_RETURN_SECONDS)
	await pan.finished
	camera.position_smoothing_enabled = smoothing
	camera.reset_smoothing()
	returning_camera = false


func _until_frame(sprite: AnimatedSprite2D, frame: int) -> void:
	while sprite.frame < frame:
		await sprite.frame_changed


func _move(node: Node2D, to: Vector2, seconds: float, trans := Tween.TRANS_LINEAR, easing := Tween.EASE_IN_OUT) -> void:
	var tween := create_tween()
	tween.tween_property(node, "position", to, seconds).set_trans(trans).set_ease(easing)
	await tween.finished


func _puff(at: Vector2) -> void:
	$Particles.position = at
	$Particles.show()
	$Particles.play("impact_particles")
	await $Particles.animation_finished
	$Particles.hide()


## What the ring shows for the three original choices, [leave, act]; `label` stays the id dominoes.CHOICES
## keys on. The ROADMAP choices (which pass a choice_id and reuse "Peck") keep "Leave" and their label.
## Neither side may hint which option is the good one (docs/GAME_DESIGN.md).
const CHOICE_TEXT := {
	"Peck": ["Let him pedal", "Peck that bag!"],
	"Wake": ["Let her snooze", "Boop the cat"],
	"Pull": ["Fly on by", "Grab a balloon"],
}


## Freezes the crow, outlines the target and returns 0 (leave, or time ran out) or 1.
## The new choices pass their id from dominoes.LABELS (ROADMAP 1.1), since their labels repeat.
func _offer(target: CanvasItem, label: String, choice_id: StringName = &"") -> int:
	control = false
	target.material.set_shader_parameter("active", true)
	ring.ask(CHOICE_TEXT[label] if choice_id == &"" and CHOICE_TEXT.has(label) else ["Leave", label], 0)
	var timed_out: bool = await ring.hud.decision_ended
	var pick: int = 0 if timed_out else await ring.chosen
	_ring_closed_frame = Engine.get_process_frames()
	if not timed_out:
		owner.get_node("ChoiceRipple").play(target)
	target.material.set_shader_parameter("active", false)
	dominoes.chosen(label, &"timeout" if timed_out else (&"act" if pick == 1 else &"leave"), choice_id)
	return pick


## True when the crow goes for the bag: each peck makes the rider jolt forward, and the third one (or
## reaching the cat's spot after any peck) makes him brake and drop the walnut before the cat.
## False when the crow leaves the bag alone or the chance passes; then the cat just sleeps.
func _bag_event() -> bool:
	var cutoff := cat_spot.x - 60.0
	var pecks := 0
	while true:
		var x := biker.position.x
		if x > cutoff and pecks == 0:
			break
		if pecks > 0 and x >= cutoff - 20.0:
			biker.material.set_shader_parameter("active", false)
			return true
		var distance := _crow_centre().distance_to(biker.position + BAG)
		# only while he pedals a cycling loop: the outline is clipped to the bag's usual place, so on the
		# bell, pizza-box and look-back sheets (playing or held on their last frame) it broke into stray shapes
		var busy := rider_busy or crow.animation == &"22_pecking_delivery_bag" \
			or not biker.sprite_frames.get_animation_loop(biker.animation)
		var outlined := distance < BAG_REACH and errands.carrying == null
		biker.material.set_shader_parameter("active", outlined and not busy)  # E still pecks while it is hidden
		if _interact_pressed(outlined):
			biker.material.set_shader_parameter("active", false)  # off for the peck; the loop relights it after
			if pecks == 0 and await _offer(biker, "Peck") == 0:
				control = true
				break
			pecks += 1
			if pecks >= PECKS_TO_DROP:
				biker.material.set_shader_parameter("active", false)
				return true
			ride_to = minf(ride_to, cutoff)  # he cannot carry it past the cat once the crow has tried
			await _peck_jolt()
			continue
		await ticked
	biker.material.set_shader_parameter("active", false)
	if jolt:
		jolt.kill()
	ride_speed = RIDE_SPEED  # the chance has passed; he rides on at his usual pace
	_bike("13_cycling_normal")
	_cat_arrives(false)
	return false


## The E that confirms a ring (same frame) must not also open the next one. While the crow carries
## something, E goes only to the errands, which pass `carrying_ok`.
func _interact_pressed(in_range: bool, carrying_ok := false) -> bool:
	return in_range and control and not ring.hud.is_deciding() and Engine.get_process_frames() != _ring_closed_frame \
		and (carrying_ok or errands.carrying == null) and Input.is_action_just_pressed(&"interact")


## The one proximity rule for the balloon cart on both bag routes: the crow's middle near the cart's middle, low or high.
func _near_cart() -> bool:
	var cart: Sprite2D = $Props/BalloonCart
	return _crow_centre().distance_to(cart.position + cart.get_rect().size * 0.5) < CART_REACH


## Where the crow flies to before a peck, wherever the bike has got to: just above its landing spot.
func _bag_spot() -> Vector2:
	return _bag_perch() - PIVOT_STEP


## The crow's feet on the bag's top rim, a little behind its middle so the beak comes down into the
## open bag. Follows the bag frame by frame (bag_tops.json), so the crow rides its bob and the jolts.
func _bag_perch() -> Vector2:
	var top := biker.position + BAG
	var frames: Array = bag.get(String(biker.animation), [])
	if biker.frame < frames.size():
		var f: Array = frames[biker.frame]
		top = biker.position + (Vector2(f[0], f[1]) + biker.offset) * biker.scale
	return top + BAG_PERCH


## Flies the crow to the moving bag at a visible speed, lands on its rim and starts a peck; returns on
## the frame the beak meets the bag. The crow rides the bag until _leave_bag().
func _peck_contact() -> void:
	control = false
	if not airborne:
		crow.position -= PIVOT_STEP
		airborne = true
		$CrowShadow.play("fly")
	perched = false
	crow.flip_h = false
	_bird("fly_dir_1_right", MID)
	var from := crow.position
	var fly := create_tween()
	fly.tween_method(func(k: float): crow.position = from.lerp(_bag_spot(), k), 0.0, 1.0,
		clampf(from.distance_to(_bag_spot()) / PECK_FLIGHT, 0.08, 0.3)).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	await fly.finished
	crow.position = _bag_perch()  # flight pivot to feet pivot: the same pixels, now standing on the rim
	_bird("22_pecking_delivery_bag", FEET)
	_stay_on_bag()
	await _until_frame(crow, PECK_HIT)
	bag_pecks += 1
	bag_pecked.emit(bag_pecks)


func _stay_on_bag() -> void:
	while crow.animation == &"22_pecking_delivery_bag":
		crow.position = _bag_perch()
		await ticked


## Hops up off the bag's rim into flight.
func _leave_bag() -> void:
	crow.position = _bag_perch() - PIVOT_STEP  # feet pivot back to flight pivot
	_bird("fly_dir_1_right", MID)


## A peck that misses its chance: the rider jolts forward with the walnut still on the bag.
func _peck_jolt() -> void:
	await _peck_contact()
	_bump(2.0)
	if jolt:
		jolt.kill()
	_bike("19_looking_back_after_peck")  # startled, he looks back but keeps his speed
	jolt = create_tween()
	jolt.tween_interval(1.0)
	jolt.tween_callback(_bike.bind("13_cycling_normal"))
	await _until_frame(crow, 10)
	_leave_bag()
	control = true


func _peck_bag() -> void:
	if jolt:
		jolt.kill()  # its last step would put him back to cycling over the brake
	ride_speed = RIDE_SPEED
	control = false
	while rider_busy:  # a bell or pizza sheet still playing would swallow the brake
		await ticked
	await _peck_contact()
	ride_to = biker.position.x
	_bike("17_braking_suddenly_RAW")
	Audio.sfx(&"bike_brake")
	_bump(2.0)
	await crow.animation_finished
	_leave_bag()
	_move(crow, Vector2(crow.position.x - 6, GROUND - PIVOT_STEP.y), 0.3, Tween.TRANS_SINE, Tween.EASE_OUT)
	_in_bag(false)
	riding = false
	_rider_wonders()
	await _hop(Vector2(biker.position.x + 10, GROUND), 6.0, 0.35)  # just drops off the bag
	assert(walnut.position.x < walnut_rest(), "walnut dropped past the cat; the peck path would stall")
	control = true
	_nut("bouncing_on_pavement")
	_puff(walnut.position)
	await walnut.animation_finished
	_nut("gradually_stopping")


## One guide in the world for the chase and the optional errands.
func _make_arrow() -> void:
	arrow = Sprite2D.new()
	arrow.name = "ObjectiveArrow"
	arrow.texture = GUIDE_ARROW
	arrow.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	arrow.z_index = 20
	arrow.hide()
	add_child(arrow)


func _guide_target(delta: float, from: Vector2) -> Vector2:
	var carrying_goal: Vector2 = errands.guidance_target(from)
	if errands.carrying:
		return carrying_goal
	if fire_chain.state == &"hosed" and not fire_chain.hydrant_decided and not fire_chain.hydrant_closed and _hydrant_guide_time > 0.0:
		_hydrant_guide_time -= delta
		return fire_chain.hydrant.position + Vector2(0, -8)
	if _guide_grate:
		return SEWER
	if pigeon_carry and pigeon.visible:
		return pigeon.position + Vector2(0, -6)
	if (waiting_for_walnut or riding or walnut.visible) and not holding and not sunk:
		return walnut.position + Vector2(0, -3)
	return carrying_goal


func _point_arrow(delta: float) -> void:
	if not control or _guide_crossing or bus.visible or ring.is_open():
		_guide_idle = 0.0
		arrow.hide()
		return

	_guide_idle = _guide_idle + delta if crow_speed < 8.0 else 0.0
	var from := _crow_centre()
	var target := _guide_target(delta, from)
	if target == Vector2.INF or from.distance_to(target) < 30.0:
		arrow.hide()
		return

	var map_viewport := get_viewport() as SubViewport
	var view_size := get_viewport_rect().size
	if map_viewport and map_viewport.size_2d_override != Vector2i.ZERO:
		view_size = Vector2(map_viewport.size_2d_override)
	var view := Rect2(Vector2.ZERO, view_size / camera.zoom)
	view.position = camera.get_screen_center_position() - view.size * 0.5
	var inner := view.grow(-14.0 / camera.zoom.x)
	_guide_phase = fposmod(_guide_phase + delta * TAU / 1.4, TAU)
	var bob := sin(_guide_phase) * 1.5
	arrow.scale = Vector2.ONE * 0.75 / camera.zoom
	if not inner.has_point(target):
		arrow.position = target.clamp(inner.position, inner.end)
		var direction := arrow.position.direction_to(target)
		arrow.rotation = direction.angle()
		arrow.position -= direction * (bob + 1.5) / camera.zoom
	elif _guide_idle >= 1.8 or (movement_hint.visible and _movement_hint_fade == null):
		arrow.position = (target - Vector2(0, (15.0 + bob) / camera.zoom.y)).clamp(inner.position, inner.end)
		arrow.rotation = PI * 0.5
	else:
		arrow.hide()
		return
	arrow.show()


func _waiting(on: bool) -> void:
	waiting_for_walnut = on


## Each time the crow comes down to the walnut it pecks it a short hop forwards, until it lies by the cat.
func _peck_along() -> void:
	while walnut.position.x < walnut_rest():
		_waiting(true)
		while absf(crow.position.x - walnut.position.x) > PECK_REACH or crow.position.y < GROUND - 30.0:
			await ticked
		_waiting(false)
		control = false
		if airborne:
			crow.position += PIVOT_STEP
			airborne = false
		perched = false
		crow.flip_h = false
		_bird("19_landing")
		await _move(crow, Vector2(walnut.position.x - 10, GROUND), 0.3, Tween.TRANS_SINE, Tween.EASE_OUT)
		_bird("09_pecking_walnut_on_tree")
		_nut("being_pecked")
		await _wait(0.4)
		_bird("01_perched_idle")
		control = true
		var to := minf(walnut.position.x + PECK_HOP, walnut_rest())
		cat_alert = to == walnut_rest()  # the cat wakes while it flies over her
		await _hop(Vector2(to, GROUND), 28.0 if cat_alert else 18.0, 0.8)
		_nut("bouncing_on_pavement")
		_puff(walnut.position)
		await walnut.animation_finished
		_nut("gradually_stopping")


## The rider stops, climbs off, looks around for whatever happened, climbs back on and rides away.
func _rider_wonders() -> void:
	if biker.is_playing() and not biker.sprite_frames.get_animation_loop(biker.animation):
		await biker.animation_finished
	while rider_busy:  # a consequence sheet (the pizza box) plays out first
		await biker.animation_finished
	_bike("22_getting_off_bicycle")
	await biker.animation_finished
	_bike("bike_parked")
	rider.position = biker.position + STAND
	rider.show()
	for i in 2:
		rider.play("37_confused")
		await rider.animation_finished
	rider.hide()
	_bike("26_getting_on_bicycle")
	await biker.animation_finished
	if &"peck_late_rider" in dominoes._later[&"crossroad"]:
		_bike("27_stationary_on_bicycle")  # he dawdles here; dominoes sends him late across the junction
		return
	_bike("21_resuming_cycling")
	await biker.animation_finished
	_bike("13_cycling_normal")
	ride_speed = RIDE_SPEED
	ride_to = RIGHT + 200.0  # past the camera limit


## After the bus, the rider crosses to the brick house on the corner, parks and walks up to the door with
## the pizza, seen from behind. Once the crow is near the door opens; after a moment he turns back to his
## bike and rides away as the door closes. Returns once the door has closed.
func _deliver_pizza() -> void:
	var house: Sprite2D = $Buildings/wc_house_brick_corner
	var step := house.position + DOOR + DOORSTEP
	var park := step.x - 30.0 - STAND.x  # bike x so he walks up and a little right to the door
	_bike("21_resuming_cycling")
	await biker.animation_finished
	_bike("13_cycling_normal")
	ride_speed = RIDE_SPEED
	ride_to = park
	while biker.position.x < park - 0.5:
		await ticked
	_bike("16_stopping_at_intersection")
	await biker.animation_finished
	_bike("22_getting_off_bicycle")
	await biker.animation_finished
	_bike("bike_parked")
	take_pizza_out()  # he takes the box out of the bag
	var kerb := biker.position + STAND
	rider.position = kerb
	rider.flip_h = false
	rider.offset = BACK_FEET
	rider.show()
	await _walk_rider(step, DOORSTEP_SCALE, "43_walking_away_back_view")
	rider.play("43_back_view_standing")
	if Roadmap.INTERACTIONS[&"doorbell"]:
		await interactions.doorbell()  # ROADMAP 2.6: Ring opens the door early; Leave or timeout, on time
	while not door_early and absf(crow.position.x - step.x) > PIZZA_SIGHT:
		await ticked
	if door_late:
		await _wait(2.5)  # ROADMAP 2.6 Leave: he waits on the cold step
	var door := Sprite2D.new()
	door.centered = false
	door.position = DOOR
	door.texture = DOOR_OPENING
	door.hframes = 32
	house.add_child(door)
	var swing := create_tween()
	swing.tween_property(door, "frame", 31, 32 / 20.0)
	await swing.finished
	await _wait(1.2)  # the pizza changes hands in the doorway
	_ride_off(kerb)
	door.texture = DOOR_CLOSING
	door.frame = 0
	swing = create_tween()
	swing.tween_property(door, "frame", 31, 32 / 20.0)
	swing.tween_callback(door.queue_free)  # its last frame is the house's own closed door
	await swing.finished


## Back down the steps to the bike, on again and away down the street.
func _ride_off(kerb: Vector2) -> void:
	rider.offset = FOOT_FEET
	rider.flip_h = true
	await _walk_rider(kerb, 0.65, "24_walking")
	rider.flip_h = false
	rider.hide()
	_bike("26_getting_on_bicycle")
	await biker.animation_finished
	_bike("21_resuming_cycling")
	await biker.animation_finished
	_bike("13_cycling_normal")
	ride_speed = RIDE_SPEED
	ride_to = RIGHT + 200.0  # past the camera limit


## Walks the rider on foot to `to`, shrinking or growing to `size` with the depth.
func _walk_rider(to: Vector2, size: float, sheet: String) -> void:
	rider.play(sheet)
	var seconds := rider.position.distance_to(to) / 22.0
	var walk := create_tween().set_parallel()
	walk.tween_property(rider, "position", to, seconds)
	walk.tween_property(rider, "scale", Vector2.ONE * size, seconds)
	await walk.finished


## A small dip of the rider, for a knock on the helmet or the bag.
func _bump(pixels: float) -> void:
	var dip := create_tween()
	dip.tween_property(biker, "offset:y", -75.0 + pixels, 0.05)
	dip.tween_property(biker, "offset:y", -75.0, 0.2).set_trans(Tween.TRANS_SINE)


## Throws the walnut along an arc, spinning, and leaves it at the ground point `to`.
func _hop(to: Vector2, height: float, seconds: float) -> void:
	var from := walnut.position + (walnut.offset - CENTRE) * walnut.scale  # same pixels, centre pivot
	var end := to + (BASE - CENTRE) * walnut.scale
	_nut("spinning_midair")
	var arc := create_tween()
	arc.tween_method(func(k: float): walnut.position = from.lerp(end, k) + Vector2(0, -height * 4.0 * k * (1.0 - k)), 0.0, 1.0, seconds)
	await arc.finished
	walnut.position = to


## The cat sleeps on the pavement at its spot. If the crow pecks the walnut along, she wakes while
## the last peck sends it over her, bats it on towards the road and curls up again. Then the cat
## choice opens.
func _cat_arrives(push: bool) -> void:
	if push:
		while not cat_alert:
			await ticked
		# wakes: a quick breath while curled, then stands and stretches, facing where it lands
		await _cat_pose(Vector2(1.08, 0.88), 0.2).finished
		await _cat_pose(Vector2.ONE, 0.1).finished
		await _cat_play("cat_wake", 12.0, false, false, CAT_WAKE_UP.x, CAT_WAKE_UP.y).finished  # gets up
		await _cat_pose(Vector2(1.15, 0.85), 0.2).finished
		await _cat_pose(Vector2.ONE, 0.15).finished
		while walnut.animation != "gradually_stopping":  # it has landed and bounced
			await ticked
		var reach := walnut.position.x - 14.0
		await _stroll(reach, cat_spot.y)
		_cat_play("cat_wake", 12.0, true, false, CAT_PLAY.x, CAT_PLAY.y)  # paws and bats at the walnut
		# one sniff, a crouch with a wiggle, and a pounce
		var sniff := create_tween().set_parallel()
		sniff.tween_property(cat, "position:x", reach + 2.0, 0.12).set_trans(Tween.TRANS_SINE)
		sniff.tween_property(cat, "rotation", 0.08, 0.12).set_trans(Tween.TRANS_SINE)
		sniff.chain().tween_property(cat, "position:x", reach, 0.12).set_trans(Tween.TRANS_SINE)
		sniff.tween_property(cat, "rotation", 0.0, 0.12).set_trans(Tween.TRANS_SINE)
		await sniff.finished
		await _cat_pose(Vector2(1.08, 0.82), 0.2).finished
		var wiggle := create_tween()
		for i in 2:
			wiggle.tween_property(cat, "rotation", -0.06, 0.06)
			wiggle.tween_property(cat, "rotation", 0.06, 0.06)
		wiggle.tween_property(cat, "rotation", 0.0, 0.04)
		await wiggle.finished
		var pounce := create_tween().set_parallel()
		pounce.tween_property(cat, "position:x", reach + 6.0, 0.1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		pounce.tween_property(cat, "rotation", 0.1, 0.1)
		_cat_pose(Vector2(1.12, 1.0), 0.1)
		await pounce.finished
		pushed.emit()
		var land := create_tween().set_parallel()
		land.tween_property(cat, "position:x", reach + 2.0, 0.25).set_trans(Tween.TRANS_SINE)
		land.tween_property(cat, "rotation", 0.0, 0.25)
		_cat_pose(Vector2.ONE, 0.25)
		await land.finished
		await _wait(0.5)  # watches it roll away
		# circles once and curls up again
		for i in 2:
			cat.flip_h = not cat.flip_h
			await _wait(0.15)
		await _cat_play("cat_wake", 12.0, false, false, CAT_BACK_TO_SLEEP.x, CAT_BACK_TO_SLEEP.y).finished
		_cat_play("cat_sleep", 6.0, true)
	_cat_event()


## Steps the cat through one of its sheets (a row of 64 px cells), or through frames `from`..`to` of
## it. A looping sheet never finishes; otherwise she holds the last frame, or the first when played backwards.
func _cat_play(sheet: String, fps: float, loop := false, backwards := false, from := 0, to := -1) -> Tween:
	if cat_anim:
		cat_anim.kill()
	cat.texture = load(ANIMALS + "cat/" + sheet + ".png")
	cat.hframes = cat.texture.get_width() / 64
	var last := cat.hframes - 1 if to < 0 else to
	var count := last - from + 1
	cat.frame = last if backwards else from
	cat_anim = create_tween()
	if loop:
		cat_anim.set_loops()
	cat_anim.tween_method(func(f: float):
		var i := mini(int(f), count - 1)
		cat.frame = last - i if backwards else from + i,
		0.0, float(count), count / fps)
	return cat_anim


## Squashes or stretches the cat by `k` with her paws kept on the pavement.
func _cat_pose(k: Vector2, seconds: float) -> Tween:
	var tween := create_tween()
	tween.tween_method(func(v: Vector2):
		cat.scale = CAT_SCALE * v
		cat.position.y = GROUND - CAT_FEET * CAT_SCALE * v.y,
		cat.scale / CAT_SCALE, k, seconds).set_trans(Tween.TRANS_SINE)
	return tween


func _stroll(x: float, y: float) -> void:
	var steps := create_tween().set_loops()
	steps.tween_property(cat, "offset:y", -1.0, 0.15)
	steps.tween_property(cat, "offset:y", 0.0, 0.15)
	await _move(cat, Vector2(x, y), absf(x - cat.position.x) / CAT_SPEED)
	steps.kill()
	cat.offset.y = 0.0


## Where the last peck lands the walnut: just past the sleeping cat, so she bats it on towards the road.
func walnut_rest() -> float:
	return cat_spot.x + 16.0


## Puts the crow down on the pavement at `x`, facing right.
func _land(x: float, key := "19_landing", seconds := 0.3, y := GROUND) -> void:
	control = false
	if airborne:
		crow.position += PIVOT_STEP
		airborne = false
	perched = false
	crow.flip_h = false
	_bird(key)
	await _move(crow, Vector2(x, y), seconds, Tween.TRANS_SINE, Tween.EASE_OUT)


## The walnut rests against the balloon cart. When the crow comes down to it the choice to tug a
## balloon free opens; either way the crow then pecks the walnut on towards the crossroad.
func _balloon_event() -> void:
	var cart: Sprite2D = $Props/BalloonCart
	_waiting(true)
	while true:
		var outlined := _near_cart() and errands.carrying == null
		cart.material.set_shader_parameter("active", outlined)
		if _interact_pressed(outlined):
			break
		await ticked
	_waiting(false)
	if await _offer(cart, "Pull") == 1:
		await _tug_balloon()
	await _land(walnut.position.x - 10)
	_bird("09_pecking_walnut_on_tree")
	_nut("being_pecked")
	await _wait(0.4)
	_bird("01_perched_idle")
	control = true
	await _hop(Vector2(walnut.position.x + 40, GROUND), 14.0, 0.5)
	_nut("rolling_right")
	await _move(walnut, Vector2(CURB_X, GROUND), (CURB_X - walnut.position.x) / 80.0)
	_nut("gradually_stopping")


## The crow pulls one balloon off the cart. It drifts back up the street and the dog runs after it.
func _tug_balloon() -> void:
	var cart: Sprite2D = $Props/BalloonCart
	var balloon: Sprite2D = $Props/Balloon
	var dog: AnimatedSprite2D = $Props/Dog
	await _land(CART_STOP - 10)  # beside the cart; on the Leave path the walnut is still on the bag
	_bird("24_interacting_with_balloons")
	await _until_frame(crow, 10)
	balloon.position = cart.position + Vector2(52, 14)  # pulled out of the cart's bunch
	balloon.show()
	Audio.sfx(&"balloon_squeak")
	var wobble := create_tween()
	wobble.tween_property(cart, "rotation", -0.04, 0.08)
	wobble.tween_property(cart, "rotation", 0.03, 0.1)
	wobble.tween_property(cart, "rotation", 0.0, 0.1)
	var drift := create_tween().set_parallel()
	drift.tween_property(balloon, "position", balloon.position + Vector2(-320, -160), 7.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	drift.tween_method(func(t: float): balloon.rotation = sin(t * 5.0) * 0.2, 0.0, 7.0, 7.0)
	drift.chain().tween_callback(balloon.hide)
	# the dog looks up at it, hops once and trots after it, unless it is hiding from the cat
	if dominoes.dog_hiding:
		await _wait(0.8)
		if crow.is_playing():
			await crow.animation_finished
		return
	await _wait(0.3)
	dog.flip_h = balloon.position.x < dog.position.x
	dog.play("look")
	Audio.sfx(&"dog_bark")
	await _wait(0.5)
	dog.play("jump")  # leaps up at it, then runs after it
	await _wait(0.5)
	_chase_balloon(dog, balloon)
	if crow.is_playing():
		await crow.animation_finished


## The dog stays under the drifting balloon, always facing it, then trots off the way it floated.
func _chase_balloon(dog: AnimatedSprite2D, balloon: Sprite2D) -> void:
	var heading := -1.0
	var jumping := false
	while balloon.visible:
		var gap := balloon.position.x - dog.position.x
		if absf(gap) > 1.0:
			heading = signf(gap)
			dog.position.x += heading * minf(absf(gap), DOG_SPEED * get_process_delta_time())
		dog.flip_h = heading < 0.0
		# right under it it jumps up at the string; the gap to switch back is wider so the two sheets do not flicker
		jumping = absf(gap) < (24.0 if jumping else 6.0)
		dog.play("jump" if jumping else "run")
		await ticked
	dog.flip_h = heading < 0.0
	dog.play("run")
	await _move(dog, dog.position + Vector2(heading * 200.0, 0), 200.0 / DOG_SPEED)
	dog.hide()


## The walnut waits at the end of the pavement. Once the crow is near it rolls on into the bus lane.
func _to_crossroad() -> void:
	_waiting(true)
	while absf(crow.position.x - walnut.position.x) > CROSS_SIGHT:
		await ticked
	_waiting(false)
	_nut("rolling_right")
	await _move(walnut, Vector2(LANE_X, GROUND), (LANE_X - walnut.position.x) / 50.0, Tween.TRANS_SINE, Tween.EASE_OUT)
	_nut("gradually_stopping")


## Left alone, the rider carries the walnut to the crossroad. He waits short of it until the crow is
## close, the light turns amber, he hurries to make it, the light turns red and he stops so hard the
## back wheel lifts and the walnut flies off the bag into the bus lane.
func _run_the_light() -> void:
	_balloon_pass()
	var stopped := false
	while biker.position.x < APPROACH_X - 0.5 or absf(crow.position.x - biker.position.x) > LIGHT_SIGHT or ring.is_open() or tugging:
		if biker.position.x >= APPROACH_X - 0.5 and not stopped:
			stopped = true
			_waiting(true)
			_bike("16_stopping_at_intersection")
		elif stopped and not biker.is_playing():
			_bike("27_stationary_on_bicycle")
		await ticked
	_waiting(false)
	light_started = true
	if stopped:
		_bike("21_resuming_cycling")
		await _wait(0.3)
	_bike("13_cycling_normal")
	ride_speed = RIDE_SPEED
	ride_to = STOPPIE_X
	while biker.position.x < STOPPIE_X - 40.0:
		await ticked
	while biker.position.x < STOPPIE_X - 0.5:
		await ticked
	await _stoppie()


## The rider brakes so hard the bike tips onto its front wheel; the walnut flies on into the bus lane.
func _stoppie() -> void:
	at_light = true
	ride_speed = 0.0  # holds him while the bike tips around its front tyre
	_in_bag(false)
	riding = false
	_bike("17_braking_suddenly_RAW")
	Audio.sfx(&"bike_brake")
	var base := biker.position
	var pivot := base + FRONT_WHEEL
	var tip := func(angle: float):
		biker.rotation = angle
		biker.position = pivot + (base - pivot).rotated(angle)
	var tilt := create_tween()
	tilt.tween_method(tip, 0.0, 0.35, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tilt.tween_interval(0.12)
	tilt.tween_method(tip, 0.35, 0.0, 0.22).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	await _hop(Vector2(LANE_X, GROUND), 30.0, 0.7)
	_nut("bouncing_on_pavement")
	_puff(walnut.position)
	if tilt.is_running():
		await tilt.finished
	biker.rotation = 0.0
	biker.position = base
	ride_to = base.x
	ride_speed = RIDE_SPEED
	_bike("27_stationary_on_bicycle")
	await walnut.animation_finished
	_nut("gradually_stopping")


## While the rider carries the walnut past the balloon cart, the crow can still tug a balloon free.
func _balloon_pass() -> void:
	var cart: Sprite2D = $Props/BalloonCart
	while not light_started:
		var outlined := _near_cart() and errands.carrying == null
		cart.material.set_shader_parameter("active", outlined)
		if _interact_pressed(outlined):
			tugging = true
			if await _offer(cart, "Pull") == 1:
				await _tug_balloon()
			control = true
			tugging = false
			break
		await ticked
	cart.material.set_shader_parameter("active", false)


## A bus comes down the cross street straight at the camera, over the walnut. False when it hits the crow.
func _bus_pass() -> bool:
	_guide_crossing = true
	# the rider is clear of the junction, or stopped at the crossing out of the bus's way
	while not at_light and biker.position.x > CURB_X - 400.0 and biker.position.x < SEWER.x + 60.0:
		await ticked
	_waiting(true)
	if not at_light:  # a beat before the bus, so it can be heard coming
		await _wait(0.8)
	await dominoes.at_crossroad()
	await fire_chain.before_bus()  # the woken cat brings the garland cable down first
	bus.show()
	Audio.sfx(&"bus_horn")  # the hazard is heard before it is over the rise
	Audio.loop(&"bus_engine", true)
	var depth := BUS_FAR
	var flicked := false
	var braked := false
	var snapped := false
	bus_k = 1.0
	while depth > BUS_GONE:
		depth -= BUS_SPEED * dominoes.bus_mult * bus_k * get_process_delta_time()
		if dominoes.bus_stops_for_dog and not braked and depth < 1.7:
			braked = true
			_brake_for_dog()
		if dominoes.bus_skids and depth < 1.5 and not snapped:
			snapped = true
			_snap_power_line()
		var ahead := HORIZON + BUS_F / depth  # its tyres on a flat road
		var size := BUS_GROW * (ahead - HORIZON)
		# behind the rise its tyres are below the brow; only what rises above the brow is drawn
		var foot := ahead if ahead >= CREST else CREST + (CREST - ahead) * CREST_DIP
		var shown := 72.0 if ahead >= CREST else clampf((CREST - foot) / size + 70.0, 0.0, 72.0)
		bus.region_rect = Rect2(bus_frame * 64, 0, 64, shown)
		for lamp: Sprite2D in bus.get_children():
			lamp.visible = shown > 52.0  # headlight rows
		bus.scale = Vector2.ONE * size
		bus.position = Vector2(VANISH_X - BUS_DRIFT * (ahead - HORIZON), foot)
		if dominoes.bus_skids and depth < 2.2:  # it slides on the ice: bus_skid, tilted 5 then 8 degrees
			var slide := clampf((2.2 - depth) / 1.5, 0.0, 1.0)
			if bus.texture != BUS_SKID:
				bus.texture = BUS_SKID
			var sway := sin(depth * 5.0)
			bus_frame = 0 if slide < 0.5 else 1
			bus.flip_h = sway < 0.0
			bus.position.x += slide * 14.0 * sway
		if dominoes.bus_slide > 0.0 and depth < 2.4:  # ROADMAP 2.4 / meet_ice_spin: it slides on the ice
			bus.position.x += dominoes.bus_slide * sin(depth * 4.0) * clampf((2.4 - depth) / 1.2, 0.0, 1.0)
		Audio.volume(&"bus_engine", clampf(1.5 / depth, 0.15, 1.0))  # swells as it comes closer
		bus.z_index = 9 if foot > GROUND + 2.0 else 0  # in front of the crow and the street lamps (8) once past its line
		camera.offset = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * clampf((foot - 190.0) / 40.0, 0.0, 2.0) * dominoes.bus_shake
		# only once it is over the brow: below it the bus is not drawn yet but its foot can still pass the crow's line
		if ahead >= CREST and foot > GROUND - 4.0 and foot < GROUND + 24.0:
			var body := Rect2(bus.position + Vector2(-30, -68) * bus.scale, Vector2(60, 68) * bus.scale)
			if body.has_point(_crow_centre()):
				camera.offset = Vector2.ZERO
				await _crash()
				return false
			if not flicked and not walnut_flicked:
				flicked = true
				_flick()
		await ticked
	bus.hide()
	_guide_crossing = false
	bus.rotation = 0.0
	bus.flip_h = false
	bus.texture = BUS_BRAKE
	bus_frame = 0
	Audio.loop(&"bus_engine", false)
	camera.offset = Vector2.ZERO
	fire_chain.bus_gone()
	return true


## Miracle: the bus brakes hard for the dog chasing its balloon across the road; the dog bats the
## walnut on into the grate, and the bus pulls away again.
func _brake_for_dog() -> void:
	var brake := create_tween()
	brake.tween_property(self, "bus_k", 0.03, 0.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	brake.parallel().tween_property(self, "bus_frame", 2, 0.3)  # bus_brake: the nose dips, the headlights flare
	Audio.sfx(&"bike_brake")  # PLACEHOLDER bus brakes
	await brake.finished
	Audio.sfx(&"bus_horn")
	var dog: AnimatedSprite2D = $Props/Dog
	dog.show()
	dog.modulate = Color.WHITE
	dog.z_index = 6
	# one side-view run along the whole street, in front of the bus; its paws kick the walnut on as it passes
	var half := 250.0  # half the view, as dominoes._camera_left
	var mid := camera.get_screen_center_position().x
	dog.position = Vector2(mid - half - 40.0, GROUND + 2.0)
	dog.flip_h = false
	dog.play("run")
	var run := create_tween()
	run.tween_property(dog, "position:x", mid + half + 40.0, (2.0 * half + 80.0) / DOG_RUN)
	while run.is_running():
		if dog.position.x >= walnut.position.x - 6.0 and not walnut_flicked and not sunk:
			walnut_flicked = true
			_flick()
		await ticked
	dog.hide()
	bus_frame = 0
	var go := create_tween()
	go.tween_property(self, "bus_k", 1.0, 0.8).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)


## Apocalypse: the skidding bus clips the corner light pole and the overhead power line snaps in sparks.
## The cable snaps at the pole and whips down (cable_snap); its cut end fizzes on the pavement (cable_spark_end).
## The wire between the corner pole and the next one tears and lands in front of the brick house
## (fire_chain.snap_service_wire); with the fallen garland cable it sets the house alight.
func _snap_power_line() -> void:
	fire_chain.snap_service_wire()
	await _wait(0.6)
	fire_chain.line_down()


## ROADMAP 4.4: a fizzing cable end the crow must not touch. Crackles while it is live.
func live_cable(end: Sprite2D) -> void:
	var area := Rect2(to_local(end.global_position) - Vector2(7, 7), Vector2(14, 14))
	if clear_of_route(area):
		add_hazard(area, func(): return true, _end_zap, end)


## A hazard knocks the crow down for a moment: it tumbles to the pavement and shakes it off.
func stun() -> void:
	var had := control  # during a scripted move (a tug, a peck, a choice) the script hands control back, not the stun
	control = false
	_land(crow.position.x, "31_cartoon_collision_reaction", 0.3)
	Audio.sfx(&"crash_boing")
	await _wait(1.2)
	_bird("01_perched_idle")
	if had:
		control = true


## The bus's draught sends the walnut spinning to the far curb, where it drops through the grate.
func _flick() -> void:
	_waiting(false)
	await _hop(Vector2(SEWER.x - 24, SEWER.y), 26.0, 0.6)  # down off the kerb onto the road
	_nut("fast_rolling")
	await _move(walnut, Vector2(SEWER.x - 8, SEWER.y), 0.3)
	_nut("falling_through_sewer_grate")
	_move(walnut, SEWER + Vector2(0, 5), 0.6)
	await _until_frame(walnut, 11)
	var sink := create_tween().set_parallel()
	sink.tween_property(walnut, "position:y", SEWER.y + 9, 0.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	sink.tween_property(walnut, "modulate:a", 0.0, 0.45)
	await sink.finished
	sunk = true


func _crow_centre() -> Vector2:
	return crow.position - (Vector2.ZERO if airborne else PIVOT_STEP)


## Premature ending: the crow hits the camera, the frame tears apart and the run restarts.
## ROADMAP 1.5: each ending passes its own pose and sound; the defaults are the bus collision.
## With `toward_camera` false the crow plays its pose where it is (a 0.6 s beat) before the tear.
func _crash(pose := "31_cartoon_collision_reaction", sound := &"crash_boing", toward_camera := true) -> void:
	control = false
	crow.z_index = 10
	crow.flip_h = false
	_bird(pose, MID)
	Audio.loop(&"bus_engine", false)
	Audio.sfx(sound)
	if toward_camera:
		var tween := create_tween().set_parallel()
		tween.tween_property(crow, "position", camera.get_screen_center_position(), 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tween.tween_property(crow, "scale", Vector2.ONE * 5.0, 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		await tween.finished
		crow.hide()  # it is the splat on the cracked screen now
		shatter.get_parent().get_node("Splat").show()
		shatter.hide()
		shatter.get_parent().show()
		await _wait(0.9)
		shatter.show()  # the glass tears the splat away with the frame
	else:
		await _wait(0.6)
	await _tear()


## ROADMAP 1.5: the crow survives but the walnut is gone. It looks around, then the frame tears.
func _lose_walnut() -> void:
	control = false
	crow.flip_h = false
	_bird("34_final_scene_looking_around_bare", MID if airborne else FEET)
	await crow.animation_finished
	await _tear()


## The shared end of every premature ending: feathers scatter across the torn frame and the run restarts.
## A hit toward the camera has already shown the crow splatted on the cracked screen.
func _tear() -> void:
	shatter.get_parent().show()
	Audio.sfx(&"crow_flap")
	var tear := create_tween()
	tear.tween_method(func(v: float): shatter.material.set_shader_parameter("progress", v), 0.0, 1.0, 1.2)
	await tear.finished
	get_tree().set_meta(&"fade_after_crash", true)
	get_tree().reload_current_scene()


# ---------------------------------------------------------------- ROADMAP 4: hazards and premature endings

## Each hazard: {"rect": Rect2 in the street's own pixels (like crow.position), or "node": a CanvasItem whose rect is used,
## "active": Callable -> bool, "hit": Callable that plays the ending}. Checked each frame in _steer().
var hazards: Array[Dictionary] = []
var _hit := false  # one ending per run


## `alive`: a node the hazard lasts as long as (a node `area` always does). Once it is freed the hazard
## is dropped before `active` runs, since a lambda that captured it would error every frame.
func add_hazard(area: Variant, active: Callable, hit: Callable, alive: Node = null) -> void:
	var hazard := {"active": active, "hit": hit}
	hazard["node" if area is CanvasItem else "rect"] = area
	if area is CanvasItem or alive:
		hazard["alive"] = area if area is CanvasItem else alive
	hazards.append(hazard)


func _check_hazards() -> void:
	if _hit:
		return
	hazards = hazards.filter(func(h: Dictionary) -> bool: return not h.has("alive") or is_instance_valid(h.alive))
	var at := _crow_centre()
	for hazard in hazards:
		if not hazard.active.call():
			continue
		var area: Rect2 = hazard.rect if hazard.has("rect") else _world_rect(hazard.node)
		if area.has_point(at):
			_hit = true
			print("HAZARD ", hazard.hit.get_method(), " at ", at, " in ", area)
			hazard.hit.call()
			return


## True when `area` (grown by SAFE_MARGIN) keeps clear of every spot the crow has to reach: the pigeon's
## perches, the final roof and the sewer grate. A lethal hazard there could not be avoided.
const SAFE_MARGIN := 40.0


func clear_of_route(area: Rect2) -> bool:
	var grown := area.grow(SAFE_MARGIN)
	for spot: Vector2 in pigeon_perches + [SEWER]:
		if grown.has_point(spot + Vector2(0, -6)):
			return false
	return true


## `node`'s rect in the street's pixels, wherever it sits in the tree (the crow's coordinates).
func _world_rect(node: CanvasItem) -> Rect2:
	if node is Sprite2D:
		var rect: Rect2 = node.get_rect()
		return Rect2(to_local(node.to_global(rect.position)), rect.size * node.global_scale / global_scale)
	return Rect2(to_local(node.global_position), Vector2.ONE)


## ROADMAP 4.2 obstacle collision ("Option C"): lamp posts and shop signs are solid. List their hit
## rects here and register each with add_hazard(rect, func(): return true, _end_obstacle).
const OBSTACLES: Array[Rect2] = []
const CRASH_SPEED := SPEED * 1.5  # px/s: only a hit faster than normal flight is the ending; a flying bump stuns


## Fast hit: crash. Slow hit: stun() and carry on. Measure speed from the crow's last positions.
func _end_obstacle() -> void:
	if crow_speed > CRASH_SPEED:
		await _crash("31_cartoon_collision_reaction", &"crash_boing", false)
		return
	await stun()
	await _wait(0.8)
	_hit = false  # a bump, not an ending: the posts stay solid


## The street lamp posts, below their heads, are solid (ROADMAP 4.2).
func _register_obstacles() -> void:
	for lamp in dominoes._lamps(0.0):
		var r := _world_rect(lamp)
		var post := Rect2(r.position.x + r.size.x * LAMP_POST_X - 2.0, r.position.y + r.size.y * 0.5, 4.0, r.size.y * 0.45)
		add_hazard(post, func(): return airborne, _end_obstacle)


const LAMP_POST_X := 0.49  # the post's x as a share of street_lamp.png's width
var door_early := false   # ROADMAP 2.6 Ring: the door opens without waiting for the crow
var door_late := false    # ROADMAP 2.6 Leave: the rider waits on the cold step first
var crow_speed := 0.0      # px/s over the last frame, for the obstacle speed check
var _last_crow := Vector2.ZERO


## ROADMAP 4.4 live cable. Active after Wake (bus skid), Leave cart (balloon short) or Peck box.
## Telegraph: the fizzing cable_spark_end and a crackle loop. Needs the 43_zapped crow sheet.
func _end_zap() -> void:
	dominoes._anim_prop("cable_zap_flash", _crow_centre(), 0.6, 11.0)
	await _crash("43_zapped", &"crash_boing", false)  # TODO zap sound


## ROADMAP 4.5 anomaly orb. Active after Startle + Wake, or Apocalypse >= 18 by the chase.
## Telegraph: a hum and a purple pulse. The crow warps (shader) before the tear.
func _end_anomaly() -> void:
	await _crash("33_reacting_to_surreal_anomaly", &"crash_boing", false)  # TODO warp shader, anomaly_hum


## ROADMAP 4.6 bunting tangle. Active with the festival roofs (Pull, coin not stolen).
## Telegraph: bunting strung between two roofs. The walnut drops away.
func _end_tangle() -> void:
	await _crash("32_tangled_in_decorations", &"crash_boing", false)  # TODO drop the walnut


## ROADMAP 4.7 cat ambush. Active after Wake. Telegraph: the glowing cat crouched on a chase roof,
## a tail flick and a meow. The swipe (cat_swipe) sends the crow off without the walnut.
func _end_cat_ambush() -> void:
	dominoes._anim_prop("cat_swipe", _crow_centre(), 0.6, 12.0)
	_bird("30_surprised_reaction", MID if airborne else FEET)
	await _lose_walnut()


## ROADMAP 4.8 snowball hit. Active after the boy's Drop or Leave. Telegraph: kids winding up, a whoosh.
func _end_snowball() -> void:
	dominoes._anim_prop("snowball_splat", _crow_centre(), 0.8, 12.0)
	await _crash("31_cartoon_collision_reaction", &"crash_boing", false)  # TODO thud


## ROADMAP 4.3 lost walnut. Decoys come from Snatch, Peck feeder or Peck bag; only the thief sparkles.
const LOSE_DISTANCE := 300.0  # px behind the thief
const LOSE_SECONDS := 4.0     # for this long, and the pigeon escapes off screen
var decoys: Array[Sprite2D] = []
var _behind := 0.0


## Adds `count` extra pigeons (pigeon_fly, pigeon_perched_idle) that hop between perches near the thief.
func add_decoys(count: int) -> void:
	_decoy_count = mini(_decoy_count + count, 8)


var _decoy_count := 0


## Spawns the decoys around the thief as the chase starts.
func _spawn_decoys() -> void:
	for i in _decoy_count:
		var bird := Sprite2D.new()
		bird.centered = false
		bird.offset = PIGEON_FEET
		bird.scale = Vector2.ONE * PIGEON_SCALE
		bird.position = pigeon.position + Vector2(randf_range(-80, 80), randf_range(-60, -20))
		$Props.add_child(bird)
		dominoes._sheet(bird, "pigeon_perched_idle", 6.0)
		decoys.append(bird)


## Each decoy flaps to a spot near the thief's new perch, so the real one is easy to lose among them.
func _scatter_decoys(perch: Vector2) -> void:
	for bird in decoys:
		var to := perch + Vector2(randf_range(-70, 70), randf_range(-30, 30))
		bird.flip_h = to.x < bird.position.x
		dominoes._sheet(bird, "pigeon_fly", 12.0)
		var fly := bird.create_tween()
		fly.tween_interval(randf_range(0.0, 0.4))
		fly.tween_property(bird, "position", to, randf_range(0.7, 1.1)).set_trans(Tween.TRANS_SINE)
		fly.tween_callback(func(): dominoes._sheet(bird, "pigeon_perched_idle", 6.0))


## True once the crow has been too far behind the thief for too long. Call it every tick of the chase.
func _walnut_lost(delta: float) -> bool:
	if decoys.is_empty():
		return false
	var far := _crow_centre().distance_to(pigeon.position) > maxf(LOSE_DISTANCE, _lose_gap)
	_behind = _behind + delta if far else 0.0
	return _behind >= LOSE_SECONDS


var _lose_gap := 0.0  # the thief's last hop plus some slack: the crow is not behind just because it hopped


func _lose_reset(from: Vector2, to: Vector2) -> void:
	_behind = 0.0
	_lose_gap = from.distance_to(to) + 120.0


## ROADMAP 1.3: the one rule for which outlined target an E press goes to. `candidates` is
## [{"kind": StringName from TARGET_ORDER, "distance": float, ...}] for every target in reach.
## The nearest wins; a tie goes to the more story-critical kind.
const TARGET_ORDER: Array[StringName] = [&"bag", &"cat", &"cart", &"villager", &"prop"]
const TIE := 4.0  # px: closer than this counts as a tie


func pick_target(candidates: Array) -> Dictionary:
	var best := {}
	for c: Dictionary in candidates:
		if best.is_empty():
			best = c
		elif c.distance < best.distance - TIE:
			best = c
		elif absf(c.distance - best.distance) <= TIE and TARGET_ORDER.find(c.kind) < TARGET_ORDER.find(best.kind):
			best = c
	return best


func _fade_in_after_crash() -> void:
	get_tree().remove_meta(&"fade_after_crash")
	var layer := shatter.get_parent() as CanvasLayer
	shatter.material.set_shader_parameter("progress", 0.0)
	shatter.material.set_shader_parameter("reset_cover", 1.0)
	layer.show()
	var fade := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	fade.tween_method(func(a: float): shatter.material.set_shader_parameter("reset_cover", a), 1.0, 0.0, 0.42)
	fade.tween_callback(layer.hide)


## Optional interaction: wake the sleeping cat, or leave it.
func _cat_event() -> void:
	var stirred := false
	while true:
		var distance := absf(_crow_centre().x - cat.position.x)
		var outlined := distance < CAT_REACH and not _near_cart() and errands.carrying == null  # one target per E: the cart wins where they meet
		if _interact_pressed(outlined):
			break
		if outlined and not stirred:  # she half wakes as the crow comes near, then dozes off again
			stirred = true
			_cat_play("cat_wake", 16.0).finished.connect(_cat_play.bind("cat_sleep", 6.0, true))
		cat.material.set_shader_parameter("active", outlined)
		await ticked
	if await _offer(cat, "Wake") == 1:
		await _disturb_cat()
	control = true


func _disturb_cat() -> void:
	if airborne:
		crow.position += PIVOT_STEP
		airborne = false
	perched = false
	crow.flip_h = false
	_bird("19_landing")
	await _move(crow, Vector2(cat.position.x - 14, GROUND), 0.5, Tween.TRANS_SINE, Tween.EASE_OUT)
	_bird("23_disturbing_cat")
	await crow.animation_finished
	Audio.sfx(&"cat_meow")
	await _cat_play("cat_lie_down", 16.0, false, true).finished  # jumps up
	dominoes.cat_small(cat)  # and bolts (cat_bolt)
	await _move(cat, Vector2(cat.position.x + 26.0, cat.position.y), 0.4)
	_puff(cat.position + Vector2(-6, 4))
	dominoes.cat_flees(cat)  # on down the street, up the alley ladder to the cafe balcony


func _story() -> void:
	# 1. wait on the tree; send in the rider once the opening starts
	var fall := 0.8
	var detach: float = 8.0 / walnut.sprite_frames.get_animation_speed("detaching")
	var meet := BRANCH.x - HEAD.x
	walnut.position = BRANCH
	crow.position = PERCH
	_nut("shaking_on_branch")
	rest_walnut_on_branch()
	_bird("01_perched_idle")
	if wait_for_start:
		await started
	in_intro = true
	var dial_hint: Label = ring.hud.intro_hint
	dial_hint.show()
	var intro_delay := (0.6 if wait_for_start else 2.0) * INTRO_PACE
	var intro := intro_delay + (1.0 + 0.5 + 0.6 + 0.3) * INTRO_PACE
	ride_speed = RIDE_SPEED
	fall *= INTRO_PACE
	detach *= INTRO_PACE
	crow.speed_scale = 1.0 / INTRO_PACE
	walnut.speed_scale = 1.0 / INTRO_PACE
	biker.position = Vector2(meet - 360.0 * INTRO_PACE - ride_speed * intro, RIDE_Y)  # room for three pecks
	_bike("13_cycling_normal")
	ride_to = meet
	await _wait(intro_delay)
	_bird("06_looking_down")
	await crow.animation_finished
	# 2. the crow pecks at the walnut over and over; the peck that knocks it loose drops it onto the
	# rider passing underneath. A level peck: the walnut hangs at beak height, not below the branch.
	var peck := "22_pecking_delivery_bag"
	var fps: float = crow.sprite_frames.get_animation_speed(peck) * crow.speed_scale
	var cycle: float = crow.sprite_frames.get_frame_count(peck) / fps
	var strike: float = PECK_HIT / fps
	var last_peck := meet - ride_speed * (strike + detach + fall)  # rider x when the final peck starts
	var lead := maxf(0.0, (last_peck - biker.position.x) / ride_speed)
	await _wait(fmod(lead, cycle))  # holds the look down, so the pecks run back to back into the last one
	for i in int(lead / cycle):
		_bird(peck, FEET, false)
		await _until_frame(crow, PECK_HIT)
		Audio.sfx(&"walnut_tick")  # a soft tick for the repeated pecks; the knock-loose peck keeps the full one
		_knock_walnut()  # one swing covers both strikes of the peck
		await crow.animation_finished
	while biker.position.x < last_peck:
		await ticked
	_bird(peck)
	await _until_frame(crow, PECK_HIT)  # the walnut is at rest here, and detaching starts upright
	if walnut.animation_looped.is_connected(rest_walnut_on_branch):
		walnut.animation_looped.disconnect(rest_walnut_on_branch)
	_nut("detaching")
	await _until_frame(walnut, 8)
	walnut.position = BRANCH + Vector2(-1.5, 14) * walnut.scale
	_nut("falling")
	await _move(walnut, Vector2(BRANCH.x, RIDE_Y + HEAD.y), fall, Tween.TRANS_QUAD, Tween.EASE_IN)

	# 3. the walnut knocks him off his bike and lands on his bag as he hits the snow. He picks himself
	#    up, rubs his helmet, lifts the bike, climbs back on and pedals off slowly with the walnut on the bag.
	ride_speed = 0.0
	ride_to = biker.position.x
	nut_at = HEAD
	riding = true
	biker.speed_scale = CRASH_PACE / INTRO_PACE
	_bike("41_hit_by_walnut_crash")
	biker.frame = CRASH_HIT
	_bird("30_surprised_reaction")
	_puff(walnut.position)
	_nut("spinning_midair")
	var crash_fps: float = biker.sprite_frames.get_animation_speed("41_hit_by_walnut_crash") * biker.speed_scale
	var lying: Array = bag["41_hit_by_walnut_crash"][CRASH_DOWN]
	var lying_top: Vector2 = (Vector2(lying[0], lying[1]) + CRASH_OFFSET) * biker.scale
	var arc := create_tween()
	arc.tween_method(func(k: float): nut_at = HEAD.lerp(lying_top, k) + Vector2(0, -40.0 * 4.0 * k * (1.0 - k)), 0.0, 1.0, (CRASH_DOWN - CRASH_HIT) / crash_fps)
	await arc.finished
	_in_bag(true)  # it drops in
	_nut("bounce_on_delivery_bag")
	await biker.animation_finished
	_nut("sitting_on_delivery_bag")
	for sheet in ["44_getting_up_after_crash", "45_lifting_bike_back_up", "26_getting_on_bicycle"]:
		_bike(sheet)
		await biker.animation_finished
	_nut("wobbling_on_bicycle")
	bag_seen = true  # pedalling again: the bag shows what is in it
	_bike("21_resuming_cycling")
	await biker.animation_finished
	biker.speed_scale = 1.0  # pedals at his one speed, as he rode in
	ride_to = APPROACH_X
	ride_speed = RIDE_SPEED
	_bike("13_cycling_normal")
	await _wait(BAG_FOLLOW_SECONDS)
	await _pan_to_crow()
	in_intro = false
	if Engine.time_scale != 1.0:
		_skip_intro(false)
	crow.speed_scale = 1.0
	walnut.speed_scale = 1.0
	biker.speed_scale = 1.0
	dial_hint.hide()
	movement_hint.show()
	control = true
	interactions.start()  # ROADMAP 2: the new street interactions, each off until its switch is on
	if Roadmap.HAZARDS:
		_register_obstacles()

	# 4. go for the bag: he jolts forward until the third peck, then brakes; the walnut rolls to a stop,
	#    the cat nudges it on, it rests against the balloon cart and is pecked on to the crossroad.
	#    Or leave it: he carries it to the crossroad, stops hard at the crossing and it flies into the bus lane.
	if await _bag_event():
		await _peck_bag()
		_cat_arrives(true)
		await _peck_along()
		await pushed
		_nut("being_pushed")
		await _move(walnut, walnut.position + Vector2(6, 0), 0.9, Tween.TRANS_QUAD, Tween.EASE_IN)
		_nut("rolling_right")
		await _move(walnut, ROAD, (ROAD.x - walnut.position.x) / 70.0)

		# 5. the walnut rolls on down the street and comes to rest against the balloon cart's wheel
		_nut("rolling_right")
		await _move(walnut, Vector2(CART_STOP, GROUND), (CART_STOP - walnut.position.x) / 75.0)
		_nut("gradually_stopping")
		await _balloon_event()
		await _to_crossroad()
	else:
		await _run_the_light()

	# 6. the crossroad: a bus comes down the cross street over the walnut in its lane
	if not await _bus_pass():
		return
	if at_light:
		if fire_chain.cable_down:
			await fire_chain.rider_watches()  # the house he is bringing the pizza to is on fire: he sinks onto the kerb
		else:
			await _deliver_pizza()  # the light is green again; he crosses to the brick house on the corner with the pizza
	while not sunk:
		await ticked

	# 7. the crow lands on the grate and peers in; the camera sinks into the dark and a beam finds the walnut
	await fire_chain.before_grate()  # with the corner house burning, the fire engine comes first
	var grate: Sprite2D = $Ground/Grate
	_guide_grate = true
	grate.material.set_shader_parameter("active", true)
	while absf(crow.position.x - SEWER.x) > 30.0 or crow.position.y < GROUND - 40.0:
		await ticked
	_guide_grate = false
	grate.material.set_shader_parameter("active", false)
	fire_chain.close_hydrant()
	await _land(SEWER.x - 10, "25_landing_on_sewer_grate", 0.6, SEWER.y + 6.0)
	if crow.is_playing():
		await crow.animation_finished
	_bird("26_looking_into_sewer_grate")
	await crow.animation_finished
	walnut.position = UNDER
	walnut.modulate = Color.BLACK
	_nut("resting_underground")
	camera.limit_bottom = 560
	var down := create_tween()
	down.tween_property(camera, "position:y", UNDER.y - 75.0, 2.0).set_trans(Tween.TRANS_SINE)
	city_lights.sewer(true, 2.0)
	await down.finished
	await _wait(0.4)  # nothing but dark
	var light := create_tween().set_parallel()
	light.tween_property($Sewer/Beam, "modulate:a", 1.0, 1.5)
	light.tween_property($Sewer/Ledge, "modulate", Color(0.75, 0.72, 0.8), 1.5)
	light.tween_property($Sewer/Clown, "modulate", Color(0.75, 0.72, 0.8), 1.5)  # stays a silhouette until the beam
	light.tween_property(walnut, "modulate", Color.WHITE, 1.5)
	city_lights.beam(true, 1.5)
	await light.finished
	await _wait(0.4)
	if Roadmap.MOUSE:
		await mouse_sequence.play()  # ROADMAP 6: the mouse takes the walnut through the sewer

	# 8. a pigeon drops through the grate, steals the walnut and flies it up over the rooftops
	await _pigeon_steals()
	if not await _chase_pigeon():
		return  # the walnut was lost (ROADMAP 4.3)
	await _rooftop()


func _make_pigeon() -> void:
	pigeon = Sprite2D.new()
	pigeon.name = "Pigeon"
	pigeon.texture = load("res://assets/city/details/pigeon.png")
	pigeon.centered = false
	pigeon.offset = PIGEON_FEET
	pigeon.scale = Vector2.ONE * PIGEON_SCALE
	pigeon.z_index = 6
	pigeon.hide()
	add_child(pigeon)


## The pigeon flies along an arc (pigeon_fly, or pigeon_carry_walnut with the walnut in its beak) and
## settles into pigeon_perched_idle.
func _fly_pigeon(to: Vector2, lift := 24.0) -> void:
	var from := pigeon.position
	pigeon.flip_h = to.x < from.x
	pigeon.rotation = 0.0
	Audio.sfx(&"crow_flap")
	dominoes._sheet(pigeon, "pigeon_carry_walnut" if pigeon_carry else "pigeon_fly", 12.0)
	walnut.visible = not pigeon_carry  # the carry sheet draws the walnut in its beak
	var seconds := maxf(from.distance_to(to) / PIGEON_SPEED, 0.4)
	var tilt := -0.12 if to.y < from.y else 0.08
	if pigeon.flip_h:
		tilt = -tilt
	var arc := create_tween()
	arc.tween_method(func(k: float):
		pigeon.position = from.lerp(to, k) + Vector2(0, -lift * 4.0 * k * (1.0 - k))
		pigeon.rotation = tilt * sin(k * PI), 0.0, 1.0, seconds).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await arc.finished
	pigeon.rotation = 0.0
	# perched with the walnut, it idles on a sheet that draws the walnut in its beak, as in flight
	walnut.visible = not pigeon_carry
	dominoes._sheet(pigeon, "pigeon_perched_idle_walnut" if pigeon_carry else "pigeon_perched_idle", 6.0)


## The pigeon flutters down through the grate, lands by the walnut and snatches it (pigeon_grab_walnut,
## which draws its own walnut), then flies back up with it. The camera rises with it to the street.
func _pigeon_steals() -> void:
	pigeon.position = SEWER + Vector2(0, -40)
	pigeon.show()
	await _fly_pigeon(UNDER + Vector2(-12, 0), 6.0)
	walnut.visible = false
	pigeon.flip_h = false
	await dominoes._sheet(pigeon, "pigeon_grab_walnut", 12.0).finished
	_nut("carried_by_flying_crow")
	pigeon_carry = true
	walnut.modulate = Color.WHITE
	var rise := create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	rise.tween_property(camera, "position:y", 135.0, 1.6)
	rise.tween_property($Sewer/Beam, "modulate:a", 0.0, 1.0)
	city_lights.beam(false, 1.0)
	city_lights.sewer(false, 1.6)
	await _fly_pigeon(SEWER + Vector2(30, -70), 0.0)
	camera.limit_bottom = 270
	_bird("30_surprised_reaction")
	await crow.animation_finished
	_bird("01_perched_idle")
	follow = crow
	control = true


func _pigeon_perches() -> Array[Vector2]:
	var lamp := func(n: String) -> Vector2: return (get_node("Props/" + n) as Node2D).position + LAMP_TOP
	return [lamp.call("wc_street_lamp_6"), errands.tree_top, lamp.call("wc_street_lamp_7"), PIGEON_ROOFS.town_hall,
		lamp.call("wc_street_lamp_8"), PIGEON_ROOFS.apartment, PIGEON_ROOFS.last]


## The pigeon hops perch to perch over the square towards the rooftops, waiting each time until the crow comes close.
## False if the crow lost the walnut on the way.
func _chase_pigeon() -> bool:
	dominoes.at_chase()
	interactions.roof_snow()  # ROADMAP 2.10, off until its switch is on
	_spawn_decoys()
	_waiting(true)
	for i in pigeon_perches.size():
		_scatter_decoys(pigeon_perches[i])
		_lose_reset(pigeon.position, pigeon_perches[i])
		await _fly_pigeon(pigeon_perches[i])
		while _crow_centre().distance_to(pigeon.position + Vector2(0, -6)) > PIGEON_SPOOK:
			pigeon.flip_h = crow.position.x < pigeon.position.x  # keeps an eye on the crow
			if Roadmap.LOST_WALNUT and _walnut_lost(get_process_delta_time()):  # ROADMAP 4.3
				_waiting(false)
				await _lose_walnut()
				return false
			await ticked
	_waiting(false)
	return true

## On the last roof the cornered pigeon drops the walnut and bolts. The crow lands, takes the walnut,
## looks out over the city, and the end credits take over.
func _rooftop() -> void:
	control = false
	errands.drop_carried()
	var roof: Vector2 = pigeon_perches[-1]
	pigeon_carry = false
	walnut.visible = true  # dropped from the beak the idle sheet drew it in
	dominoes._sheet(pigeon, "pigeon_perched_idle", 6.0)
	_hop(roof + Vector2(8, 0), 6.0, 0.35)
	_pigeon_flees()
	if airborne:
		crow.position += PIVOT_STEP
		airborne = false
	perched = true
	crow.flip_h = false
	_bird("19_landing")
	await _move(crow, roof + Vector2(-4, 0), 0.5, Tween.TRANS_SINE, Tween.EASE_OUT)
	_nut("gradually_stopping")
	fire_chain.drop_valve_now()  # the beak is for the walnut now
	await _wait(0.3)
	holding = true
	_nut("held_in_crow_beak")
	_bird("27_picking_up_walnut_bare")
	await crow.animation_finished
	dominoes.at_ending()
	await _wait(0.8)
	var destiny: StringName = ring.hud.leading_destiny()  # the fullest part of the ring picks the ending
	Audio.to_ending(destiny)
	_bird("34_final_scene_looking_around_bare")
	await crow.animation_finished
	_bird("28_idle_with_walnut_in_beak_bare")
	await _wait(0.6)
	owner.get_node("EndCredits").play(destiny)


func _pigeon_flees() -> void:
	await dominoes._sheet(pigeon, "pigeon_takeoff", 12.0).finished
	await _fly_pigeon(Vector2(RIGHT + 80.0, -30.0), 0.0)
	pigeon.hide()
