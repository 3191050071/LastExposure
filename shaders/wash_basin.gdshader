shader_type spatial;
// Reflected window light and an ink thumbprint, confined to the water plane.
// All clocks come from the room so a paused frame really stays still.
uniform float phase = 0.0;
uniform float running = 0.0;
uniform float ink = 0.0;

float segment(vec2 p, vec2 a, vec2 b) {
	vec2 d = b-a;
	return length(p-a-d*clamp(dot(p-a,d)/dot(d,d),0.0,1.0));
}

float print_in_water(vec2 p, float tide) {
	p.x += .48*p.y;
	p *= 8.6;
	p += .012*vec2(sin(p.y*18.0+phase),cos(p.x*23.0-phase)) + tide*.025;
	float body = length((p-vec2(.0,.11))*vec2(1.13,.91))-.37;
	float fingers = segment(p,vec2(-.251,-.06),vec2(-.415,-.489))-.070;
	fingers=min(fingers,segment(p,vec2(-.094,-.16),vec2(-.153,-.699))-.079);
	fingers=min(fingers,segment(p,vec2(.058,-.22),vec2(.102,-.789))-.084);
	fingers=min(fingers,segment(p,vec2(.214,-.11),vec2(.324,-.64))-.079);
	fingers=min(fingers,segment(p,vec2(.187,.246),vec2(.564,-.067))-.113);
	float edge = min(body,fingers);
	float dissolved = .024+.159*(1.0-ink);
	float density = 1.0-smoothstep(-dissolved,dissolved,edge);
	float creases = smoothstep(.003,.022,abs(length(p-vec2(.41,.323))-.429));
	float grain = .934+.031*sin(112.0*length(p-vec2(.236,-.348)))+.033*cos(45.0*p.y+sin(p.x*44.0));
	return density*ink*grain*mix(.73,1.0,creases);
}

void fragment() {
	vec2 p = (UV-.5)*vec2(.806,.446);
	vec2 rel = p-vec2(.0,.021);
	float r = length(rel);
	float noise = .39*sin(42.0*p.x+phase*1.71)+.21*cos(79.0*p.y-phase*2.21);
	float wave = sin(r*145.0-phase*24.0+noise);
	float outer = (1.0-smoothstep(.0,.302,r)) * running;
	vec2 shift = .017*vec2(noise,cos(26.0*p.y+phase*2.14))+rel/(.012+r)*wave*outer*.215;
	vec3 n = normalize(vec3(shift.x,1.,shift.y));
	NORMAL = (VIEW_MATRIX*vec4(n,0.0)).xyz;
	vec3 world_view = (INV_VIEW_MATRIX*vec4(VIEW,0.0)).xyz;
	vec3 refl = reflect(-world_view,n);
	vec2 window = p+refl.xy*(.56/max(.23,-refl.z));
	float panes = smoothstep(.032,.047,abs(fract(window.x*1.24-.61)-.5));
	panes *= smoothstep(.026,.056,abs(fract(window.y*1.316)-.5));
	float light = panes*smoothstep(-.11,.25,refl.y)*(1.0-smoothstep(-.4,.14,refl.z));
	float edge = smoothstep(.0,.049,min(.396-abs(p.x),.215-abs(p.y)));
	float drain = length(p+vec2(.181,.027)+shift*.037);
	float metal = 1.0-smoothstep(.048,.051,drain);
	float gap = 1.0-smoothstep(.032,.035,drain);
	vec3 base = mix(vec3(.052,.122,.124),vec3(.163,.21,.21),metal)*(1.0-.72*gap);
	base *= .68+.32*smoothstep(-.25,.19,p.y+noise*.029);
	base *= 1.0-.63*gap*smoothstep(.65,.94,cos((p.x+shift.x*.037)*512.0));
	if (ink>.001) {
		float mark = print_in_water(p-vec2(.129,.023),wave*outer);
		base = mix(base,vec3(.004,.003,.02),mark);
		light *= 1.0-mark;
	}
	ALBEDO = base*(.35+.65*edge);
	EMISSION = (vec3(.042,.121,.167)*light + vec3(.28,.38,.39)*pow(max(.0,wave),11.0)*outer)*edge;
	ROUGHNESS = .174+running*.101;
	SPECULAR = .29;
}
