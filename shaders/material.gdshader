shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

uniform sampler2D pigment : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D surface_data : filter_linear_mipmap_anisotropic, repeat_enable;
uniform float metallic = 0.0;
uniform float relief = 1.0;
uniform float floor_stains = 0.0;
uniform float sheen = 1.0;
uniform float faint_light = 0.0;
varying vec3 wp;

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

float hash(vec2 co) {
	vec3 p=fract(co.xyx*vec3(.1031,.1030,.0973));
	p+=dot(p,p.yzx+33.33);
	return fract((p.x+p.y)*p.z);
}

float smudge(vec2 uv) {
	vec2 i=floor(uv), f=fract(uv);
	f=f*f*(3.-2.*f);
	return mix(mix(hash(i),hash(i+vec2(1.,0.)),f.x),mix(hash(i+vec2(0.,1.)),hash(i+vec2(1.)),f.x),f.y);
}

void fragment() {
	vec3 c = texture(pigment,UV).rgb * COLOR.rgb;
	vec3 data = texture(surface_data,UV).rgb;
	float ao = 1.;
	if (floor_stains>0.) {
		vec2 plane = vec2(wp.x+wp.z,wp.y);
		float grunge = smudge(plane * vec2(2.61,2.04))*.6 + smudge(plane*vec2(18.,4.73))*.4;
		float leak = 1.-smoothstep(-.33,.52,wp.y-grunge*.32);
		float smoke = smoothstep(2.93,3.53,wp.y+grunge*.14);
		float grime = clamp(max(leak,smoke)*.75+max(0.,grunge-.56)*.85,0.,.88) * floor_stains;
		ao = 1.-grime;
		c *= mix(vec3(1.),vec3(.19,.15,.11),grime);
	}
	ALBEDO = c;
	NORMAL_MAP = vec3(data.rg,1.);
	NORMAL_MAP_DEPTH = relief;
	METALLIC = metallic;
	ROUGHNESS = clamp(data.b*sheen,.12,1.);
	AO = ao;
	EMISSION = c*faint_light;
}
