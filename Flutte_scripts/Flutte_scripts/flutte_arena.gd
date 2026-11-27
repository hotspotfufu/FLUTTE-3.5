extends Node3D
## One painted, one-screen level of FLUTTE.
##
## The whole level is built here from one painting (flutte_levelN.jpg):
##   * the painting is the backdrop; the camera holds still and shows all of it
##     (on a phone held upright the controls sit in the space under the picture;
##      on a wide screen the camera follows Flutte up and down inside the picture)
##   * invisible floors / platforms are laid exactly over the painted ones
##   * opponents arrive in waves; clear them all and the next level opens
##   * levels run in order 1 -> 5; level 5 is the boss fight with Claus the Bear
##
## TO EDIT A LEVEL: every number in LEVELS is a PIXEL position in that level's
## painting (x from the left, y from the top), so you can read them straight
## off the picture in any image viewer.
##   "ground"  y of the line Flutte's feet stand on
##   "floor"   true = solid ground across the whole picture (false = water below)
##   "plats"   [x_left, x_right, y_top] for each platform he can stand on
##   "waves"   groups of opponents: [kind, x, y] (+ a role for ninjas)
##             kinds: "ninja", "mushroom", "spider", "floater"
##   "lanterns" [x, y, drops_cannon]      "bamboo" [x, y, how_many]

const IMG_W := 1086.0          # every painting is 1086 pixels wide ...
const WORLD_W := 16.0          # ... which is 16 metres in the game
const TILT := 7.0              # the camera looks very slightly down (shows the soft shadows)
const CAM_DIST := 30.0
const MIN_VIEW_H := 9.0
const BACK_Z := -2.0

const LEVELS := [
	{
		"name": "LANTERN GARDEN", "sub": "Clear out the ninjas!", "noun": "NINJAS",
		"img": "flutte_level1", "h": 1448, "ground": 990, "floor": true,
		"min_x": 22, "max_x": 1064, "spawn": 170,
		"plats": [[25, 163, 823], [475, 630, 722], [697, 820, 835], [888, 1022, 778],
				[415, 570, 832], [875, 995, 865], [985, 1086, 828]],
		"waves": [
			[["ninja", 620, 990, "patrol"], ["ninja", 930, 990, "patrol"], ["ninja", 490, 832, "guard"], ["ninja", 955, 778, "patrol"]],
			[["ninja", 380, 990, "patrol"], ["ninja", 758, 835, "guard"], ["ninja", 1000, 990, "patrol"]],
			[["ninja", 94, 823, "guard"], ["ninja", 560, 990, "ambush"], ["ninja", 840, 990, "ambush"]],
		],
		"lanterns": [[300, 990, false], [690, 990, true]],
		"bamboo": [[94, 823, 3], [552, 722, 3], [758, 835, 3], [955, 778, 3], [640, 990, 5]],
	},
	{
		"name": "LILY POND", "sub": "Don't fall in the water!", "noun": "CRITTERS",
		"img": "flutte_level2", "h": 1440, "ground": 870, "floor": false, "water_px": 985,
		"min_x": 16, "max_x": 1070, "spawn": 120,
		"plats": [[0, 315, 870], [0, 85, 712], [250, 435, 787], [477, 643, 818], [580, 775, 670],
				[580, 795, 815], [842, 1000, 772], [895, 1075, 643], [1000, 1086, 770], [990, 1086, 905],
				[318, 380, 912], [392, 512, 945], [635, 745, 935], [815, 890, 930], [918, 990, 925]],
		"waves": [
			[["mushroom", 270, 870], ["mushroom", 700, 815], ["spider", 345, 787], ["spider", 1045, 770]],
			[["mushroom", 452, 945], ["spider", 680, 670], ["mushroom", 1040, 905], ["floater", 520, 560], ["floater", 860, 500]],
		],
		"lanterns": [[205, 870, false], [690, 815, true]],
		"bamboo": [[342, 787, 3], [560, 818, 3], [678, 670, 3], [920, 772, 3], [985, 643, 3]],
	},
	{
		"name": "SUNKEN RUINS", "sub": "Tap JUMP again and again to swim", "noun": "SHELLFINS",
		"img": "flutte_level3", "h": 1448, "ground": 1230, "floor": true, "water": true, "ceil_px": 340,
		"min_x": 72, "max_x": 962, "spawn": 250,
		"plats": [[45, 200, 582], [40, 320, 713], [40, 200, 912], [445, 595, 840], [770, 960, 880], [315, 515, 680]],
		"waves": [
			[["floater", 340, 600], ["floater", 560, 760], ["floater", 800, 560], ["floater", 870, 1010]],
			[["floater", 300, 1010], ["floater", 520, 480], ["floater", 700, 900], ["floater", 860, 660], ["floater", 200, 470]],
		],
		"lanterns": [[520, 840, false], [860, 1230, true]],
		"bamboo": [[120, 582, 3], [520, 840, 3], [865, 880, 3], [620, 620, 4], [420, 1000, 4]],
	},
	{
		"name": "DEEP GROTTO", "sub": "More Shellfins - keep moving!", "noun": "SHELLFINS",
		"img": "flutte_level4", "h": 1448, "ground": 1150, "floor": true, "water": true, "ceil_px": 322,
		"min_x": 118, "max_x": 962, "spawn": 300,
		"plats": [[150, 315, 745], [320, 480, 680], [410, 540, 805], [730, 830, 765], [845, 975, 712], [790, 975, 808]],
		"waves": [
			[["floater", 500, 550], ["floater", 640, 640], ["floater", 850, 600], ["floater", 330, 900], ["floater", 760, 910]],
			[["floater", 250, 520], ["floater", 540, 460], ["floater", 820, 480], ["floater", 420, 760], ["floater", 660, 860], ["floater", 900, 920]],
		],
		"lanterns": [[400, 680, true], [640, 1150, false]],
		"bamboo": [[232, 745, 3], [780, 765, 3], [910, 712, 3], [560, 560, 4], [600, 930, 4]],
	},
	{
		"name": "CLAUS THE BEAR!", "sub": "Jump over his shockwaves!", "noun": "",
		"img": "flutte_level5", "h": 1448, "ground": 1015, "floor": true, "boss_px": 830,
		"min_x": 22, "max_x": 1064, "spawn": 170,
		"plats": [[8, 240, 737], [0, 210, 880], [763, 930, 858], [922, 1086, 565], [880, 1086, 730]],
		"waves": [],
		"lanterns": [[330, 1015, true], [640, 1015, true]],
		"bamboo": [[124, 737, 4], [846, 858, 3]],
	},
]

