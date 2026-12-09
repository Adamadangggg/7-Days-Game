@tool
extends Node2D
## كرة حديدية مشوكة على سلسلة تتأرجح يميناً ويساراً كالبندول.
## إذا لمست اللاعب تُعاد المرحلة. تحتاج عقدة ابن اسمها Ball من نوع Area2D (فيها CollisionShape2D).
## السلسلة والكرة تُرسمان تلقائياً، أو أطفئ draw_default_ball لتضع صورتك الخاصة تحت Ball.

@export var length: float = 160.0:           # طول السلسلة بالبكسل
	set(value):
		length = value
		_update_layout()
		queue_redraw()
@export var swing_angle: float = 60.0         # أقصى زاوية لكل جهة (بالدرجات)
@export var period: float = 3.0               # زمن الذهاب والإياب الكامل (ثواني)
@export var start_offset: float = 0.0         # إزاحة التوقيت (اجعلها مختلفة لكل كرة)
@export var restart_delay: float = 0.3        # تأخير بسيط قبل إعادة المرحلة

@export_group("Look")
@export var draw_default_ball: bool = true:   # يرسم كرة مشوكة تلقائياً
	set(value):
		draw_default_ball = value
		queue_redraw()
@export var ball_radius: float = 22.0:
	set(value):
		ball_radius = value
		queue_redraw()
@export var chain_color: Color = Color(0.6, 0.6, 0.65)

var _t: float = 0.0
var _hit: bool = false

func _ready() -> void:
	_update_layout()
	if Engine.is_editor_hint():
		return

	_t = start_offset
	var ball := get_node_or_null("Ball") as Area2D
	if ball:
		ball.body_entered.connect(_on_body_entered)
	else:
		push_warning("swinging_mace: أضف عقدة Area2D باسم Ball تحت هذه العقدة")

func _update_layout() -> void:
	# نضع Ball في آخر السلسلة
	var ball := get_node_or_null("Ball") as Node2D
	if ball:
		ball.position = Vector2(0.0, length)

func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint() or _hit:
		return
	_t += delta
	rotation_degrees = sin(_t * TAU / maxf(period, 0.01)) * swing_angle

func _draw() -> void:
	var c := Vector2(0.0, length)

	# السلسلة: خط مع حلقات صغيرة
	draw_line(Vector2.ZERO, c, chain_color.darkened(0.4), 3.0)
	var links: int = int(length / 14.0)
	for i in range(1, links):
		draw_circle(Vector2(0.0, float(i) * length / float(links)), 3.5, chain_color)
	draw_circle(Vector2.ZERO, 5.0, chain_color.darkened(0.2))   # نقطة التعليق

	if not draw_default_ball:
		return

	# الكرة المشوكة
	var spike_count: int = 10
	for i in spike_count:
		var dir := Vector2.from_angle(TAU * float(i) / float(spike_count))
		var perp := dir.orthogonal()
		var base := c + dir * ball_radius * 0.8
		var tip := c + dir * ball_radius * 1.45
		draw_colored_polygon(
			PackedVector2Array([base + perp * 5.0, tip, base - perp * 5.0]),
			Color(0.78, 0.78, 0.82))
	draw_circle(c, ball_radius, Color(0.25, 0.25, 0.28))
	draw_circle(c + Vector2(-6.0, -6.0), ball_radius * 0.35, Color(0.42, 0.42, 0.48))

func _on_body_entered(body: Node2D) -> void:
	if _hit or not (body is CharacterBody2D):
		return
	_hit = true

	# نوقف تحكم اللاعب أثناء التأخير
	body.set_physics_process(false)

	if restart_delay > 0.0:
		await get_tree().create_timer(restart_delay).timeout
	get_tree().reload_current_scene()
