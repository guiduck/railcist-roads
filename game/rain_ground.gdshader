shader_type spatial;
uniform bool canal;
uniform vec2 city_size = vec2(0.);
varying vec3 wp;
float hash(vec2 p) {return fract(sin(dot(p,vec2(41.7,283.2)))*43758.5453);}
void vertex(){
	wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment(){
	vec2 p=wp.xz;
	float verge=0.;
	if (city_size.x>0.) {
		// Dissolver o asfalto em pedras menores e irregulares nas bordas.
		vec2 border=min(UV,1.-UV)*city_size;
		vec2 stone=floor(p*vec2(1.83,2.35));
		float mass=hash(floor(p*.43))*.37+hash(stone)*.63;
		verge=1.-smoothstep(.35,1.,min(border.x*.048,border.y*.095));
		if (mass<verge*.93) {discard;}
	}
	vec2 tile=vec2(3.9,4.9)*p;
	tile.x+=mod(floor(tile.y),2.)*.5;
	vec2 f=fract(tile);
	float grid=smoothstep(0.,.09,min(min(f.x,1.-f.x),min(f.y,1.-f.y)));
	float h=hash(floor(tile));
	float small=hash(floor(p*24.));
	float patch=sin(p.x*.89+cos(p.y*1.32)+sin(p.y*2.+p.x*1.24))+sin(p.y*1.4+sin(p.x*1.78))+sin(p.x*3.4+p.y*4.4)*.32;
	float puddle=smoothstep(.0,1.3,patch+small*.9);
	vec2 cell=p*1.52;
	float rain=hash(floor(cell));
	float ring=fract(TIME*1.37+rain*143.);
	float splash=(1.-smoothstep(.0,.038,abs(length(fract(cell)-.5)-ring*.45)))*(1.-ring);
	if (canal) {
		float wave=sin(32.*p.y+TIME*1.1+2.1*sin(p.x*6.+TIME)+patch*2.+3.*sin(p.y*7.+p.x*1.7+TIME*.84))*.5+.5;
		wave *=.1+.8*small*small;
		ALBEDO=vec3(.015,.064,.087)*(.69+.34*wave+small*.04);
		ROUGHNESS=.36;
		SPECULAR=.54;
		NORMAL=normalize(NORMAL+vec3((wave-.5)*.11,(small-.5)*.075,0.));
		EMISSION=vec3(.034,.065,.093)*(.54+.83*wave+1.05*splash);
	} else {
		ALBEDO=mix(vec3(.103,.122,.159)*(.51+.46*h)*(.65+.35*grid),vec3(.068,.09,.122),puddle)+.017*small;
		ALBEDO=mix(ALBEDO,vec3(.15,.181,.149)*(.56+h*.39),verge);
		ROUGHNESS=mix(.62,.29,puddle);
		SPECULAR=.32;
		NORMAL=normalize(NORMAL+vec3(.19*(small-.5),.12*(h-.5),.02));
		EMISSION=vec3(.045,.067,.10)*(.48+.47*puddle+1.2*splash);
	}
}
