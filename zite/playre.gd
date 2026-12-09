extends CharacterBody2D
## Player controller 2D (Platformer) — Godot 4.x
## A/D أو الأسهم < > : الحركة   |   Space أو W أو ↑ : القفز   |   Shift : الجري

@export var speed: float =300.0
@export var sprint_speed: float = 380.0
@export var acceleration: float = 2200.0
@export var friction: float = 2600.0
@export var jump_velocity: float = -600.0
@export var gravity: float = 1500.0
@export var max_fall_speed: float = 1200.0

@export var coyote_time: float = 0.12
@export var jump_buffer: float = 0.12

@export var max_air_jumps: int = 1          # عدد القفزات الإضافية في الهواء (1 = دبل جامب)
@export var air_jump_velocity: float = -460.0

var _coyote: float = 0.0
var _buffer: float = 0.0
var _air_jumps: int = 0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

const ACTIONS := {
	"move_left":  [KEY_A, KEY_LEFT],
	"move_right": [KEY_D, KEY_RIGHT],
	"sprint":     [KEY_SHIFT],
	"jump":       [KEY_SPACE, KEY_W, KEY_UP],
}
var spawn_position: Vector2

func _ready() -> void:
	_setup_input_map()
	var spawn := get_tree().get_first_node_in_group("spawn_point")
	if spawn:
		spawn_position = spawn.global_position
		global_position = spawn_position
	else:
		spawn_position = global_position

func respawn() -> void:
	global_position = spawn_position
	velocity = Vector2.ZERO
	# هنا أعد الصحة والطاقة إلى القيم الكاملة

func _setup_input_map() -> void:
	for action_name: String in ACTIONS.keys():
		if not InputMap.has_action(action_name):
			InputMap.add_action(action_name)
		for key: Key in ACTIONS[action_name]:
			# نضيف الزر بنوعين (physical و logical) ليعمل على كل الأجهزة
			var ev_phys := InputEventKey.new()
			ev_phys.physical_keycode = key
			InputMap.action_add_event(action_name, ev_phys)

			var ev_logic := InputEventKey.new()
			ev_logic.keycode = key
			InputMap.action_add_event(action_name, ev_logic)

func _physics_process(delta: float) -> void:
	# الجاذبية
	if not is_on_floor():
		velocity.y += gravity * delta
		velocity.y = minf(velocity.y, max_fall_speed)
	elif velocity.y > 0.0:
		velocity.y = 0.0

	# Coyote time
	if is_on_floor():
		_coyote = coyote_time
		_air_jumps = max_air_jumps
	else:
		_coyote = maxf(_coyote - delta, 0.0)

	# Jump buffer
	if Input.is_action_just_pressed("jump"):
		_buffer = jump_buffer
	else:
		_buffer = maxf(_buffer - delta, 0.0)

	# القفز
	if _buffer > 0.0 and _coyote > 0.0:
		velocity.y = jump_velocity
		_buffer = 0.0
		_coyote = 0.0
	# القفزة الثانية في الهواء (دبل جامب)
	elif Input.is_action_just_pressed("jump") and _air_jumps > 0 and not is_on_floor():
		velocity.y = air_jump_velocity
		_air_jumps -= 1
		_buffer = 0.0

	# قفزة أقصر عند ترك الزر
	if Input.is_action_just_released("jump") and velocity.y < 0.0:
		velocity.y *= 0.45

	# الحركة الأفقية
	var dir: float = Input.get_axis("move_left", "move_right")

	# حل احتياطي مباشر إذا لم يعمل InputMap
	if dir == 0.0:
		dir = float(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT)) \
			- float(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT))

	var is_sprinting: bool = Input.is_action_pressed("sprint") or Input.is_key_pressed(KEY_SHIFT)
	var current_speed: float = sprint_speed if is_sprinting else speed
	var target_vx: float = dir * current_speed

	if dir != 0.0:
		velocity.x = move_toward(velocity.x, target_vx, acceleration * delta)
		if sprite:
			sprite.flip_h = dir < 0.0
	else:
		velocity.x = move_toward(velocity.x, 0.0, friction * delta)

	# للتشخيص: أزل # من السطر التالي لترى القيم في نافذة Output


	move_and_slide()
	_update_animation(dir, is_sprinting)

func _update_animation(dir: float, is_sprinting: bool) -> void:
	if sprite == null:
		return

	if not is_on_floor():
		# في الهواء: نثبّت أنيميشن القفز ونختار الإطار حسب اتجاه الحركة
		sprite.animation = "jump"
		sprite.stop()
		sprite.frame = 0 if velocity.y < 0.0 else 1
		return

	# على الأرض
	if absf(velocity.x) > 10.0 and dir != 0.0:
		sprite.speed_scale = 1.6 if is_sprinting else 1.0
		if sprite.animation != "ran" or not sprite.is_playing():
			sprite.play("ran")
	else:
		sprite.speed_scale = 1.0
		if sprite.animation != "idle" or not sprite.is_playing():
			sprite.play("idle")
