shader_type spatial;
render_mode cull_disabled, diffuse_burley;
uniform sampler2D album:source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform vec2 left_eye;
uniform vec2 right_eye;
uniform vec2 gaze;
uniform float lid=0.;
uniform float decay=0.;
uniform float print_strength=.1;

void fragment(){
	vec2 uv=UV;
	vec2 pixels=UV*vec2(900.,600.);
	vec2 near=length(pixels-left_eye)<length(pixels-right_eye) ? left_eye : right_eye;
	vec2 eye=pixels-near;
	float sclera=1.-smoothstep(4.,10.6,length(eye*vec2(.56,1.43)));
	vec2 shift=vec2(gaze.x*2.7,gaze.y*1.33);
	uv-=shift/vec2(900.,600.)*sclera;
	vec3 c=texture(album,uv).rgb;
	vec3 lip=texture(album,uv-vec2(0.,8.5/600.)).rgb;
	c=mix(c,lip,lid*sclera);
	float ink=1.-smoothstep(.6,8.,length(eye*vec2(.746,1.54)));
	float y=dot(c,vec3(.268,.642,.09));
	float scratch=sin(pixels.y*6.8+pixels.x*2.81)*.024;
	vec3 paper=vec3(.746,.811,.727)*pow(y,.819);
	paper*=1.-smoothstep(.13,.99,decay)*.32;
	c=mix(c,paper,decay);
	c=mix(c,vec3(.002),ink*decay);
	c+=scratch*decay;
	ALBEDO=c*1.18;
	ROUGHNESS=.727;
	SPECULAR=.136;
	float glint=1.-smoothstep(.25,1.46,length(eye-shift));
	EMISSION=c*print_strength+vec3(.929,.691,.386)*glint*decay;
}