const ENEMY_SCRIPTS := {
	"ninja": "enemy_ninja.gd",
	"mushroom": "enemy_mushroom.gd",
	"spider": "enemy_spider.gd",
	"floater": "enemy_floater.gd",
}

## what Flutte carries from one level into the next
static var carry_bamboo := 0
static var carry_rockets := 0

var level_index := 0

var _dir := ""
var _d: Dictionary = {}
var _ppu := IMG_W / WORLD_W
var _ground_px := 0.0
var _top_y := 0.0
var _bottom_y := 0.0
var _water := false
var _kill_y := -30.0
var _cam: Camera3D
var _cam_y := 0.0
var _cam_ready := false
var _shake := 0.0
var _player: CharacterBody3D
var _holder: Node3D
var _waves: Array = []
var _wave := -1
var _alive := 0
var _total := 0
var _defeated := 0
var _cleared := false
var _leaving := false
var _hop_t := -1.0
var _splash_cd := 0.0
var _ui_k := 1.0

var _ui: CanvasLayer
var _counter: Label
var _banner: Label
var _sub: Label
var _boss_bar: Control
var _fade: ColorRect
var _again: Button
var boss_hp := 0
var boss_max := 1
var _boss_shown := 1.0
var _boss_lag := 1.0


func _ready() -> void:
	_dir = get_script().resource_path.get_base_dir()
	set_meta("flutte_arena", true)
	add_to_group("flutte_director")
	level_index = clampi(level_index, 0, LEVELS.size() - 1)
	_d = LEVELS[level_index]
	_ground_px = float(_d["ground"])
	_top_y = _ground_px / _ppu
	_bottom_y = -(float(_d["h"]) - _ground_px) / _ppu
	_water = bool(_d.get("water", false))
	if _d.has("water_px"):
		_kill_y = _py(float(_d["water_px"])) - 0.9
	_waves = _d["waves"]
	for w in _waves:
		_total += (w as Array).size()
	var v := get_viewport().get_visible_rect().size
	_ui_k = 1.5 if v.y > v.x else 1.0

	_build_world()
	_build_collision()
	_build_ui()
	_spawn_player()
	_spawn_props()
	_update_camera(1.0)
	_begin.call_deferred()


