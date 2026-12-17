shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;

// A latent impression forms under pressure and dries from the edges in.
uniform float pressure : hint_range(0.0,1.0) = 0.0;
uniform float reverse_hand = 1.0;
uniform float slip = 0.0;

float mote(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * vec3(.1031,.11369,.13787));
	q += dot(q,q.yzx+19.19);
	return fract((q.x+q.y)*q.z);
}

float segment(vec2 p,vec2 a,vec2 b) {
	vec2 v = b-a;
	return length(p-a-v*clamp(dot(p-a,v)/dot(v,v),0.,1.));
}

void fragment() {
	vec2 p = vec2((UV.x-.5)*.234*reverse_hand,(.78-UV.y)*.49);
	float grit = mote(floor(p*724.));
	float lifted = slip*(.41+.375*mote(floor(vec2(p.x*269.,.0))));
	p.y += lifted;
	float d = length((p-vec2(.0,.066))*vec2(1.31,1.))-.063;
	d = min(d,segment(p,vec2(.039,.046),vec2(.074,.108))-.013);
	for (int i=0; i<4; i++) {
		float f = float(i);
		vec2 a = vec2((f-1.54)*.021,.098+f*.005);
		vec2 b = vec2((f-1.69)*.029,.267-abs(f-1.37)*.032);
		d = min(d,segment(p,a,b)-.011+f*.00045);
		d = min(d,length(p-b)-.0118);
	}
	float ridges = .61+.39*cos(p.y*601.+p.x*p.x*8821.+sin(p.x*98.)*2.4);
	float ink = 1.-smoothstep(-.008,.002,d+(grit-.5)*.011);
	ALBEDO = mix(vec3(.22,.012,.0),vec3(1.,.43,.17),grit*.64+ridges*.36);
	ALPHA = pressure*ink*(.21+.49*grit+.27*ridges);
}
