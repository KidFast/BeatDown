extends CharacterBody2D

@export var player_id = 1
@export var speed = 300.0
@export var jump_force = -400.0
@export var gravity = 980.0
var is_facing_right = true 

var is_attacking = false
var is_hurt = false

var dash_cooldown = 0.0
var last_left_press_time = 0.0
var last_right_press_time = 0.0
var double_tap_threshold = 0.25 

@onready var sprite = $AnimatedSprite2D
@onready var attack_hitbox = $AttackHitbox

func _ready():
	set_physics_process(false)
	hide()
	sprite.flip_h = false 
	
	if not attack_hitbox.has_meta("original_x"):
		attack_hitbox.set_meta("original_x", attack_hitbox.position.x)

func start_fight():
	visible = true
	show()
	set_physics_process(true)
	velocity = Vector2.ZERO
	
	sprite.flip_h = false
	is_facing_right = true
	attack_hitbox.position.x = attack_hitbox.get_meta("original_x")
	sprite.play("idle")

func stop_fight():
	set_physics_process(false)
	velocity = Vector2.ZERO
	hide()

func _physics_process(delta):
	if is_hurt:
		velocity.x = move_toward(velocity.x, 0, speed)
		move_and_slide()
		return

	if not is_on_floor():
		velocity.y += gravity * delta

	var left_action = "L1" if player_id == 1 else "L2"
	var right_action = "D1" if player_id == 1 else "D2"
	var jump_action = "U1" if player_id == 1 else "U2"
	var attack_action = "R1" if player_id == 1 else "R2"

	if dash_cooldown <= 0:
		if Input.is_action_just_pressed(left_action):
			if Time.get_ticks_msec() - last_left_press_time < double_tap_threshold * 1000:
				perform_dash(-1) 
			last_left_press_time = Time.get_ticks_msec()
			
		if Input.is_action_just_pressed(right_action):
			if Time.get_ticks_msec() - last_right_press_time < double_tap_threshold * 1000:
				perform_dash(1) 
			last_right_press_time = Time.get_ticks_msec()

	if dash_cooldown > 0:
		dash_cooldown -= delta

	var direction = Input.get_axis(left_action, right_action)
	
	if direction != 0 and not is_attacking and dash_cooldown <= 0:
		velocity.x = direction * speed
		sprite.play("run")
		
		if direction > 0: 
			sprite.flip_h = false 
			is_facing_right = true
			attack_hitbox.position.x = attack_hitbox.get_meta("original_x")
		else: 
			sprite.flip_h = true 
			is_facing_right = false
			attack_hitbox.position.x = -attack_hitbox.get_meta("original_x")
			
	elif not is_attacking and dash_cooldown <= 0:
		velocity.x = move_toward(velocity.x, 0, speed * 10) 
		if is_on_floor():
			sprite.play("idle")

	if Input.is_action_just_pressed(jump_action) and is_on_floor():
		velocity.y = jump_force
		sprite.play("idle")

	if Input.is_action_just_pressed(attack_action) and not is_attacking and is_on_floor():
		perform_attack()

	move_and_slide()

func perform_attack():
	is_attacking = true
	velocity.x = 0 
	sprite.play("attack")
	attack_hitbox.monitoring = true
	
	await get_tree().create_timer(0.4).timeout
	
	attack_hitbox.monitoring = false
	is_attacking = false
	if is_on_floor():
		sprite.play("idle")

func perform_dash(direction):
	dash_cooldown = 0.6 
	if direction > 0:
		sprite.flip_h = false 
		is_facing_right = true
		attack_hitbox.position.x = attack_hitbox.get_meta("original_x")
	else:
		sprite.flip_h = true 
		is_facing_right = false
		attack_hitbox.position.x = -attack_hitbox.get_meta("original_x")
		
	velocity.x = direction * (speed * 2.5)
	sprite.play("idle") 

func take_damage(amount, knockback_dir):
	if player_id == 1:
		Global.p1_health = max(0, Global.p1_health - amount)
	else:
		Global.p2_health = max(0, Global.p2_health - amount)
		
	is_hurt = true
	is_attacking = false 
	sprite.play("hurt")
	velocity.x = knockback_dir * 300 
	velocity.y = -200 
	
	await get_tree().create_timer(0.4).timeout
	is_hurt = false
	if is_on_floor():
		sprite.play("idle")

func _on_attack_hitbox_area_entered(area):
	# --- HUGE DEBUG PRINT ---
	print("SWORD HIT: ", area.name, " | Groups: ", area.get_groups())
	
	# Look for the group instead of the name
	if area.is_in_group("hurtbox") and area.get_parent() != self:
		var damage_mult = Global.p1_damage_mult if player_id == 1 else Global.p2_damage_mult
		damage_mult = max(1.0, damage_mult) 
		
		var final_damage = 10.0 * damage_mult 
		var knockback = 1 if is_facing_right else -1
		
		print("Dealing Damage: ", final_damage)
		area.get_parent().take_damage(final_damage, knockback)
