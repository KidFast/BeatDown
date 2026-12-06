extends AnimatedSprite2D


const TARGET_Y = 164
const SPAWN_Y = -16
const DIST_TO_TARGET = TARGET_Y - SPAWN_Y

# --- PLAYER 1 (Left Side) ---
const P1_LEFT_LANE_SPAWN      = Vector2(385, SPAWN_Y)
const P1_LEFT_TWO_LANE_SPAWN  = Vector2(420, SPAWN_Y)
const P1_RIGHT_TWO_LANE_SPAWN = Vector2(455, SPAWN_Y)
const P1_RIGHT_LANE_SPAWN     = Vector2(490, SPAWN_Y)

# --- PLAYER 2 (Right Side) ---
const P2_LEFT_LANE_SPAWN      = Vector2(675, SPAWN_Y)
const P2_LEFT_TWO_LANE_SPAWN  = Vector2(710, SPAWN_Y)
const P2_RIGHT_TWO_LANE_SPAWN = Vector2(745, SPAWN_Y)
const P2_RIGHT_LANE_SPAWN     = Vector2(780, SPAWN_Y)

var speed = 0
var hit = false

func _ready():
	pass
	
func _physics_process(delta):
	if !hit:
		position.y += speed * delta
		if position.y > 200:
			queue_free()
			get_parent().reset_combo()
	else:
		$Node2D.position.y -= speed * delta
		
func initialize(lane):
	if lane == 0:
		$AnimatedSprite.frame = 0
		position = P1_LEFT_LANE_SPAWN
		position = P2_LEFT_LANE_SPAWN
	elif lane == 1:
		$AnimatedSprite.frame = 1
		position = P1_LEFT_TWO_LANE_SPAWN
		position = P2_LEFT_TWO_LANE_SPAWN
	elif lane == 2:
		$AnimatedSprite.frame = 2
		position = P1_RIGHT_TWO_LANE_SPAWN
		position = P2_RIGHT_TWO_LANE_SPAWN
	elif lane == 3:
		$AnimatedSprite.frame = 3
		position = P1_RIGHT_LANE_SPAWN
		position = P2_RIGHT_LANE_SPAWN
	else:
		printerr("invald lane set for note: " + str(lane))
		return
		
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
		$Node2D/Label.text = "GREAT"
		$Node2D/Label.modulate = Color("997577")

func _on_Time_timeout():
	queue_free()
