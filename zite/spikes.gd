extends Area2D
## أشواك: إذا لمسها اللاعب تُعاد المرحلة من البداية.

@export var restart_delay: float = 0.3   # تأخير بسيط قبل الإعادة (0 = فوري)

var _hit: bool = false

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if _hit or not (body is CharacterBody2D):
		return
	_hit = true

	# نوقف تحكم اللاعب أثناء التأخير
	body.set_physics_process(false)

	if restart_delay > 0.0:
		await get_tree().create_timer(restart_delay).timeout
	get_tree().reload_current_scene()
