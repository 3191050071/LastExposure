shader_type spatial;
render_mode unshaded, cull_back, blend_mix, depth_draw_never;

uniform sampler2D grime : repeat_enable, filter_linear_mipmap;
uniform float age = 0.0;
uniform float dim : hint_range(0.0,1.0) = 0.0;
uniform float flare = 0.0;
uniform float calm = 0.0;

// The figure, the hanger and the light behind this pane are real geometry.
// Only the thin wet film and the reflection of the opposite sign live here.
void fragment() {
	vec2 p = UV * vec2(5.212,2.208);
	vec2 drift = vec2(0., age * mix(.18,.066,calm));
	float dirt = texture(grime, p * .533).g;
	float line = texture(grime,p * vec2(9.3,.56)-drift).r;
	float trail = texture(grime,p * vec2(2.82,.739)-drift*.57).g;
	float fresnel = pow(clamp(1.-dot(NORMAL,VIEW),0.,1.),2.);
	float edge = smoothstep(.29,.506,abs(UV.y-.5));
	float mist = smoothstep(.34,.72,.47*dirt+.31*trail+.22*line);
	float bead = smoothstep(.638,.844,line) * smoothstep(.341,.84,trail);
	float u = p.x + 1.27*VIEW.x + .037*(trail-.5) + .022*(line-.5);
	float sign_glow = exp(-abs(u-3.68)*5.) + .38*exp(-abs(u-1.37)*7.);
	float letter = .42+.57*smoothstep(.03,.22,abs(fract(p.y*3.41+VIEW.y)-.5));
	vec3 rain = mix(vec3(.011,.025,.027),vec3(.055,.098,.091),mist);
	rain += vec3(.136,.271,.238)*sign_glow*letter;
	rain += vec3(.42,.56,.6)*bead + vec3(.19,.25,.3)*flare;
	ALBEDO = mix(rain,vec3(.009,.015,.016)+rain*.142,dim);
	ALPHA = mix(clamp(.119+.265*mist+.24*fresnel+.16*edge+.35*bead,.0,.75),1.,dim);
}
