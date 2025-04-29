class_name AudioBufferPlayer extends AudioStreamPlayer3D

var cur_frame := 0

var playback: AudioStreamGeneratorPlayback
var cur_buffer: PackedFloat32Array

signal playback_finished


func _ready() -> void:
	playback = get_stream_playback()


func _process(_delta: float) -> void:
	if cur_frame < cur_buffer.size():
		_fill_buffer()


func _fill_buffer() -> void:
	var to_fill = playback.get_frames_available()

	while to_fill > 0:
		if cur_frame >= cur_buffer.size():
			break

		playback.push_frame(Vector2.ONE * cur_buffer[cur_frame])
		cur_frame += 1
		to_fill -= 1

	# playing the rest of the buffer takes around 1 second
	if cur_frame >= cur_buffer.size():
		await get_tree().create_timer(1.0).timeout
		playback_finished.emit()


func set_buffer(buffer: PackedFloat32Array) -> void:
	cur_buffer = buffer
	cur_frame = 0
