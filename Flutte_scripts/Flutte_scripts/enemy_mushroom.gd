extends "flutte_enemy_base.gd"
## Shroomling. Waddles back and forth, runs at Flutte and HEADBUTTS him.
## Every third attack is a SPORE BURST: he glows purple for a moment, then
## puffs a cloud that hurts anything close by - back off when he glows!
## Defeated by 2 hits from the staff or tail spin.

enum S { PATROL, CHASE, BUTT, SPORE, HURT, DEFEAT }

@export var patrol_range := 1.6
@export var walk_speed := 1.1
@export var run_speed := 2.6
@export var sight := 5.5
@export var damage := 8
@export var spore_damage := 10
@export var spore_radius := 1.9

var home := Vector3.ZERO
var _s := S.PATROL
var _t := 0.0
var _cooldown := 0.0
var _hit_done := false
var _attacks := 0


func _ready() -> void:
	add_to_group("enemies")
	collision_layer = 4      # "Enemies"
	collision_mask = 1 | 2   # "World" + "Player"
	hp = 2
	home = global_position
	facing = -1 if randf() < 0.5 else 1
	var col := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.36
	cap.height = 0.96
	col.shape = cap
	col.position = Vector3(0, 0.48, 0)
	add_child(col)
	shadow_size = 0.8
	setup_sprite("enemy_mushroom.png", Vector2i(284, 216), 8, 1.15, 110.0)
	# frames stand 30 px above the bottom of their cell
	_sprite.position.y = (216.0 * 0.5 - 30.0) * _sprite.pixel_size
	add_anim("idle", [0, 1, 2], 5.0)
	add_anim("walk", [3, 4, 5, 6, 7], 9.0)
	add_anim("run", [8, 9, 10], 11.0)
	add_anim("attack", [11, 12, 13, 13], 9.0, false)
	add_anim("hurt", [14, 15, 16, 17], 12.0, false)
	add_anim("defeat", [18, 19, 20], 6.0, false)
	add_anim("special", [21, 22, 21, 22, 23, 24, 24], 7.0, false)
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
			elif is_on_floor() and (not ground_ahead(0.45) or is_on_wall()):
				facing = -facing
			if p and absf(dx) < sight and absf(dy) < 2.0:
				_go(S.CHASE)
		S.CHASE:
			play("run")
			facing = 1 if dx > 0.0 else -1
			velocity.x = facing * run_speed
			if is_on_floor() and not ground_ahead(0.45):
				velocity.x = 0.0          # never runs off a ledge
				play("idle")
			if absf(dx) < 1.25 and absf(dy) < 1.2 and _cooldown <= 0.0:
				_attacks += 1
				if _attacks % 3 == 0:
					_go(S.SPORE)
				else:
					_go(S.BUTT)
			elif absf(dx) > sight * 1.7 or absf(dy) > 3.5:
				home = global_position
				_go(S.PATROL)
		S.BUTT:
			velocity.x = move_toward(velocity.x, 0.0, 22.0 * delta)
			play("attack")
			if anim_frame() >= 2 and not _hit_done:
				_hit_done = true
				velocity.x = facing * 4.5
				if p and signf(dx) == float(facing) and absf(dx) < 1.5 and absf(dy) < 1.2:
					if p.has_method("take_damage"):
						p.call("take_damage", damage, self)
			if _anim_done:
				_cooldown = randf_range(0.9, 1.4)
				_go(S.CHASE)
		S.SPORE:
			velocity.x = move_toward(velocity.x, 0.0, 30.0 * delta)
			play("special")
			if anim_frame() >= 4 and not _hit_done:
				_hit_done = true
				burst(global_position + Vector3(0, 0.6, 0.3), Color(0.8, 0.35, 0.95), 26, 4.5, 0.22)
				if p:
					var d := Vector2(dx, dy + 0.4).length()
					if d < spore_radius and p.has_method("take_damage"):
						p.call("take_damage", spore_damage, self)
			if _anim_done:
				_cooldown = randf_range(1.2, 1.8)
				_go(S.CHASE)
		S.HURT:
			velocity.x = move_toward(velocity.x, 0.0, 18.0 * delta)
			play("hurt")
			if _t > 0.4:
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
	if s == S.BUTT:
		play("attack", true)
	elif s == S.SPORE:
		play("special", true)


## Flutte's staff, tail spin, energy ball and fireworks all call this
func take_hit(amount: int, from: Node = null) -> void:
	if dead:
		return
	hp -= amount
	flash()
	var away := 1.0
	if from is Node3D:
		away = signf(global_position.x - (from as Node3D).global_position.x)
		if away == 0.0:
			away = 1.0
	facing = -int(away)
	burst(global_position + Vector3(0, 0.6, 0.2), Color(1.0, 0.95, 0.6), 10, 3.0, 0.1)
	if hp <= 0:
		dead = true
		collision_layer = 0
		collision_mask = 1
		velocity = Vector3(away * 4.0, 4.5, 0)
		_go(S.DEFEAT)
		play("defeat", true)
		burst(global_position + Vector3(0, 0.6, 0.2), Color(1.0, 0.3, 0.25), 16, 4.0, 0.14)
		spawn_bamboo(2)
		defeated.emit(self)
		get_tree().call_group("flutte_director", "on_enemy_defeated", self)
	else:
		velocity.y = 2.5
		knockback(from, 4.5, 0.25)
		_go(S.HURT)
		play("hurt", true)
