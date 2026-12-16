shader_type spatial;
render_mode cull_disabled,unshaded;
uniform sampler2D mirror_image : source_color, filter_linear, repeat_disable;
uniform sampler2D stains : filter_linear_mipmap_anisotropic, repeat_enable;
uniform float intensity=0.;
uniform float echo=0.;
uniform float enabled=1.;
uniform float breath=0.;
uniform float touch=0.;
uniform float cracked=0.;
uniform float calm=0.;

float finger(vec2 q,vec2 a,vec2 b,float radius){
	vec2 v=b-a;
	float t=clamp(dot(q-a,v)/dot(v,v),0.,1.);
	return length(q-a-v*t)-radius*(.81+.14*cos(12.*t)+.16*t);
}
float palm(vec2 q){
	q.x+=.11*q.y;
	float d=(length((q-vec2(0.,.066))*vec2(1.,.87))-.083);
	d=min(d,(length((q-vec2(-.035,.127))*vec2(1.,.73))-.053));
	d=min(d,finger(q,vec2(-.067,.094),vec2(-.144,-.012),.024));
	d=min(d,finger(q,vec2(-.062,.0),vec2(-.097,-.143),.017));
	d=min(d,finger(q,vec2(-.018,-.017),vec2(-.031,-.191),.018));
	d=min(d,finger(q,vec2(.027,-.011),vec2(.036,-.171),.017));
	d=min(d,finger(q,vec2(.064,.009),vec2(.096,-.11),.014));
	return d;
}

void fragment(){
	vec3 dirt=texture(stains,UV*.983).rgb;
	float border=min(min(UV.x,1.-UV.x),min(UV.y,1.-UV.y));
	float rim=1.-smoothstep(.0,.076,border+.074*(dirt.g-.62));
	vec2 pos=vec2(1.-UV.x,UV.y);
	pos+=.008*(dirt.gb-.5);
	pos.x+=echo*.002*sin(83.*pos.y+TIME*61.);
	vec3 room=texture(mirror_image,clamp(pos,.0,1.)).rgb;
	vec3 glass=vec3(.009,.023,.023);
	vec3 result=mix(glass,room*vec3(.51,.691,.72),intensity*enabled);
	result*=.59+dirt.r*.56;
	result+=vec3(.017,.032,.033)*smoothstep(.41,.93,dirt.r);
	if(breath>.001 || cracked>.001){
		vec2 s=(UV-vec2(.494,.352))*vec2(1.669,2.211);
		s+=.021*(texture(stains,UV*3.21).gb-.617);
		float print_d=palm(s*.926);
		float film=texture(stains,UV*vec2(2.7,1.9)).r;
		float stain=smoothstep(.23,.91,film);
		float wet=(1.-smoothstep(-.007,.007,print_d))*(.11+.84*stain);
		float edge=1.-smoothstep(.001,.01,abs(print_d));
		float halo=(1.-smoothstep(.021,.147,abs(print_d)))*stain;
		float center=length(s);
		float mist=1.-smoothstep(.21,.971,center+film*.08);
		float drip=smoothstep(.067,.24,s.y)*(1.-smoothstep(.26,.614,s.y+stain*.177));
		drip*=(1.-smoothstep(.054,.078,abs(s.x)))*smoothstep(.774,.96,cos(s.x*329.+.57*sin(s.y*17.)));
		float press=smoothstep(.24,.75,touch);
		vec3 fog_color=vec3(.338,.502,.466);
		result=mix(result,fog_color,mist*breath*(.034+.183*stain));
		result+=vec3(.33,.431,.414)*breath*(.92+.27*echo)*(halo*.12+wet*.76+edge*.11+drip*.28);
		result=mix(result,vec3(.42,.07,.024),press*wet*.93);
		float impact=max(0.,1.-abs(touch-.541)*21.)*(1.-calm);
		result+=impact*vec3(.06,.082,.098)*mist;
		float angle=atan(s.y,s.x);
		float fracture=abs(sin(angle*6.+.19*sin(angle*9.)+.13*sin(64.*center)+film*.09));
		result+=vec3(.36,.477,.481)*cracked*(1.-smoothstep(.003,.028,fracture))*(1.-smoothstep(.148,.889,center));
	}
	result=mix(result,vec3(.028,.024,.016),rim*.8);
	ALBEDO=result;
}
