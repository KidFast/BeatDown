extends Node2D

var is_fighting = false
var fight_timer = 0.0
const FIGHT_DURATION = 30.0

@onready var timer_label = get_parent().get_node("UI/TimerLabel") 

func start_fight():
	print("Fight Section: START_FIGHT() called!") # DEBUG
	is_fighting = true
	fight_timer = FIGHT_DURATION
	
	$P1_Fighter.start_fight()
	$P2_Fighter.start_fight()

func stop_fight():
	is_fighting = false
	$P1_Fighter.stop_fight()
	$P2_Fighter.stop_fight()

func _process(delta):
	if is_fighting:
		fight_timer -= delta
		if timer_label:
			timer_label.text = str(int(fight_timer))
			
		if Global.p1_health <= 0 or Global.p2_health <= 0:
			is_fighting = false
			get_parent().end_fight_phase()
