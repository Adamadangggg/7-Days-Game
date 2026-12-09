extends AnimatableBody2D
## بلاتفورم متحرك: يصعد وينزل (أو يمين ويسار) بشكل متكرر، واللاعب يتحرك معه عندما يقف عليه.
## لكل بلاتفورم تأخير بداية خاص به، فتتحرك البلاتفورمات في أوقات مختلفة.

@export var direction: Vector2 = Vector2.UP   # اتجاه الحركة: UP يصعد من مكانه، RIGHT يتحرك لليمين...
@export var travel: float = 150.0             # المسافة التي يقطعها بالبكسل
@export var duration: float = 2.0             # زمن الذهاب (ثواني)
@export var wait_time: float = 0.4            # توقف قصير عند كل طرف

@export var start_delay: float = 0.0          # تأخير البداية بالثواني (اجعله مختلفاً لكل بلاتفورم)
@export var random_start: bool = false        # إذا فُعّل يختار تأخيراً عشوائياً بدل start_delay

func _ready() -> void:
	var start_pos: Vector2 = position
	var end_pos: Vector2 = start_pos + direction.normalized() * travel

	var delay: float = start_delay
	if random_start:
		# تأخير عشوائي داخل الدورة الكاملة (ذهاب + إياب)
		delay = randf() * (duration + wait_time) * 2.0
	if delay > 0.0:
		await get_tree().create_timer(delay).timeout

	# الحركة مع الفيزياء حتى لا يرتجف اللاعب فوقه
	var tween := create_tween().set_loops()
	tween.set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(self, "position", end_pos, duration)
	tween.tween_interval(wait_time)
	tween.tween_property(self, "position", start_pos, duration)
	tween.tween_interval(wait_time)
