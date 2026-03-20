extends Node2D
## Game manager — handles UI, score, timer, difficulty scaling, audio,
## win / lose conditions, and restart logic.

# ── UI references ──────────────────────────────────────
@onready var title_label: Label = $UI/TitleLabel
@onready var progress_label: Label = $UI/ProgressLabel
@onready var health_label: Label = $UI/HealthLabel
@onready var timer_label: Label = $UI/TimerLabel
@onready var win_label: Label = $UI/WinLabel
@onready var lose_label: Label = $UI/LoseLabel
@onready var hint_label: Label = $UI/HintLabel
@onready var win_panel: ColorRect = $UI/WinPanel
@onready var lose_panel: ColorRect = $UI/LosePanel

# ── Scene references ───────────────────────────────────
@onready var collectibles_node: Node2D = $Arena/Collectibles
@onready var enemies_node: Node2D = $Arena/Enemies
@onready var player: Node = $Player

# ── Audio references ───────────────────────────────────
@onready var bg_music: AudioStreamPlayer = $BGMusic
@onready var sfx_collect: AudioStreamPlayer = $SFXCollect
@onready var sfx_win: AudioStreamPlayer = $SFXWin
@onready var sfx_lose: AudioStreamPlayer = $SFXLose
@onready var sfx_hit: AudioStreamPlayer = $SFXHit

# ── Game state ─────────────────────────────────────────
var total_crystals: int = 0
var collected_count: int = 0
var game_won: bool = false
var game_lost: bool = false
var elapsed_time: float = 0.0
var _health_initialized: bool = false

# ── Difficulty scaling ─────────────────────────────────
## Enemies get this much faster per crystal collected (multiplicative).
const DIFFICULTY_STEP: float = 0.08

func _ready() -> void:
	print("Crystal Runner started")

	# Connect player signals
	if player.has_signal("health_changed"):
		player.health_changed.connect(_on_health_changed)
	if player.has_signal("died"):
		player.died.connect(_on_player_died)
	if player.has_signal("damaged"):
		player.damaged.connect(_on_player_damaged)

	_connect_collectibles()
	_refresh_progress()
	_refresh_health_display()

	win_label.text = ""
	lose_label.text = ""
	hint_label.text = "Collect all 💎 crystals — avoid the 💀 skulls!"
	timer_label.text = "⏱ 0.0 s"

	_load_audio()

	if DisplayServer.get_name() == "headless":
		get_tree().quit()

func _process(delta: float) -> void:
	if game_won or game_lost:
		return
	elapsed_time += delta
	timer_label.text = "⏱ %.1f s" % elapsed_time

# ── Collectibles ───────────────────────────────────────
func _connect_collectibles() -> void:
	var children: Array[Node] = collectibles_node.get_children()
	total_crystals = children.size()
	for c: Node in children:
		if c.has_signal("collected"):
			c.collected.connect(_on_crystal_collected)

func _on_crystal_collected() -> void:
	if game_lost or game_won:
		return

	collected_count += 1
	_refresh_progress()
	_play(sfx_collect)

	# Scale enemy difficulty
	var factor: float = 1.0 + collected_count * DIFFICULTY_STEP
	for enemy: Node in enemies_node.get_children():
		if enemy.has_method("increase_difficulty"):
			enemy.increase_difficulty(factor)

	if collected_count >= total_crystals:
		_win()

# ── Health & damage ────────────────────────────────────
func _on_health_changed(current: int, maximum: int) -> void:
	_refresh_health_display()
	_health_initialized = true

func _on_player_damaged() -> void:
	_play(sfx_hit)

func _refresh_health_display() -> void:
	if not player.has_method("get_current_health"):
		return
	var hp: int = player.get_current_health()
	var mx: int = player.get_max_health()
	var hearts: String = "❤️".repeat(hp) + "🖤".repeat(mx - hp)
	health_label.text = hearts

func _refresh_progress() -> void:
	progress_label.text = "💎 %d / %d" % [collected_count, total_crystals]

# ── Win / Lose ─────────────────────────────────────────
func _win() -> void:
	game_won = true
	win_panel.visible = true
	win_label.text = "🎉 YOU WIN! All crystals collected in %.1f s" % elapsed_time
	lose_label.text = ""
	hint_label.text = "Press  R  to play again"
	bg_music.stop()
	_play(sfx_win)
	_freeze_enemies()
	if player.has_method("set_movement_enabled"):
		player.set_movement_enabled(false)

func _on_player_died() -> void:
	if game_won:
		return
	game_lost = true
	lose_panel.visible = true
	lose_label.text = "💀 DEFEATED!  You collected %d / %d crystals" % [collected_count, total_crystals]
	win_label.text = ""
	hint_label.text = "Press  R  to try again"
	bg_music.stop()
	_play(sfx_lose)
	_freeze_enemies()
	if player.has_method("set_movement_enabled"):
		player.set_movement_enabled(false)

func _freeze_enemies() -> void:
	for enemy: Node in enemies_node.get_children():
		enemy.set_physics_process(false)

# ── Audio ──────────────────────────────────────────────
func _load_audio() -> void:
	var map: Dictionary = {
		bg_music: "res://audio/bg_music.wav",
		sfx_collect: "res://audio/collect.wav",
		sfx_win: "res://audio/win.wav",
		sfx_lose: "res://audio/lose.wav",
		sfx_hit: "res://audio/hit.wav",
	}
	for node: AudioStreamPlayer in map:
		var path: String = map[node]
		if ResourceLoader.exists(path):
			node.stream = load(path)
	if bg_music.stream:
		bg_music.play()
		bg_music.finished.connect(func(): bg_music.play())

func _play(player_node: AudioStreamPlayer) -> void:
	if player_node.stream:
		player_node.play()

# ── Restart ────────────────────────────────────────────
func _input(event: InputEvent) -> void:
	if not (game_lost or game_won):
		return
	if event.is_action_pressed("ui_accept"):
		get_tree().reload_current_scene()
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode in [KEY_R, KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
			get_tree().reload_current_scene()
