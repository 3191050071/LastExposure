shader_type spatial;
render_mode blend_mix, unshaded, depth_draw_never, shadows_disabled;

uniform vec2 mark = vec2(.33,.584);
uniform float contact = 0.0;
uniform float age = 2.0;
uniform float weight = 0.0;
uniform vec2 pane_size = vec2(.36,.458);

void fragment() {
	// Reflections belong to the pane, above both the print and the finger.
	vec2 p = (UV - mark)*pane_size;
	vec2 q = p*vec2(1.08,.92);
	float d = length(q);
	vec2 v = vec2(dot(VIEW,TANGENT),dot(VIEW,BINORMAL));
	float x = UV.x-.29*UV.y-.32*v.x+.18*v.y;
	float gleam = (1.0-smoothstep(.0,.084,abs(x-.736)))*.144;
	gleam += (1.0-smoothstep(.0,.011,abs(x-.625)))*.086;
	gleam += (1.0-smoothstep(.0,.008,abs(x+.231)))*.125;
	float fog = (1.0-smoothstep(.002,.039,d))*contact;
	float ridge = .67+.33*cos(3280.0*length(q-vec2(.003,.002)));
	float fingertip = (1.-smoothstep(.007,.012+weight*.002,d))*ridge;
	float glow = 1.0-smoothstep(.0005,.003,abs(d-.014-age*(.167+.101*weight)));
	float press = (fingertip*.48+glow*.233)*(1.0-smoothstep(.045,.245,age));
	vec3 shine = vec3(.58,.712,.67);
	ALBEDO = mix(shine,vec3(.94,.801,.536),contact*.71);
	ALPHA = clamp(.024+gleam+fog*.224+press,.0,.872);
}
