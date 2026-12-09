extends Area2D
## ماء الانتقال: عند سقوط اللاعب يتناثر الرذاذ ويتموّج الماء، ثم يغطس اللاعب
## وتظلم الشاشة وينتقل للمرحلة التالية.
## يحتاج عقدة ابن اسمها Liquid من نوع ColorRect عليها ShaderMaterial (water.gdshader).

@export_file("*.tscn") var next_scene: String   # اختر مشهد المرحلة التالية من Inspector
@export var sink_distance: float = 120.0        # مقدار غطس اللاعب بالبكسل
@export var fade_time: float = 0.8

var _done: bool = false
var _liquid: ColorRect
var _mat: ShaderMaterial

func _ready() -> void:
	body_entered.connect(_on_body_entered)

	# نعمل نسخة مستقلة من الـMaterial ليكون التموّج خاصاً بهذه البركة
	_liquid = get_node_or_null("Liquid") as ColorRect
	if _liquid and _liquid.material is ShaderMaterial:
		_mat = (_liquid.material as ShaderMaterial).duplicate() as ShaderMaterial
		_liquid.material = _mat

func _on_body_entered(body: Node2D) -> void:
	if _done or not (body is CharacterBody2D):
		return

	# نتحقق من المشهد التالي قبل أن يغطس اللاعب أو تظلم الشاشة
	if next_scene.is_empty() or not ResourceLoader.exists(next_scene):
		push_error("water_transition: next_scene غير محدد أو المسار غير صحيح: '%s'" % next_scene)
		return

	_done = true

	# نوقف تحكم اللاعب ونتركه يغطس بهدوء
	body.set_physics_process(false)
	if "velocity" in body:
		body.velocity = Vector2.ZERO

	_splash(body.global_position)
	_ripple(body.global_position)

	# شاشة سوداء تظهر تدريجياً فوق كل شيء
	var layer := CanvasLayer.new()
	layer.layer = 100
	var fade := ColorRect.new()
	fade.color = Color(0, 0, 0, 0)
	fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(fade)
	get_tree().root.add_child(layer)

	var tween := create_tween().set_parallel(true)
	tween.tween_property(body, "global_position:y", body.global_position.y + sink_distance, fade_time)
	tween.tween_property(fade, "color:a", 1.0, fade_time)
	await tween.finished

	get_tree().change_scene_to_file(next_scene)
	layer.queue_free()

# تموّج ينتشر على سطح الماء من مكان السقوط
func _ripple(pos: Vector2) -> void:
	if _mat == null or _liquid == null:
		return
	var local_pos: Vector2 = _liquid.get_global_transform().affine_inverse() * pos
	_mat.set_shader_parameter("impact_x", local_pos.x)
	var t := create_tween()
	t.tween_method(func(v: float) -> void: _mat.set_shader_parameter("impact_time", v), 0.0, 3.0, 3.0)

# رذاذ ماء يتناثر للأعلى
func _splash(pos: Vector2) -> void:
	var p := CPUParticles2D.new()
	p.one_shot = true
	p.amount = 24
	p.lifetime = 0.7
	p.explosiveness = 1.0
	p.direction = Vector2.UP
	p.spread = 50.0
	p.initial_velocity_min = 100.0
	p.initial_velocity_max = 240.0
	p.gravity = Vector2(0, 700)
	p.scale_amount_min = 2.0
	p.scale_amount_max = 3.5
	p.color = Color(0.75, 0.9, 1.0)
	add_child(p)
	p.global_position = pos
	p.emitting = true
