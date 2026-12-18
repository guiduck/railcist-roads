shader_type canvas_item;
render_mode unshaded;
uniform sampler2D frame : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform float distance_mix;
uniform float daylight;
uniform vec4 consequence : source_color = vec4(0.0);
void fragment() {
	vec2 uv=SCREEN_UV;
	vec3 scene=textureLod(frame,uv,0.0).rgb;
	vec3 shine=textureLod(frame,uv,3.0).rgb;
	vec3 air=textureLod(frame,uv,4.9).rgb;
	float light=smoothstep(.37,.88,shine.r);
	float vignette=1.-.27*smoothstep(.27,.75,length(uv-vec2(.5,.48)));
	vec3 glow=shine*light*vec3(.48,.32,.22)+air*air*vec3(.36,.28,.2);
	vec3 base=mix(scene,shine,.045+.018*distance_mix);
	base=pow(max(base,vec3(.0001)),vec3(1.076,1.054,1.022));
	base=mix(base,vec3(.054,.139,.19)+base*.74,smoothstep(.84,1.,1.-uv.y)*.37);
	vec3 graded=(base+glow+vec3(.008,.012,.022))*vignette;
	// Tons de cobre nas altas luzes. As sombras mantêm o azul da monção.
	float luminance=dot(scene,vec3(.2126,.7152,.0722));
	float sun=smoothstep(.025,.46,luminance);
	vec3 morning=graded*vec3(1.06,1.03,.995)+mix(vec3(.016,.018,.03),vec3(.083,.043,.016),sun);
	graded=mix(graded,morning,daylight);
	vec2 border=abs(uv*2.-1.);
	float edge=smoothstep(.59,1.08,max(border.x,border.y));
	COLOR=vec4(mix(graded,consequence.rgb,edge*consequence.a),1.);
}