# ------------------------------------------------------------------ helpers
## painting pixel -> world position on the play lane
func _px(x: float, y: float) -> Vector3:
	return Vector3(x / _ppu, (_ground_px - y) / _ppu, 0.0)


func _py(y: float) -> float:
	return (_ground_px - y) / _ppu


func _after(seconds: float, what: Callable) -> void:
	get_tree().create_timer(seconds, false).timeout.connect(what)


# ------------------------------------------------------------------ scenery
func _build_world() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.03, 0.03, 0.07)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(1.0, 0.94, 0.94)
	env.ambient_light_energy = 0.85
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50.0, 30.0, 0.0)
	sun.light_energy = 0.8
	add_child(sun)

	# things behind the play lane are lifted a touch so the tilted camera
	# still lines them up exactly with the invisible floors
	var lift := -BACK_Z * tan(deg_to_rad(TILT))
	var img: String = _d["img"]
	var h := _top_y - _bottom_y
	_quad(img + ".jpg", Vector2(WORLD_W, h), Vector3(WORLD_W * 0.5, (_top_y + _bottom_y) * 0.5 + lift, BACK_Z))
	# a soft, dark continuation of the picture for tall phone screens
	_quad(img + "_under.jpg", Vector2(WORLD_W, 18.0), Vector3(WORLD_W * 0.5, _bottom_y - 9.0 + lift, BACK_Z))

	_cam = Camera3D.new()
	_cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	_cam.rotation_degrees = Vector3(-TILT, 0.0, 0.0)
	_cam.near = 0.5
	_cam.far = 120.0
	add_child(_cam)
	_cam.current = true

	if _water:
		_build_bubbles()


func _quad(file: String, size: Vector2, at: Vector3) -> void:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
	var path := _dir + "/" + file
	if ResourceLoader.exists(path):
		m.albedo_texture = load(path)
	else:
		m.albedo_color = Color(0.1, 0.1, 0.2)
	var q := QuadMesh.new()
	q.size = size
	q.material = m
	var mi := MeshInstance3D.new()
	mi.mesh = q
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.position = at
	add_child(mi)


## slow bubbles drifting up through the underwater levels
func _build_bubbles() -> void:
	var p := CPUParticles3D.new()
	p.amount = 26
	p.lifetime = 7.0
	p.preprocess = 7.0
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(WORLD_W * 0.5, 0.5, 0.1)
	p.direction = Vector3(0, 1, 0)
	p.spread = 6.0
	p.gravity = Vector3.ZERO
	p.initial_velocity_min = 1.0
	p.initial_velocity_max = 1.9
	p.scale_amount_min = 0.5
	p.scale_amount_max = 1.4
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_texture = load(_dir + "/flutte_enemy_base.gd").soft_texture()
	m.albedo_color = Color(0.8, 0.95, 1.0, 0.35)
	var q := QuadMesh.new()
	q.size = Vector2(0.22, 0.22)
	q.material = m
	p.mesh = q
	p.position = Vector3(WORLD_W * 0.5, 0.2, -0.6)
	add_child(p)


# ------------------------------------------------------------------ floors
func _box(center: Vector3, size: Vector3, one_way: bool) -> void:
	var body := StaticBody3D.new()
	body.collision_layer = 1      # "World"
	body.collision_mask = 0
	var cs := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	cs.shape = shape
	body.add_child(cs)
	body.position = center
	add_child(body)
	if one_way:
		body.add_to_group("one_way_platform")


