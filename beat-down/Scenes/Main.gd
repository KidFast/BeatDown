extends Node2D

@onready var camera = $Camera2D
@onready var rhythm_section = $RhythmSection 
@onready var fight_section = $FightingSection

@onready var rhythm_cam_point = $RhythmSection/CameraPoint
@onready var fight_cam_point = $FightingSection/CameraPoint
@onready var winner_label = $UI/Winner

var phase = "rhythm"
var phase_timer = 0.0
const RHYTHM_TIME = 30.0
const FIGHT_TIME = 30.0 

func _ready():
	winner_label.hide()
	if rhythm_cam_point:
		camera.global_position = rhythm_cam_point.global_position
	else:
		camera.global_position = Vector2(0, 0) 

	$Conductor.play_with_beat_offset(8)
	
	Global.p1_health = 100.0
	Global.p2_health = 100.0
	
	start_rhythm_phase()

func _process(delta):
	if $Conductor.playing:
		phase_timer += delta
		if phase == "rhythm" and phase_timer >= RHYTHM_TIME:
			end_rhythm_phase()
		elif phase == "fight" and phase_timer >= FIGHT_TIME:
			end_fight_phase()

# --- RHYTHM PHASE ---
func start_rhythm_phase():
	Global.is_fighting = false # ADDED
	phase = "rhythm"
	phase_timer = 0.0
	
	if rhythm_cam_point:
		camera.global_position = rhythm_cam_point.global_position
		
	rhythm_section.start_rhythm_game()
	fight_section.stop_fight()

func end_rhythm_phase():
	rhythm_section.stop_rhythm_game()
	
	if Global.p1_health <= 0 or Global.p2_health <= 0:
		trigger_game_over()
		return
	
	Global.p1_damage_mult = 1.0 + (rhythm_section.p1_max_combo * 0.05)
	Global.p2_damage_mult = 1.0 + (rhythm_section.p2_max_combo * 0.05)
	
	if rhythm_section.p1_score > rhythm_section.p2_score:
		Global.p1_match_wins += 1
	elif rhythm_section.p2_score > rhythm_section.p1_score:
		Global.p2_match_wins += 1
		
	start_fight_phase()

# --- FIGHT PHASE ---
func start_fight_phase():
	Global.is_fighting = true # ADDED
	phase = "fight"
	phase_timer = 0.0
	
	if fight_cam_point:
		var tween = create_tween()
		tween.tween_property(camera, "global_position", fight_cam_point.global_position, 1.0).set_trans(Tween.TRANS_SINE)
	
	fight_section.start_fight()

func end_fight_phase():
	fight_section.stop_fight()
	
	if Global.p1_health <= 0 or Global.p2_health <= 0:
		trigger_game_over()
		return
	
	if Global.p1_health > Global.p2_health:
		Global.p1_match_wins += 1
	elif Global.p2_health > Global.p1_health:
		Global.p2_match_wins += 1
		
	if Global.p1_match_wins >= 3 or Global.p2_match_wins >= 3:
		trigger_game_over()
	else:
		Global.current_round += 1
		if rhythm_cam_point:
			var tween = create_tween()
			tween.tween_property(camera, "global_position", rhythm_cam_point.global_position, 1.0).set_trans(Tween.TRANS_SINE)
			
		start_rhythm_phase()

# --- GAME OVER TRIGGER ---
func trigger_game_over():
	Global.is_fighting = false # ADDED
	rhythm_section.stop_rhythm_game()
	fight_section.stop_fight()
	$Conductor.stop()
	
	var winner = 1
	if Global.p1_health <= 0:
		winner = 2 
	elif Global.p2_health <= 0:
		winner = 1 
	elif Global.p2_match_wins >= 3:
		winner = 2 
	elif Global.p1_health < Global.p2_health:
		winner = 2 
		
	winner_label.text = "Player " + str(winner) + " won!"
	winner_label.show()
	print("GAME OVER! Player ", winner, " wins!")
