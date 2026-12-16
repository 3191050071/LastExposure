shader_type spatial;
render_mode diffuse_burley,cull_disabled;
uniform sampler2D photo: source_color,filter_linear_mipmap_anisotropic,repeat_disable;
uniform sampler2D dust: filter_linear_mipmap,repeat_enable;
uniform vec4 face_rect=vec4(.632,.546,.181,.203);
uniform float glare=0.;
uniform float burn=0.;
uniform float print_light=.23;
uniform float hunger=0.;

float random(vec2 p){
	vec3 p3=fract(p.xyx*.1031);
	p3+=dot(p3,p3.yzx+33.33);
	return fract((p3.x+p3.y)*p3.z);
}

void fragment(){
	vec2 uv=UV;
	vec3 fiber=texture(dust,uv*1.12).rgb;
	vec3 c=texture(photo,uv*face_rect.xy+face_rect.zw).rgb;
	float tone=dot(c,vec3(.28,.61,.11));
	float noise=random(floor(uv*vec2(326.,403.)));
	float stripe=random(vec2(floor(uv.x*239.),1.));
	float edge=min(min(uv.x,1.-uv.x),min(uv.y,1.-uv.y));
	float border=1.-smoothstep(.026,.032,edge+noise*.004);
	float a=1.-smoothstep(.09,.394,distance(uv,vec2(.495,.517)));
	tone=clamp(pow(tone,.72)*1.36+noise*.064-.13,.0,1.);
	vec3 paper=vec3(.744,.686,.547)*fiber.r;
	c=vec3(.81,.85,.78)*tone*mix(1.03,fiber.r,.69);
	vec2 p=uv-vec2(.496,.407);
	vec2 q=vec2(abs(p.x)-.204,p.y+.01);
	float hole=1.-smoothstep(.046,.106,length(q*vec2(.97,1.74))+.027*noise);
	float tear=1.-smoothstep(.0,.021,abs(q.x+.017*sin(p.y*13.2)+.042*sign(p.x))+.012*stripe);
	tear*=step(0.,q.y)*(1.-smoothstep(.07,.58,p.y));
	tear+=step(.07,p.y)*max(.0,1.-abs(q.x+.013*sin(p.y*23.))/.008)*max(.0,1.-p.y*2.2);
	float gouge=1.-smoothstep(.012,.055,abs(p.y*1.033+p.x*.053)+stripe*.027+noise*.012);
	gouge*=1.-smoothstep(.247,.434,abs(p.x));
	vec2 m=uv-vec2(.493,.747);
	float mouth=1.-smoothstep(.031,.089,abs(m.y+m.x*m.x*1.67)+abs(m.x)*.26+.019*noise);
	float black=clamp(hole+tear+gouge*.79+mouth*.98,0.,1.);
	c=mix(c,vec3(.0019,.0014,.0018),black);
	c=mix(c,paper,border);
	float scratch=step(.986,stripe)*(.3+.7*noise);
	c=mix(c,vec3(.195,.12,.087),scratch*.4);
	float sparkle=1.-smoothstep(.002,.011+.007*hunger,length(q*vec2(1.,.78)));
	c=mix(c,vec3(.698,.009,.008)*.89,glare*(.32+black*.68));
	c=mix(c,vec3(1.64,1.47,1.12),burn);
	ALBEDO=c;
	ROUGHNESS=.734;
	EMISSION=c*print_light+vec3(1.,.366,.153)*sparkle*(1.48+.32*hunger+.12*sin(TIME*6.3));
}
