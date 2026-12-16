shader_type spatial;
render_mode diffuse_burley, cull_disabled;
uniform sampler2D picture : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform float self_lit = .019;
uniform float roughness = .58;
uniform float fade = 0.;
uniform float negative = 0.;
uniform float density = 1.;
uniform float ruin = 0.;
uniform float fear = 0.;
uniform float echo = 0.;
uniform bool contact_sheet = false;

float rand(vec2 p){
	vec3 p3=fract(vec3(p.xyx)*.1031);
	p3+=dot(p3,p3.yzx+33.33);
	return fract((p3.x+p3.y)*p3.z);
}

void fragment() {
	vec2 uv=UV;
	vec2 coord=contact_sheet ? fract(UV*4.) : UV;
	float blocks=rand(vec2(floor(coord.y*130.),floor(TIME*9.)));
	float twitch=echo*max(0.,blocks-.87)*.35;
	uv.x+=twitch;
	vec3 c=texture(picture,uv).rgb*COLOR.rgb;
	float l=dot(c,vec3(.299,.587,.114));
	c=mix(c,vec3(l)*vec3(1.04,.94,.79),fade);
	if(ruin>0.) {
		vec2 p=(coord-vec2(.49,.445))*vec2(1.07,.93);
		float noise=rand(floor(coord*vec2(107.,21.)));
		float noise2=rand(floor(coord*vec2(333.,925.)));
		float face=1.-smoothstep(.072,.204,length(p)+noise*.052+noise2*.021);
		float slit=1.-smoothstep(.025,.145,abs(p.y-.011)+noise2*.033+noise*.035);
		slit*=1.-smoothstep(.155,.289,abs(p.x)+noise*.046);
		float scar=clamp(max(face*1.23,slit*1.78),0.,1.);
		c=mix(c,vec3(.005,.0021,.0017)*(noise+.36),scar*ruin);
	}
	if (fear>0.) {
		vec2 p=coord-vec2(.5,.417);
		float eyes=length(vec2(abs(p.x)-.127,p.y)*vec2(1.,1.38));
		c+=vec3(1.,.204,.055)*(1.-smoothstep(.0,.014,eyes))*fear*1.7;
	}
	c=mix(c,vec3(1.05,1.17,1.14)*pow(vec3(1.)-clamp(pow(c,vec3(.43)),0.,1.),vec3(2.)),negative);
	c*=density;
	ALBEDO=c;
	SPECULAR=mix(.038,.5,density);
	ROUGHNESS=roughness;
	EMISSION=c*self_lit;
}
