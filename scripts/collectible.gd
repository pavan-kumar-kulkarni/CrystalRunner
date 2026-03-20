extends Area2D
## Crystal collectible — bobs up/down and pulses scale to look alive.

signal collected

@onready var body: Label = $Body

var _time: float = 0.0
var _bob_speed: float
var _bob_height: float
var _start_y: float

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	_bob_speed = randf_range(2.0, 3.5)
	_bob_height = randf_range(4.0, 7.0)
	_start_y = body.position.y
	# Randomize starting phase so crystals don't all bob in sync
	_time = randf_range(0.0, TAU)

func _process(delta: float) -> void:
	_time += delta
	body.position.y = _start_y + sin(_time * _bob_speed) * _bob_height
	var s: float = 1.0 + sin(_time * _bob_speed * 1.5) * 0.08
	body.scale = Vector2(s, s)

func _on_body_entered(incoming_body: Node) -> void:
	if incoming_body is CharacterBody2D and incoming_body.name == "Player":
		collected.emit()
		queue_free()
