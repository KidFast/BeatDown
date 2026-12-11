extends Area2D

# --- Y POSITIONS ---
const TARGET_Y = 300 # Adjust this to match your arrows!
const SPAWN_Y = -400 
const DIST_TO_TARGET = TARGET_Y - SPAWN_Y

# --- X COORDINATES ---
const P1_LANE_0_SPAWN = Vector2(-420, SPAWN_Y)
const P1_LANE_1_SPAWN = Vector2(-344, SPAWN_Y)
const P1_LANE_2_SPAWN = Vector2(-250, SPAWN_Y)
const P1_LANE_3_SPAWN = Vector2(-165, SPAWN_Y)

const P2_LANE_0_SPAWN = Vector2(116, SPAWN_Y)
const P2_LANE_1_SPAWN = Vector2(185, SPAWN_Y)
const P2_LANE_2_SPAWN = Vector2(277, SPAWN_Y)
const P2_LANE_3_SPAWN = Vector2(370, SPAWN_Y)

var speed = 0
var hit = false
var assigned_player = 1 # ADDED: Tracks who this note belongs to

func _physics_process(delta):
	if !hit:
		position.y += speed * delta
		# If it falls off the bottom of the screen...
		if position.y > TARGET_Y + 100: 
			# ADDED: Trigger a miss for the player who owns this note
			get_parent().increment_score(assigned_player, 0)
			queue_free()
	else:
		$Node2D.position.y -= speed * delta
		
func initialize(lane, player):
	$AnimatedSprite2D.stop() 
	$AnimatedSprite2D.frame = lane 
	assigned_player = player # ADDED: Assign the player

	if player == 1:
		if lane == 0: position = P1_LANE_0_SPAWN
		elif lane == 1: position = P1_LANE_1_SPAWN
		elif lane == 2: position = P1_LANE_2_SPAWN
		elif lane == 3: position = P1_LANE_3_SPAWN
	elif player == 2:
		if lane == 0: position = P2_LANE_0_SPAWN
		elif lane == 1: position = P2_LANE_1_SPAWN
		elif lane == 2: position = P2_LANE_2_SPAWN
		elif lane == 3: position = P2_LANE_3_SPAWN

	speed = DIST_TO_TARGET / 2.0
	
func destroy(score):
	$CPUParticles2D.emitting = true
	$AnimatedSprite2D.visible = false 
	$Timer.start() 
	hit = true 
	
	if score == 3:
		$Node2D/Label.text = "GREAT"
		$Node2D/Label.modulate = Color("f6d6bd")
	elif score == 2:
		$Node2D/Label.text = "GOOD"
		$Node2D/Label.modulate = Color("c3a38a")
	elif score == 1:
		$Node2D/Label.text = "OKAY" 
		$Node2D/Label.modulate = Color("997577")

func _on_Timer_timeout():
	queue_free()
