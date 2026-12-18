shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
uniform vec4 tint : source_color;
uniform bool ripple;
void fragment(){
	vec2 pos = abs(UV * 2.0 - 1.0);
	float radius = length(pos);
	float a = 1.0 - smoothstep(0.08, 1.0, radius);
	if (ripple) {
		float n = fract(sin(dot(floor(FRAGCOORD.xy * vec2(0.14,0.52)),vec2(13.13, 37.4))) * 227.83);
		a *= 0.29 + 0.71*pow(n, 3.0);
	}
	ALBEDO = tint.rgb;
	ALPHA = a*tint.a;
}
