shader_type canvas_item;
// شيدر الحمض: سطح متموج، تدرج لوني حسب العمق، حافة مضيئة، وفقاعات تصعد.
// يُوضع على ColorRect داخل عقدة Acid (سكريبت acid.gd يضبط rect_size تلقائياً).

uniform vec4 surface_color : source_color = vec4(0.70, 1.00, 0.25, 0.90);
uniform vec4 deep_color : source_color = vec4(0.10, 0.50, 0.12, 0.85);
uniform vec2 rect_size = vec2(300.0, 100.0);

uniform float wave_height = 4.0;     // ارتفاع الموج بالبكسل
uniform float wave_length = 48.0;    // طول الموجة بالبكسل
uniform float wave_speed = 2.0;      // سرعة الموج

uniform float bubble_cell = 26.0;    // حجم خلية الفقاعات بالبكسل
uniform float bubble_speed = 14.0;   // سرعة صعود الفقاعات بالبكسل/ثانية

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void fragment() {
	vec2 px = UV * rect_size;

	// السطح المتموج (موجتان فوق بعض لشكل طبيعي أكثر)
	float wave = sin(px.x / wave_length * 6.2831 + TIME * wave_speed) * wave_height
		+ sin(px.x / (wave_length * 0.43) * 6.2831 - TIME * wave_speed * 1.3) * wave_height * 0.5;
	float surface_y = wave_height * 1.8 + wave;

	// ما فوق السطح لا يُرسم
	if (px.y < surface_y) {
		discard;
	}

	// تدرج اللون من السطح إلى القاع
	float depth = clamp((px.y - surface_y) / max(rect_size.y - surface_y, 1.0), 0.0, 1.0);
	vec4 col = mix(surface_color, deep_color, depth);

	// حافة مضيئة عند السطح
	float edge = 1.0 - smoothstep(0.0, 3.0, px.y - surface_y);
	col.rgb += edge * 0.35;

	// فقاعات تصعد للأعلى
	vec2 p = px;
	p.y += TIME * bubble_speed;
	vec2 id = floor(p / bubble_cell);
	vec2 local = fract(p / bubble_cell) - 0.5;
	float rnd = hash(id);
	vec2 center = vec2(hash(id + 7.3) - 0.5, hash(id + 1.7) - 0.5) * 0.5;
	float radius = 0.07 + 0.09 * hash(id + 3.1);
	float d = length(local - center);
	float bubble = step(0.5, rnd) * (1.0 - smoothstep(radius - 0.02, radius, d));
	float ring = step(0.5, rnd) * smoothstep(radius - 0.05, radius - 0.02, d) * (1.0 - smoothstep(radius - 0.02, radius, d));
	col.rgb = mix(col.rgb, vec3(0.9, 1.0, 0.7), bubble * 0.35 + ring * 0.5);

	COLOR = col;
}