func _build_collision() -> void:
	if bool(_d["floor"]):
		_box(Vector3(WORLD_W * 0.5, -1.0, 0.0), Vector3(WORLD_W + 20.0, 2.0, 4.0), false)
	var x0 := float(_d["min_x"]) / _ppu
	var x1 := float(_d["max_x"]) / _ppu
	_box(Vector3(x0 - 0.95, 10.0, 0.0), Vector3(1.0, 80.0, 4.0), false)
	_box(Vector3(x1 + 0.95, 10.0, 0.0), Vector3(1.0, 80.0, 4.0), false)
	if _d.has("ceil_px"):
		_box(Vector3(WORLD_W * 0.5, _py(float(_d["ceil_px"])) + 0.5, 0.0), Vector3(WORLD_W + 4.0, 1.0, 4.0), false)
	var plats: Array = _d["plats"]
	for pl in plats:
		var a: Array = pl
		var left := float(a[0]) / _ppu
		var right := float(a[1]) / _ppu
		var top := _py(float(a[2]))
		# 0.4 thick, top surface exactly on the painted platform
		_box(Vector3((left + right) * 0.5, top - 0.2, 0.0), Vector3(right - left, 0.4, 2.0), true)


# ------------------------------------------------------------------ Flutte
func _spawn_player() -> void:
	var spawn := Vector3(float(_d["spawn"]) / _ppu, 0.2, 0.0)
	_player = load(_dir + "/flutte_player.gd").new()
	_player.name = "Flutte"
	_player.set("follow_camera", false)      # this level has its own camera
	_player.position = spawn
	add_child(_player)
	_player.set("spawn_point", spawn)
	_player.set("_last_safe", spawn)
	_player.set("min_x", float(_d["min_x"]) / _ppu)
	_player.set("max_x", float(_d["max_x"]) / _ppu)
	_player.set("kill_y", _kill_y)
	_player.set("fall_damage", 10)
	_player.set("water_mode", _water)

	# the on-screen help text (flutte_touch_controls.gd fills it in)
	var hud_layer := CanvasLayer.new()
	hud_layer.name = "HUD"
	hud_layer.layer = 5
	add_child(hud_layer)
	var hint := Label.new()
	hint.name = "Hint"
	hint.position = Vector2(16, 96)
	hint.size = Vector2(1860, 200)
	hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hint.add_theme_color_override("font_outline_color", Color(0.35, 0.05, 0.2))
	hint.add_theme_constant_override("outline_size", 10)
	hud_layer.add_child(hint)

	var hud: CanvasLayer = load(_dir + "/bamboo_hud.gd").new()
	add_child(hud)
	var touch: CanvasLayer = load(_dir + "/flutte_touch_controls.gd").new()
	touch.set("level", self)
	add_child(touch)


func _spawn_props() -> void:
	_holder = Node3D.new()
	_holder.name = "Opponents"
	add_child(_holder)
	var lantern: Script = load(_dir + "/breakable_lantern.gd")
	var i := 0
	var lanterns: Array = _d["lanterns"]
	for item in lanterns:
		var a: Array = item
		var l: Area3D = lantern.new()
		l.set("drops_cannon", bool(a[2]))
		l.set("yellow_sticks", 2 if i % 2 == 0 else 3)
		l.position = _px(float(a[0]), float(a[1])) + Vector3(0, 1.75, 0)
		_holder.add_child(l)
		i += 1
	var trail: Script = load(_dir + "/bamboo_trail.gd")
	var sticks: Array = _d["bamboo"]
	for item in sticks:
		var a: Array = item
		var t: Node3D = trail.new()
		t.set("count", int(a[2]))
		t.set("spacing", 0.55)
		t.set("shape", 1 if int(a[2]) >= 4 else 0)
		t.set("arc_height", 0.8)
		t.position = _px(float(a[0]), float(a[1])) + Vector3(0, 0.95, 0)
		_holder.add_child(t)


# ------------------------------------------------------------------ the fight
func _begin() -> void:
	# hand back what Flutte collected in the earlier levels
	if level_index == 0:
		carry_bamboo = 0
		carry_rockets = 0
	if carry_bamboo > 0:
		_player.call("add_bamboo", carry_bamboo)
	if carry_rockets > 0:
		_player.call("add_rockets", carry_rockets)
	_fade_to(0.0, 0.5)
	_show_banner("LEVEL %d  -  %s" % [level_index + 1, str(_d["name"])], str(_d["sub"]), 2.4)
	if _d.has("boss_px"):
		_counter.visible = false
		_after(1.8, _spawn_boss)
	else:
		_update_counter()
		_after(1.0, _next_wave)


