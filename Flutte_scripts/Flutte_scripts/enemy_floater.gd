extends "flutte_enemy_base.gd"
## Shellfin. A little flying shell that hovers in place (in the air or under
## water). When Flutte comes near it glows gold for a moment, then DASHES
## straight at where he was - move out of the way, then hit it. Takes 2 hits.

enum S { HOVER, AIM, DASH, RETURN, HURT, DEFEAT }

@export var sight := 6.5
@export var dash_speed := 8.5
@export var dash_time := 0.6
@export var damage := 10
## the dash never leaves this box (set by the level)
@export var bound_min := Vector2(-100, -100)
@export var bound_max := Vector2(100, 100)

var home := Vector3.ZERO
var _s := S.HOVER
var _t := 0.0
var _cooldown := 1.0
var _hit_done := false
var _dash_dir := Vector2.RIGHT
var _phase := 0.0
var _vel := Vector2.ZERO


func _ready() -> void:
	add_to_group("enemies")
	collision_layer = 4      # "Enemies" (so all of Flutte's attacks reach it)
	collision_mask = 0       # flies through everything
	hp = 2
	home = global_position
	_phase = randf() * TAU
	_cooldown = randf_range(1.0, 2.2)
	var col := CollisionShape3D.new()
	var sph := SphereShape3D.new()
	sph.radius = 0.5
	col.shape = sph
	add_child(col)
	shadow_size = 0.9
	setup_sprite("enemy_floater.png", Vector2i(244, 236), 8, 0.95, 95.0)
	_sprite.position.y = 0.0          # the body sits in the middle of its cell
	add_anim("idle", [0, 1, 2], 5.0)
	add_anim("move", [3, 4, 5, 6], 10.0)
	add_anim("aim", [11, 12, 13, 12], 12.0)
	add_anim("dash", [8, 9, 10, 10], 10.0, false)
	add_anim("hurt", [15, 16, 17, 18], 12.0, false)
	add_anim("defeat", [19, 20, 21, 22], 5.0, false)
	play("idle")


func _physics_process(delta: float) -> void:
	var p := player()
	var to := Vector2.ZERO
	if p:
		to = Vector2(p.global_position.x - global_position.x, p.global_position.y + 0.9 - global_position.y)
	_t += delta
	_phase += delta
	_cooldown -= delta

	match _s:
		S.HOVER:
			play("idle")
			var target := Vector2(home.x + sin(_phase * 0.7) * 1.1, home.y + sin(_phase * 1.9) * 0.3)
			_vel = _vel.lerp((target - Vector2(global_position.x, global_position.y)) * 2.0, minf(1.0, delta * 4.0))
			if p:
				facing = 1 if to.x > 0.0 else -1
				if to.length() < sight and _cooldown <= 0.0:
					_go(S.AIM)
		S.AIM:
			play("aim")
			_vel = _vel.lerp(Vector2.ZERO, minf(1.0, delta * 8.0))
			_sprite.position.x = sin(_t * 60.0) * 0.03
			if p:
				facing = 1 if to.x > 0.0 else -1
			if _t > 0.55:
				_sprite.position.x = 0.0
				_dash_dir = to.normalized() if to.length() > 0.1 else Vector2(float(facing), 0.0)
				facing = 1 if _dash_dir.x >= 0.0 else -1
				_go(S.DASH)
		S.DASH:
			play("dash")
			_vel = _dash_dir * dash_speed
			if p and not _hit_done and to.length() < 1.0:
				_hit_done = true
				if p.has_method("take_damage"):
					p.call("take_damage", damage, self)
				_vel = -_dash_dir * 3.0
				_go(S.RETURN)
			elif _t > dash_time:
				_go(S.RETURN)
		S.RETURN:
			play("move")
			var back := Vector2(home.x - global_position.x, home.y - global_position.y)
			if back.length() < 0.4 or _t > 3.0:
				_cooldown = randf_range(1.2, 2.4)
				_go(S.HOVER)
			else:
				_vel = _vel.lerp(back.normalized() * 3.2, minf(1.0, delta * 5.0))
				facing = 1 if back.x > 0.0 else -1
		S.HURT:
			play("hurt")
			_vel = _vel.lerp(Vector2.ZERO, minf(1.0, delta * 5.0))
			if _t > 0.4:
				_go(S.RETURN)
		S.DEFEAT:
			play("defeat")
			_vel.x = move_toward(_vel.x, 0.0, 4.0 * delta)
			_vel.y = maxf(_vel.y - 14.0 * delta, -7.0)
			if _t > 1.5:
				queue_free()

	global_position += Vector3(_vel.x, _vel.y, 0.0) * delta
	if not dead:
		global_position.x = clampf(global_position.x, bound_min.x, bound_max.x)
		global_position.y = clampf(global_position.y, bound_min.y, bound_max.y)
	global_position.z = 0.0
	tick_anim(delta)
	if _s == S.DEFEAT and _t > 1.0:
		_sprite.modulate.a = maxf(0.0, 1.0 - (_t - 1.0) * 2.0)


func _go(s: S) -> void:
	_s = s
	_t = 0.0
	_hit_done = false
	if s == S.DASH:
		play("dash", true)


## Flutte's staff, tail spin, energy ball and fireworks all call this
func take_hit(amount: int, from: Node = null) -> void:
	if dead:
		return
	hp -= amount
	flash()
	_sprite.position.x = 0.0
	var away := 1.0
	if from is Node3D:
		away = signf(global_position.x - (from as Node3D).global_position.x)
		if away == 0.0:
			away = 1.0
	burst(global_position + Vector3(0, 0, 0.2), Color(1.0, 0.95, 0.6), 10, 3.0, 0.1)
	if hp <= 0:
		dead = true
		collision_layer = 0
		_vel = Vector2(away * 3.5, 4.0)
		_go(S.DEFEAT)
		play("defeat", true)
		burst(global_position + Vector3(0, 0, 0.2), Color(1.0, 0.8, 0.25), 16, 4.0, 0.14)
		spawn_bamboo(2)
		defeated.emit(self)
		get_tree().call_group("flutte_director", "on_enemy_defeated", self)
	else:
		_vel = Vector2(away * 5.0, 1.5)
		_cooldown = maxf(_cooldown, 0.8)
		_go(S.HURT)
		play("hurt", true)
