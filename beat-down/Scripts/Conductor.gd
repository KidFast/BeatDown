extends AudioStreamPlayer

@export var bpm := 94
@export var measures := 4


var song_position = 0.0
var song_position_in_beats = 1
var sec_per_beat = 60.0 / bpm
var last_reported_beat = 0
var beats_before_start = 0
var measur = 1

var closest = 0
var time_off_beat = 0.0

signal beat(position)
signal measure(position)



# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	sec_per_beat = 60.0 / bpm


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(_delta):
	if playing:
			song_position = get_playback_position() + AudioServer.get_time_since_last_mix()
			song_position -= AudioServer.get_output_latency()
			
			song_position_in_beats = int(floor(song_position / sec_per_beat)) + beats_before_start
			_report_beat()

func _report_beat():
	if last_reported_beat < song_position_in_beats:
		if measur > measures:
			measur = 1
		emit_signal("beat", song_position_in_beats)
		emit_signal("measure", measur)
		last_reported_beat = song_position_in_beats
		measur += 1
		
func play_with_beat_offset(num):
	beats_before_start = num
	$StartTimer.wait_time = sec_per_beat
	$StartTimer.start()
	
func closest_beat(nth):
	closest = int(round((song_position / sec_per_beat) / nth) * nth)
	time_off_beat = abs(closest * sec_per_beat - song_position)
	return Vector2(closest, time_off_beat)

func play_from_beat (beat, offset):
	play()
	seek(beat * sec_per_beat)
	beats_before_start = offset
	
	var i = 1
	while i < beats_before_start:
		measur += 1
		if measur > measures:
			measur = 1
		i += 1


func _on_start_timer_timeout() -> void:
	song_position_in_beats += 1
	if song_position_in_beats < beats_before_start - 1:
		$StartTimer.start()
	elif song_position_in_beats == beats_before_start - 1:
		$StartTimer.wait_time = sec_per_beat - (AudioServer.get_time_to_next_mix() + AudioServer.get_output_latency())
		
		$StartTimer.start()
	else:
		play()
		$StartTimer.wait_time = sec_per_beat
		
		last_reported_beat = song_position_in_beats
		
	_report_beat()