func _next_wave() -> void:
	_wave += 1
	if _wave >= _waves.size():
		_level_clear()
		return
	var list: Array = _waves[_wave]
	_alive = list.size()
	if _wave > 0:
		_show_banner("WAVE %d" % (_wave + 1), "", 1.0)
	for e in list:
		_spawn_enemy(e)


func _spawn_enemy(e: Array) -> void:
	var kind := str(e[0])
	if not ENEMY_SCRIPTS.has(kind):
		_alive -= 1
		return
	var n: CharacterBody3D = load(_dir + "/" + str(ENEMY_SCRIPTS[kind])).new()
	var pos := _px(float(e[1]), float(e[2]))
	if kind == "floater":
		n.set("bound_min", Vector2(float(_d["min_x"]) / _ppu + 0.3, 0.7))
		n.set("bound_max", Vector2(float(_d["max_x"]) / _ppu - 0.3, _top_y - 1.0))
	else:
		pos.y += 0.3
	if e.size() > 3:
		n.set("role", str(e[3]))
		if str(e[3]) == "ambush":
			pos.y += 7.0
	n.position = pos
	_holder.add_child(n)
	n.set("home", pos)
	_puff(pos + Vector3(0, 0.6, 0.3), Color(1.0, 1.0, 1.0, 0.9))


func _spawn_boss() -> void:
	var b: CharacterBody3D = load(_dir + "/boss_bear.gd").new()
	b.name = "ClausTheBear"
	b.position = Vector3(float(_d["boss_px"]) / _ppu, 8.0, 0.0)
	_holder.add_child(b)
	_boss_bar.visible = true


## opponents report here when they are beaten
func on_enemy_defeated(enemy: Node) -> void:
	if enemy.is_in_group("boss"):
		return
	_defeated += 1
	_alive -= 1
	_update_counter()
	if _alive <= 0 and not _cleared:
		_after(0.9, _next_wave)


func on_boss_health(hp: int, max_hp: int) -> void:
	boss_hp = hp
	boss_max = max_hp


func on_boss_defeated(_b: Node) -> void:
	if _cleared:
		return
	_cleared = true
	boss_hp = 0
	_after(1.5, _win)


func on_player_ko() -> void:
	_show_banner("KNOCKED OUT!", "Up you get - full health", 1.6)


func _level_clear() -> void:
	if _cleared:
		return
	_cleared = true
	_player.call("heal", 999)
	_show_banner("LEVEL CLEAR!", "Full health - on to the next one", 2.0)
	_hop_t = 0.0
	_after(2.8, _leave)


func _leave() -> void:
	if _leaving:
		return
	_leaving = true
	carry_bamboo = int(_player.get("bamboo"))
	carry_rockets = int(_player.get("rockets"))
	_fade_to(1.0, 0.45)
	_after(0.55, _go_next)


func _go_next() -> void:
	var setup := get_node_or_null("/root/FlutteGameplay")
	if setup and setup.has_method("start_level"):
		setup.call("start_level", level_index + 1)


func _win() -> void:
	_show_banner("YOU WIN!", "Claus is beaten - the forest is safe again", 8.0)
	_hop_t = 0.0
	_boss_bar.visible = false
	_after(4.0, _show_again)


func _show_again() -> void:
	_again.visible = true


func _play_again() -> void:
	if _leaving:
		return
	_leaving = true
	var setup := get_node_or_null("/root/FlutteGameplay")
	if setup and setup.has_method("start_level"):
		setup.call("start_level", 0)


func _puff(at: Vector3, color: Color) -> void:
	var p := CPUParticles3D.new()
	p.one_shot = true
	p.emitting = false
	p.amount = 12
	p.lifetime = 0.45
	p.explosiveness = 1.0
	p.spread = 180.0
	p.direction = Vector3(0, 1, 0)
	p.initial_velocity_min = 1.5
	p.initial_velocity_max = 3.2
	p.gravity = Vector3(0, -3, 0)
	var q := QuadMesh.new()
	q.size = Vector2(0.14, 0.14)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	m.albedo_color = color
	q.material = m
	p.mesh = q
	p.position = at
	add_child(p)
	p.emitting = true
	p.finished.connect(p.queue_free)


