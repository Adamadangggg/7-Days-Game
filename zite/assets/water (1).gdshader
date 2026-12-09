shader_type canvas_item;
// شيدر الماء الهادئ للبركة: موج خفيف جداً، تدرج حسب العمق، خطوط ضوء ناعمة،
// وتموّج يخفت بسرعة من نقطة سقوط اللاعب (يضبطه water_transition.gd).
// لا يعتمد على حجم المستطيل، فيظهر بنفس الهدوء في المحرر وداخل اللعبة.

uniform vec4 surface_color : source_color = vec4(0.35, 0.75, 1.00, 0.70);
uniform vec4 deep_color : source_color = vec4(0.05, 0.25, 0.60, 0.85);

uniform float top_margin = 8.0;      // مسافة بين أعلى المستطيل والسطح الهادئ (بكسل)
uniform float wave_height = 1.5;     // ارتفاع الموج الهادئ بالبكسل
uniform float wave_length = 70.0;    // طول الموجة بالبكسل
uniform float wave_speed = 1.0;      // سرعة الموج

// يضبطها السكريبت عند سقوط اللاعب
uniform float impact_x = 0.0;        // مكان السقوط (بكسل داخل المستطيل)
uniform float impact_time = 100.0;   // الزمن منذ السقوط (100 = لا يوجد تموّج)
uniform float impact_strength = 5.0; // قوة التموّج بالبكسل

varying vec2 local_px;               // موضع النقطة بالبكسل داخل المستطيل

void vertex() {
	local_px = VERTEX;
}

float surface_offset(float x) {
	float w = sin(x / wave_length * 6.2831 + TIME * wave_speed) * wave_height
		+ sin(x / (wave_length * 0.37) * 6.2831 - TIME * wave_speed * 0.8) * wave_height * 0.4;
	float dx = abs(x - impact_x);
	float r = sin(dx / 16.0 * 6.2831 - impact_time * 14.0) * impact_strength
		* exp(-impact_time * 1.8) * exp(-dx / 90.0);
	return w + r;
}

void fragment() {
	vec2 px = local_px;
	float surface_y = top_margin + surface_offset(px.x);

	// ما فوق السطح لا يُرسم
	if (px.y < surface_y) {
		discard;
	}

	// تدرج اللون من السطح إلى القاع
	float depth = clamp(UV.y, 0.0, 1.0);
	vec4 col = mix(surface_color, deep_color, depth);

	// خط فاتح رفيع عند السطح
	float edge = 1.0 - smoothstep(0.0, 2.5, px.y - surface_y);
	col.rgb += edge * 0.35;
	col.a = min(col.a + edge * 0.2, 1.0);

	// خطوط ضوء ناعمة تتحرك ببطء قرب السطح
	float streak = sin(px.x * 0.045 + px.y * 0.03 + TIME * 0.6)
		* sin(px.x * 0.021 - px.y * 0.05 - TIME * 0.4);
	streak = smoothstep(0.55, 1.0, streak) * (1.0 - depth);
	col.rgb += streak * 0.12;

	COLOR = col;
}
