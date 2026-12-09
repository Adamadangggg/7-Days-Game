extends Area2D
## حمض: يتناثر عند سقوط اللاعب، ثم يغطس ويختفي، وتُعاد المرحلة.
## يحتاج عقدة ابن اسمها Liquid من نوع ColorRect عليها ShaderMaterial (acid.gdshader).

@export var sink_distance: float = 60.0   # مقدار غطس اللاعب بالبكسل
@export var sink_time: float = 0.7

var _hit: bool = false

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if _hit or not (body is CharacterBody2D):
		return
	_hit = true

	# نوقف تحكم اللاعب
	body.set_physics_process(false)
	if "velocity" in body:
		body.velocity = Vector2.ZERO

	_splash(body.global_position)

	# يغطس ويتلاشى
	var tween := create_tween().set_parallel(true)
	tween.tween_property(body, "global_position:y", body.global_position.y + sink_distance, sink_time)
	tween.tween_property(body, "modulate:a", 0.0, sink_time)
	await tween.finished

	get_tree().reload_current_scene()

func _splash(pos: Vector2) -> void:
	var p := CPUParticles2D.new()
	p.one_shot = true
	p.amount = 28
	p.lifetime = 0.7
	p.explosiveness = 1.0
	p.direction = Vector2.UP
	p.spread = 55.0
	p.initial_velocity_min = 120.0
	p.initial_velocity_max = 280.0
	p.gravity = Vector2(0, 700)
	p.scale_amount_min = 2.0
	p.scale_amount_max = 4.0
	p.color = Color(0.7, 1.0, 0.25)
	add_child(p)
	p.global_position = pos
	p.emitting = true