# ------------------------------------------------------------------ every frame
func _physics_process(delta: float) -> void:
	_splash_cd -= delta
	if _player == null or not is_instance_valid(_player):
		return
	if _d.has("water_px"):
		var surface := _py(float(_d["water_px"]))
		if _player.global_position.y < surface - 0.2 and _splash_cd <= 0.0:
			_splash_cd = 0.6
			_puff(Vector3(_player.global_position.x, surface, 0.4), Color(0.75, 0.92, 1.0))
		# anything that tumbles into the pond is out of the fight
		for e in get_tree().get_nodes_in_group("enemies"):
			if e is Node3D and (e as Node3D).global_position.y < _kill_y - 0.5 and not bool(e.get("dead")):
				_puff(Vector3((e as Node3D).global_position.x, surface, 0.4), Color(0.75, 0.92, 1.0))
				if e.has_method("take_hit"):
					e.call("take_hit", 999, null)
	if _hop_t >= 0.0:
		_hop_t += delta
		if _hop_t < 4.0 and _player.is_on_floor() and fmod(_hop_t, 0.7) < 0.1:
			_player.velocity.y = 7.5


func _process(delta: float) -> void:
	_update_camera(delta)
	if _boss_bar.visible:
		var target := float(boss_hp) / float(maxi(boss_max, 1))
		_boss_shown = lerpf(_boss_shown, target, minf(1.0, delta * 8.0))
		_boss_lag = move_toward(_boss_lag, target, delta * (0.3 if _boss_lag > target else 3.0))
		_boss_bar.queue_redraw()


func _update_camera(delta: float) -> void:
	if _cam == null:
		return
	var v := get_viewport().get_visible_rect().size
	var aspect := v.x / maxf(v.y, 1.0)
	var tilt := deg_to_rad(TILT)
	# always show the full width of the painting
	var view_h := maxf(WORLD_W / aspect, MIN_VIEW_H)
	_cam.size = view_h * cos(tilt)
	var picture_h := _top_y - _bottom_y
	var target := _top_y - view_h * 0.5          # tall screens: picture at the top, controls below
	if view_h < picture_h:
		# wide screens can't show the whole height, so follow Flutte up and down
		var focus := 2.6
		if _player != null and is_instance_valid(_player):
			focus = _player.global_position.y + 2.6
		target = clampf(focus, _bottom_y + view_h * 0.5, _top_y - view_h * 0.5)
	if not _cam_ready:
		_cam_ready = true
		_cam_y = target
	_cam_y = lerpf(_cam_y, target, minf(1.0, delta * 3.5))

	# hits and stomps shake the screen (Flutte's script asks for it)
	if _player != null and is_instance_valid(_player):
		var asked := float(_player.get("_shake"))
		if asked > 0.0:
			_shake = maxf(_shake, asked)
			_player.set("_shake", 0.0)
	_shake = move_toward(_shake, 0.0, delta * 0.6)
	var jx := randf_range(-1.0, 1.0) * _shake
	var jy := randf_range(-1.0, 1.0) * _shake
	_cam.position = Vector3(WORLD_W * 0.5 + jx, _cam_y + jy + CAM_DIST * sin(tilt), CAM_DIST * cos(tilt))


# ------------------------------------------------------------------ UI
func _label(font_size: int, color: Color, outline: Color, outline_size: int) -> Label:
	var l := Label.new()
	var ls := LabelSettings.new()
	ls.font_size = int(font_size * _ui_k)
	ls.font_color = color
	ls.outline_size = int(outline_size * _ui_k)
	ls.outline_color = outline
	l.label_settings = ls
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


