shader_type spatial;
render_mode cull_disabled,diffuse_burley;
uniform sampler2D weave : source_color,repeat_enable,filter_linear_mipmap_anisotropic;
uniform sampler2D stains : repeat_enable,filter_linear_mipmap;
uniform float age = 0.;
uniform float wind = 1.;
uniform float pull = 0.;
varying float fold;
void vertex(){
	// Pegs stay on the cable. Folds travel from the top down to the loose hem.
	float u=UV.x;
	float t=UV.y;
	float phase=MODEL_MATRIX[3].x*2.13;
	float bend=age*2.68-4.43*t+phase;
	float a=29.*u+1.34*t+sin(bend)*t*wind;
	float tow=age*3.1-6.31*t+1.7*u+phase;
	float flutter=.094*sin(bend)+.084*sin(tow)+.047*cos(tow*1.317);
	float swing=wind*t*t;
	VERTEX.z+=.031*sin(a)+.014*sin(2.*a+1.4)+swing*flutter;
	VERTEX.x+=.047*sin(tow)*swing-.19*pull*t*t;
	VERTEX.y+=.063*swing*abs(sin(tow))+.039*t*abs(pull);
	NORMAL=normalize(vec3(-.59*cos(a)-.431*cos(2.*a+1.4),-.07*sin(tow)*t,1.));
	fold=sin(a);
}
void fragment(){
	if (!FRONT_FACING){NORMAL=-NORMAL;}
	vec3 cloth=texture(weave,UV*vec2(1.36,2.88)).rgb;
	float water=texture(stains,UV*vec2(2.48,.81)).r;
	float trim=step(.955,UV.y)-step(.968,UV.y)+step(.977,UV.y)-step(.982,UV.y);
	trim+=step(.978,UV.x)+1.-step(.022,UV.x);
	float soaked=smoothstep(.69,1.,UV.y+water*.2);
	vec3 c=COLOR.rgb*mix(vec3(.71),cloth, .51)*(.729+.361*water+.134*fold);
	ALBEDO=c*mix(vec3(1.),vec3(.23,.437,.414),min(trim,1.))*(1.-soaked*.31);
	ROUGHNESS=.831-soaked*.315;
	SPECULAR=.22;
	EMISSION=c*(OUTPUT_IS_SRGB?.024:.046);
}
