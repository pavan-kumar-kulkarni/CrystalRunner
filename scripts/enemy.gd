extends CharacterBody2D
## Enemy AI — patrols randomly until the player is within detection range,
## then chases. Speeds up via `increase_difficulty()` called by game manager.

@export var speed: float = 150.0
@export var contact_damage: int = 1
@export var attack_cooldown: float = 1.0
@export var attack_range: float = 50.0
@export var detection_range: float = 500.0

# ── Internal state ─────────────────────────────────────
var player: CharacterBody2D
var _cooldown_timer: float = 0.0
var _patrol_dir: Vector2 = Vector2.ZERO
var _patrol_timer: float = 0.0
var _base_speed: float

enum State { PATROL, CHASE }
var _state: State = State.PATROL

func _ready() -> void:
	_base_speed = speed
	_try_find_player()
	_pick_patrol_direction()

func _try_find_player() -> void:
	player = get_tree().get_first_node_in_group("player") as CharacterBody2D

func _pick_patrol_direction() -> void:
	_patrol_dir = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)).normalized()
	_patrol_timer = randf_range(1.5, 3.5)

func _physics_process(delta: float) -> void:
	if _cooldown_timer > 0.0:
		_cooldown_timer -= delta

	if player == null or not is_instance_valid(player):
		_try_find_player()
		if player == null:
			_do_patrol(delta)
			return

	if player.has_method("is_alive") and not player.is_alive():
		velocity = velocity.move_toward(Vector2.ZERO, 400.0 * delta)
		move_and_slide()
		return

	var to_player: Vector2 = player.global_position - global_position
	var dist: float = to_player.length()

	# State transition
	if dist <= detection_range:
		_state = State.CHASE
	elif _state == State.CHASE and dist > detection_range * 1.3:
		_state = State.PATROL
		_pick_patrol_direction()

	match _state:
		State.PATROL:
			_do_patrol(delta)
		State.CHASE:
			_do_chase(delta, to_player)

	# Contact damage check
	var dist_after: float = (player.global_position - global_position).length()
	if dist_after <= attack_range and _cooldown_timer <= 0.0:
		if player.has_method("take_damage"):
			player.take_damage(contact_damage)
			_cooldown_timer = attack_cooldown

func _do_patrol(delta: float) -> void:
	_patrol_timer -= delta
	if _patrol_timer <= 0.0:
		_pick_patrol_direction()
	velocity = velocity.move_toward(_patrol_dir * speed * 0.4, 600.0 * delta)
	move_and_slide()

func _do_chase(delta: float, to_player: Vector2) -> void:
	if to_player.length() > 1.0:
		velocity = velocity.move_toward(to_player.normalized() * speed, 900.0 * delta)
	else:
		velocity = velocity.move_toward(Vector2.ZERO, 600.0 * delta)
	move_and_slide()

## Called by the game manager after each crystal is collected.
func increase_difficulty(factor: float) -> void:
	speed = _base_speed * factor