func _build_ui() -> void:
	_ui = CanvasLayer.new()
	_ui.layer = 22
	add_child(_ui)

	_counter = _label(34, Color.WHITE, Color(0.35, 0.05, 0.08), 10)
	_counter.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_counter.offset_left = -500
	_counter.offset_right = 500
	_counter.offset_top = 14
	_counter.offset_bottom = 14 + 60 * _ui_k
	_ui.add_child(_counter)

	_banner = _label(72, Color(1.0, 0.92, 0.6), Color(0.45, 0.05, 0.1), 22)
	_banner.set_anchors_preset(Control.PRESET_CENTER)
	_banner.offset_left = -940
	_banner.offset_right = 940
	_banner.offset_top = -190 * _ui_k
	_banner.offset_bottom = -70 * _ui_k
	_banner.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	_banner.visible = false
	_ui.add_child(_banner)

	_sub = _label(34, Color.WHITE, Color(0.3, 0.05, 0.1), 10)
	_sub.set_anchors_preset(Control.PRESET_CENTER)
	_sub.offset_left = -940
	_sub.offset_right = 940
	_sub.offset_top = -60 * _ui_k
	_sub.offset_bottom = 0
	_sub.visible = false
	_ui.add_child(_sub)

	_boss_bar = Control.new()
	_boss_bar.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_boss_bar.position = Vector2(-430, 16)
	_boss_bar.size = Vector2(860, 100)
	_boss_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_boss_bar.draw.connect(_draw_boss_bar)
	_boss_bar.visible = false
	_ui.add_child(_boss_bar)

	_again = Button.new()
	_again.text = "Play again"
	_again.add_theme_font_size_override("font_size", int(48 * _ui_k))
	_again.set_anchors_preset(Control.PRESET_CENTER)
	_again.offset_left = -260 * _ui_k
	_again.offset_right = 260 * _ui_k
	_again.offset_top = 40
	_again.offset_bottom = 40 + 110 * _ui_k
	_again.visible = false
	_again.pressed.connect(_play_again)
	_ui.add_child(_again)

	# black curtain between levels (starts closed, opens in _begin)
	var curtain := CanvasLayer.new()
	curtain.layer = 60
	add_child(curtain)
	_fade = ColorRect.new()
	_fade.color = Color(0, 0, 0, 1)
	_fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	curtain.add_child(_fade)


func _fade_to(alpha: float, secs: float) -> void:
	create_tween().tween_property(_fade, "color:a", alpha, secs)


func _update_counter() -> void:
	var left := maxi(0, _total - _defeated)
	_counter.text = "%s LEFT: %d / %d" % [str(_d["noun"]), left, _total]


func _show_banner(title: String, sub: String, secs: float) -> void:
	_banner.text = title
	_sub.text = sub
	_banner.visible = true
	_sub.visible = true
	_banner.modulate.a = 1.0
	_sub.modulate.a = 1.0
	var tw := create_tween()
	tw.tween_interval(secs)
	tw.tween_property(_banner, "modulate:a", 0.0, 0.5)
	tw.parallel().tween_property(_sub, "modulate:a", 0.0, 0.5)


func _draw_boss_bar() -> void:
	var c := _boss_bar
	var font := ThemeDB.fallback_font
	var title := "CLAUS THE BEAR"
	var w := font.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, 34).x
	c.draw_string_outline(font, Vector2(430 - w * 0.5, 34), title, HORIZONTAL_ALIGNMENT_LEFT, -1, 34, 10, Color(0.15, 0.0, 0.2))
	c.draw_string(font, Vector2(430 - w * 0.5, 34), title, HORIZONTAL_ALIGNMENT_LEFT, -1, 34, Color(0.95, 0.8, 1.0))
	var bar := Rect2(30, 48, 800, 34)
	var frame := StyleBoxFlat.new()
	frame.bg_color = Color(0.1, 0.02, 0.12, 0.85)
	frame.set_corner_radius_all(17)
	frame.border_color = Color(0.85, 0.6, 1.0)
	frame.set_border_width_all(4)
	c.draw_style_box(frame, bar.grow(5))
	var inner := bar.grow(-2)
	if _boss_lag > _boss_shown:
		var lag := StyleBoxFlat.new()
		lag.bg_color = Color(1, 1, 1, 0.8)
		lag.set_corner_radius_all(15)
		c.draw_style_box(lag, Rect2(inner.position, Vector2(inner.size.x * _boss_lag, inner.size.y)))
	if _boss_shown > 0.003:
		var fill := StyleBoxFlat.new()
		fill.bg_color = Color(0.7, 0.15, 0.95).lerp(Color(0.95, 0.1, 0.25), 1.0 - _boss_shown)
		fill.set_corner_radius_all(15)
		c.draw_style_box(fill, Rect2(inner.position, Vector2(maxf(inner.size.y, inner.size.x * _boss_shown), inner.size.y)))
