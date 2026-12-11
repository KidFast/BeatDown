extends AnimatedSprite2D

var perfect = false
var good_area = false 
var okay = false
var current_note = null

@export var input = ""
@export var player_id = 1

func _unhandled_input(event):
	# Prevent rhythm inputs from registering during the fight phase
	if Global.is_fighting:
		return
	
	if event.is_action(input):
		if event.is_action_pressed(input, false):
			if current_note != null:
				if perfect:
					get_parent().get_parent().increment_score(player_id, 3)
					current_note.destroy(3)
				elif good_area:
					get_parent().get_parent().increment_score(player_id, 2)
					current_note.destroy(2)
				elif okay:
					get_parent().get_parent().increment_score(player_id, 1)
					current_note.destroy(1)
				_reset()
			else:
				get_parent().get_parent().increment_score(player_id, 0)
				
		if event.is_action_pressed(input):
			frame = 1
		elif event.is_action_released(input):
			$PushTimer.start()
			frame = 0
		else:
			frame = 0
			
func _on_PerfectArea_area_entered(area):
	if area.is_in_group("note"):
		perfect = true

func _on_PerfectArea_area_exited(area):
	if area.is_in_group("note"):
		perfect = false
		
func _on_GoodArea_area_entered(area):
	if area.is_in_group("note"):
		good_area = true

func _on_GoodArea_area_exited(area):
	if area.is_in_group("note"):
		good_area = false
		
func _on_OkayArea_area_entered(area):
	if area.is_in_group("note"):
		okay = true
		current_note = area

func _on_OkayArea_area_exited(area):
	if area.is_in_group("note"):
		okay = false
		current_note = null
		
func _on_push_timer_timeout(): 
	frame = 0
	
func _reset():
	current_note = null
	perfect = false
	good_area = false
	okay = false
