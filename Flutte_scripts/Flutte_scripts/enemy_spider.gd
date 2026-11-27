extends "flutte_enemy_base.gd"
## Crawler (spider). Scuttles along its platform, and when Flutte comes close it
## crouches for a moment and then LEAPS at him with a red slash.
## Dodge the leap and hit it while it recovers. Takes 3 hits.

enum S { PATROL, CHASE, CROUCH, LEAP, RECOVER, HURT, DEFEAT }

@export var patrol_range := 1.4
@export var walk_speed := 1.3
@export var run_speed := 2.8
@export var sight := 6.0
@export var leap_range := 4.2
@export var damage := 12

var home := Vector3.ZERO
var _s := S.PATROL
var _t := 0.0
var _cooldown := 0.6
var _hit_done := false


func _ready() -> void:
	add_to_group("enemies")
	collision_layer = 4      # "Enemies"
	collision_mask = 1 | 2   # "World" + "Player"
	hp = 3
	home = global_position
	facing = -1 if randf() < 0.5 else 1
	var col := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.4
	cap.height = 0.84
	col.shape = cap
	col.position = Vector3(0, 0.42, 0)
	add_child(col)
	shadow_size = 1.1
	setup_sprite("enemy_spider.png", Vector2i(296, 200), 8, 1.0, 112.0)
	# frames stand 30 px above the bottom of their cell
	_sprite.position.y = (200.0 * 0.5 - 30.0) * _sprite.pixel_size
	add_anim("idle", [0, 1, 2], 5.0)
	add_anim("walk", [3, 4, 5, 6, 7], 10.0)
	add_anim("run", [8, 9, 10, 11], 12.0)
	add_anim("crouch", [8], 1.0)
	add_anim("leap", [12, 13], 6.0, false)
	add_anim("land", [14], 1.0)
	add_anim("hurt", [15, 16, 17], 10.0, false)
	add_anim("defeat", [18, 19, 20, 21], 6.0, false)
	play("walk")


func _physics_process(delta: float) -> void:
	var p := player()
	var dx := 0.0
	var dy := 0.0
	if p:
		dx = p.global_position.x - global_position.x
		dy = p.global_position.y - global_position.y
	apply_gravity(delta)
	_t += delta
	_cooldown -= delta

	match _s:
		S.PATROL:
			play("walk")
			velocity.x = facing * walk_speed
			if absf(global_position.x - home.x) > patrol_range and signf(global_position.x - home.x) == float(facing):
				facing = -facing
			elif is_on_floor() and (not ground_ahead(0.5) or is_on_wall()):
				facing = -facing
			if p and absf(dx) < sight and absf(dy) < 3.5:
				_go(S.CHASE)
		S.CHASE:
			play("run")
			facing = 1 if dx > 0.0 else -1
			velocity.x = facing * run_speed
			if absf(dx) < 0.9:
				velocity.x = 0.0
			if is_on_floor() and not ground_ahead(0.5):
				velocity.x = 0.0          # waits at the edge, ready to leap
				play("idle")
			# only leaps when Flutte is standing on something, so it lands on solid ground
			var grounded := p != null and p is CharacterBody3D and (p as CharacterBody3D).is_on_floor()
			if is_on_floor() and grounded and absf(dx) < leap_range and absf(dy) < 3.5 and _cooldown <= 0.0:
				_go(S.CROUCH)
			elif absf(dx) > sight * 1.7 or absf(dy) > 5.0:
				home = global_position
				_go(S.PATROL)
		S.CROUCH:
			velocity.x = 0.0
			facing = 1 if dx > 0.0 else -1
			play("crouch")
			_sprite.position.x = sin(_t * 70.0) * 0.03      # trembles before the jump
			if _t > 0.4:
				_sprite.position.x = 0.0
				# a hop that lands roughly where Flutte is standing
				var air := 0.62 + clampf(dy, 0.0, 3.0) * 0.06
				velocity.x = clampf(dx / air, -7.0, 7.0)
				velocity.y = 8.6 + clampf(dy, -1.0, 3.0) * 1.6
				_go(S.LEAP)
		S.LEAP:
			play("leap")
			if p and not _hit_done:
				var d := Vector2(dx, dy + 0.5).length()
				if d < 1.15:
					_hit_done = true
					if p.has_method("take_damage"):
						p.call("take_damage", damage, self)
			if _t > 0.15 and is_on_floor():
				burst(global_position + Vector3(0, 0.1, 0.2), Color(1.0, 0.9, 0.8), 8, 2.5, 0.1)
				_go(S.RECOVER)
		S.RECOVER:
			velocity.x = move_toward(velocity.x, 0.0, 30.0 * delta)
			play("land")
			if _t > 0.6:
				_cooldown = randf_range(1.2, 2.0)
				_go(S.CHASE)
		S.HURT:
			velocity.x = move_toward(velocity.x, 0.0, 18.0 * delta)
			play("hurt")
			if _t > 0.35:
				_go(S.CHASE)
		S.DEFEAT:
			velocity.x = move_toward(velocity.x, 0.0, 10.0 * delta)
			play("defeat")
			if _t > 1.5:
				queue_free()
	move(delta)
	tick_anim(delta)
	if _s == S.DEFEAT and _t > 1.1:
		_sprite.modulate.a = maxf(0.0, 1.0 - (_t - 1.1) * 2.5)


func _go(s: S) -> void:
	_s = s
	_t = 0.0
	_hit_done = false
	if s == S.LEAP:
		play("leap", true)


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
	facing = -int(away)
	burst(global_position + Vector3(0, 0.5, 0.2), Color(1.0, 0.95, 0.6), 10, 3.0, 0.1)
	if hp <= 0:
		dead = true
		collision_layer = 0
		collision_mask = 1
		velocity = Vector3(away * 4.0, 4.5, 0)
		_go(S.DEFEAT)
		play("defeat", true)
		burst(global_position + Vector3(0, 0.5, 0.2), Color(1.0, 0.3, 0.25), 16, 4.0, 0.14)
		spawn_bamboo(3)
		defeated.emit(self)
		get_tree().call_group("flutte_director", "on_enemy_defeated", self)
	else:
		velocity.y = 2.5
		knockback(from, 4.0, 0.25)
		_cooldown = maxf(_cooldown, 0.5)
		_go(S.HURT)
		play("hurt", true)
