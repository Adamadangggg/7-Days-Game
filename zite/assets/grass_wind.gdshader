shader_type canvas_item;

// ارتفاع خط الأفق في الصورة (0 = أعلى، 1 = أسفل). في صورتك الحقل يبدأ عند 0.5 تقريباً
uniform float horizon : hint_range(0.0, 1.0) = 0.5;
// قوة التمايل (الأمامي يتمايل أكثر من البعيد)
uniform float strength : hint_range(0.0, 0.02) = 0.005;
// سرعة الموجة
uniform float speed : hint_range(0.0, 10.0) = 2.0;
// كثرة الموجات على عرض الصورة
uniform float wave_length : hint_range(1.0, 40.0) = 14.0;
// ميل اتجاه الريح (الموجات تمر بشكل قطري)
uniform float wave_tilt : hint_range(0.0, 20.0) = 6.0;
// هبّات الريح الكبيرة البطيئة
uniform float gust_speed : hint_range(0.0, 3.0) = 0.5;

void fragment() {
	// السماء لا تتحرك: العامل صفر فوق الأفق ويكبر تدريجياً نحو الأسفل (الأقرب)
	float field = smoothstep(horizon, 1.0, UV.y);

	float wave = sin(TIME * speed + UV.x * wave_length + UV.y * wave_tilt);
	float gust = sin(TIME * gust_speed + UV.x * 3.0);

	float offset = (wave * 0.6 + gust * 0.4) * strength * field;
	vec2 uv = vec2(clamp(UV.x + offset, 0.0, 1.0), UV.y);

	COLOR = texture(TEXTURE, uv);
}
