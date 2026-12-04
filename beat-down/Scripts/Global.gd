extends Node2D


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
