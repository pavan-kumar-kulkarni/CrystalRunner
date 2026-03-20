extends CharacterBody2D
## Player controller — health system, invulnerability blink, screen-shake,
## smooth acceleration / deceleration, and public API for game manager.

signal health_changed(current: int, maximum: int)
signal died
signal damaged

# ── Nodes ──────────────────────────────────────────────
@onready var body: Label = $Body
@onready var camera: Camera2D = $Camera2D

# ── Movement ───────────────────────────────────────────
@export var max_speed: float = 320.0
@export var acceleration: float = 1800.0
@export var friction: float = 2400.0

# ── Health ─────────────────────────────────────────────
@export var max_health: int = 3
var current_health: int

# ── Invulnerability ────────────────────────────────────
@export var invulnerable_duration: float = 1.0
var _invulnerable_timer: float = 0.0
var _blink_timer: float = 0.0
const BLINK_RATE: float = 0.08

# ── Screen shake ───────────────────────────────────────
var _shake_timer: float = 0.0
var _shake_intensity: float = 0.0
const SHAKE_DECAY: float = 8.0

# ── State ──────────────────────────────────────────────
var can_move: bool = true

func _ready() -> void:
	add_to_group("player")
	current_health = max_health
	body.modulate = Color.WHITE
	health_changed.emit(current_health, max_health)

func _physics_process(delta: float) -> void:
	_tick_invulnerability(delta)
	_tick_screen_shake(delta)
	_tick_movement(delta)

# ── Movement ───────────────────────────────────────────
func _tick_movement(delta: float) -> void:
	if not can_move:
		velocity = velocity.move_toward(Vector2.ZERO, friction * delta)
		move_and_slide()
		return

	var input_dir := Vector2(
		Input.get_action_strength("ui_right") - Input.get_action_strength("ui_left"),
		Input.get_action_strength("ui_down") - Input.get_action_strength("ui_up")
	)
	if input_dir.length() > 1.0:
		input_dir = input_dir.normalized()

	if input_dir.length() > 0.01:
		velocity = velocity.move_toward(input_dir * max_speed, acceleration * delta)
	else:
		velocity = velocity.move_toward(Vector2.ZERO, friction * delta)

	move_and_slide()

# ── Invulnerability blink ──────────────────────────────
func _tick_invulnerability(delta: float) -> void:
	if _invulnerable_timer <= 0.0:
		return
	_invulnerable_timer -= delta
	_blink_timer -= delta

	if _blink_timer <= 0.0:
		_blink_timer = BLINK_RATE
		body.modulate.a = 0.15 if body.modulate.a > 0.5 else 1.0

	if _invulnerable_timer <= 0.0 and current_health > 0:
		body.modulate = Color.WHITE

# ── Screen shake ───────────────────────────────────────
func _tick_screen_shake(delta: float) -> void:
	if _shake_timer <= 0.0:
		camera.offset = Vector2.ZERO
		return
	_shake_timer -= delta
	_shake_intensity = lerpf(_shake_intensity, 0.0, SHAKE_DECAY * delta)
	camera.offset = Vector2(
		randf_range(-_shake_intensity, _shake_intensity),
		randf_range(-_shake_intensity, _shake_intensity)
	)

func _start_shake(intensity: float, duration: float) -> void:
	_shake_intensity = intensity
	_shake_timer = duration

# ── Damage ─────────────────────────────────────────────
func take_damage(amount: int = 1) -> void:
	if amount <= 0 or current_health <= 0 or _invulnerable_timer > 0.0:
		return

	current_health = maxi(0, current_health - amount)
	_invulnerable_timer = invulnerable_duration
	_blink_timer = 0.0
	_start_shake(7.0, 0.35)
	damaged.emit()
	health_changed.emit(current_health, max_health)

	if current_health == 0:
		_die()

func _die() -> void:
	can_move = false
	velocity = Vector2.ZERO
	body.modulate = Color(0.4, 0.4, 0.4, 1.0)
	_invulnerable_timer = 0.0
	died.emit()

# ── Public API ─────────────────────────────────────────
func is_alive() -> bool:
	return current_health > 0

func get_current_health() -> int:
	return current_health

func get_max_health() -> int:
	return max_health

func set_movement_enabled(enabled: bool) -> void:
	can_move = enabled
	if not can_move:
		velocity = Vector2.ZERO
