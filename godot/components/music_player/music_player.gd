extends AudioStreamPlayer

@export var min_wait_time := 5.0
@export var max_wait_time := 15.0
@export var min_play_duration := 1.0
@export var max_play_duration := 5.0

@onready var play_timer: Timer = $PlayTimer
@onready var cooldown_timer: Timer = $CooldownTimer

var audio_len: float


func _ready() -> void:
	audio_len = stream.get_length()

	play_timer.timeout.connect(_on_play_timeout)
	cooldown_timer.timeout.connect(_on_cooldown_timeout)

	start_playing()


func start_playing() -> void:
	play_timer.wait_time = _get_random_play_duration()
	play_timer.start()
	play(_get_random_play_position())


func _on_play_timeout() -> void:
	stop()
	cooldown_timer.wait_time = _get_random_wait_time()
	cooldown_timer.start()


func _on_cooldown_timeout() -> void:
	start_playing()


func _get_random_play_position() -> float:
	return randf_range(0.0, audio_len - max_play_duration)


func _get_random_play_duration() -> float:
	return randf_range(min_play_duration, max_play_duration)


func _get_random_wait_time() -> float:
	return randf_range(min_wait_time, max_wait_time)
