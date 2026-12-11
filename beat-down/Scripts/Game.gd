extends Node2D

# --- P1 Stats ---
var p1_score = 0
var p1_combo = 0
var p1_max_combo = 0
var p1_great = 0
var p1_good = 0
var p1_okay = 0
var p1_missed = 0

# --- P2 Stats ---
var p2_score = 0
var p2_combo = 0
var p2_max_combo = 0
var p2_great = 0
var p2_good = 0
var p2_okay = 0
var p2_missed = 0

# --- Spawning Variables ---
var can_spawn = true
var spawn_timer = 0.0
const SPAWN_INTERVAL = 1.0 
var phase_time = 0.0

var note = load("res://Scenes/note.tscn")
var instance

# --- UI PATHS ---
@onready var p1_label = get_parent().get_node("UI/P1Label")
@onready var p1_combo_label = get_parent().get_node("UI/P1Combo")
@onready var p2_label = get_parent().get_node("UI/P2Label2")
@onready var p2_combo_label = get_parent().get_node("UI/P2Combo2")

@onready var p1_fill = get_parent().get_node("UI/P1HealthBar/Fill")
@onready var p2_fill = get_parent().get_node("UI/P2HealthBar/Fill")
const MAX_HEALTH_FRAMES = 7 # CHANGED: Based on your screenshot (0 to 7)

@onready var conductor = get_parent().get_node("Conductor")

func _ready():
	update_labels()
	update_health_ui()
	randomize()

func _process(delta):
	update_health_ui() # Constantly refreshes health bar

	if can_spawn and conductor.playing:
		phase_time += delta
		spawn_timer += delta
		
		if spawn_timer >= SPAWN_INTERVAL:
			spawn_timer -= SPAWN_INTERVAL
			
			var notes_to_spawn = 1
			if phase_time > 10.0 and phase_time < 20.0:
				notes_to_spawn = randi_range(1, 2)
			elif phase_time >= 20.0:
				notes_to_spawn = randi_range(1, 3)
				
			_spawn_notes(notes_to_spawn)

func start_rhythm_game():
	can_spawn = true
	p1_score = 0; p1_combo = 0; p1_max_combo = 0; p1_great = 0; p1_good = 0; p1_okay = 0; p1_missed = 0
	p2_score = 0; p2_combo = 0; p2_max_combo = 0; p2_great = 0; p2_good = 0; p2_okay = 0; p2_missed = 0
	phase_time = 0.0
	spawn_timer = 0.0
	update_labels()
	update_health_ui()

func stop_rhythm_game():
	can_spawn = false
	for child in get_children():
		if child.is_in_group("note"):
			child.queue_free()

func increment_score(player_id, by):
	if player_id == 1:
		_process_score(1, by)
	elif player_id == 2:
		_process_score(2, by)
	update_labels()
	update_health_ui() # ADDED: Instantly update UI on hit or miss

func _process_score(player_id, by):
	var combo = p1_combo if player_id == 1 else p2_combo
	
	if by > 0:
		combo += 1
	else:
		combo = 0
		# DEDUCT HEALTH ON MISS
		if player_id == 1:
			Global.p1_health = max(0, Global.p1_health - 2)
		else:
			Global.p2_health = max(0, Global.p2_health - 2)
		
		# End game immediately if health hits 0
		if Global.p1_health <= 0 or Global.p2_health <= 0:
			get_parent().trigger_game_over()
	
	if by == 3:
		if player_id == 1: p1_great += 1
		else: p2_great += 1
	elif by == 2:
		if player_id == 1: p1_good += 1
		else: p2_good += 1
	elif by == 1:
		if player_id == 1: p1_okay += 1
		else: p2_okay += 1
	else:
		if player_id == 1: p1_missed += 1
		else: p2_missed += 1
	
	var score_add = by * combo
	
	if player_id == 1:
		p1_combo = combo
		p1_score += score_add
		if p1_combo > p1_max_combo: p1_max_combo = p1_combo
	else:
		p2_combo = combo
		p2_score += score_add
		if p2_combo > p2_max_combo: p2_max_combo = p2_combo

func update_labels():
	p1_label.text = str(p1_score)
	p1_combo_label.text = str(p1_combo) + " combo!" if p1_combo > 0 else ""
	p2_label.text = str(p2_score)
	p2_combo_label.text = str(p2_combo) + " combo!" if p2_combo > 0 else ""

func update_health_ui():
	# 100 health = frame 7. 0 health = frame 0.
	var p1_percent = clamp(Global.p1_health / 100.0, 0.0, 1.0)
	p1_fill.frame = int(p1_percent * MAX_HEALTH_FRAMES)
	
	var p2_percent = clamp(Global.p2_health / 100.0, 0.0, 1.0)
	p2_fill.frame = int(p2_percent * MAX_HEALTH_FRAMES)

func _spawn_notes(to_spawn):
	var available_lanes = [0, 1, 2, 3]
	available_lanes.shuffle()
	
	for i in range(to_spawn):
		var lane = available_lanes[i % 4] 
		var player = randi() % 2 + 1 
		
		if to_spawn >= 2:
			player = (i % 2) + 1 # Force one to P1 and one to P2
			
		instance = note.instantiate()
		instance.initialize(lane, player)
		add_child(instance)
