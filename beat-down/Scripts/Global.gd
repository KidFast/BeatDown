extends Node # Changed from Node2D

var p1_match_wins = 0
var p2_match_wins = 0
var current_round = 1

# Health & Multipliers
var p1_health = 100.0
var p2_health = 100.0
var p1_damage_mult = 1.0
var p2_damage_mult = 1.0

var is_fighting = false

var score = 0
var combo = 0
var great = 0
var good = 0
var okay = 0
var missed = 0
var grade = "NA"

func set_score(new):
	score = new
	if score > 250000:
		grade = "S"
	elif score > 150000:
		grade = "A"
	elif score > 100000:
		grade = "B"
	elif score > 50000:
		grade = "C"
	elif score > 25000:
		grade = "D"
	else:
		grade = "F"
