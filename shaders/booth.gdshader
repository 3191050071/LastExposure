shader_type spatial;
render_mode unshaded,cull_disabled;
uniform sampler2D noise_map : repeat_enable,filter_linear_mipmap;
uniform float age=0.;
uniform float glow=.5;
uniform float silhouette=0.;
uniform float dawn=0.;
float capsule(vec2 p,vec2 a,vec2 b,float r) {
	vec2 dir=b-a;
	float d=clamp(dot(p-a,dir)/dot(dir,dir),0.,1.);
	return length(p-a-dir*d)-r;
}
float mask(vec2 p) {
	p.x-=.04*sin(3.9*p.y)+.021;
	vec2 q=vec2(p.x-.033*sin(age*1.38),p.y);
	float d=length(q*vec2(1.,.77))-.116;
	d=min(d,capsule(p,vec2(-.014,.073),vec2(.0,.264),.079));
	d=min(d,capsule(p,vec2(-.079,.248),vec2(-.227,.294),.088));
	d=min(d,capsule(p,vec2(.053,.226),vec2(.187,.271),.093));
	float hem=abs(p.x)-.172-.069*smoothstep(.49,.91,p.y);
	d=min(d,max(hem,.251-p.y));
	d=min(d,capsule(p,vec2(-.244,.281),vec2(-.35,.642),.069));
	d=min(d,capsule(p,vec2(-.35,.642),vec2(-.281,1.06),.053));
	d=min(d,capsule(p,vec2(.219,.283),vec2(.294,.533),.072));
	d=min(d,capsule(p,vec2(.305,.541),vec2(.339,.102),.052));
	d=min(d,capsule(p,vec2(.339,.112),vec2(.329,.035),.063));
	for (int i=0;i<5;i++){
		float u=float(i)-2.;
		d=min(d,capsule(p,vec2(.327+.022*u,.048),vec2(.326+.042*u,-.093+.011*u*u),.012));
	}
	for (int j=0;j<3;j++){
		float k=float(j);
		d=min(d,capsule(q,vec2(-.084,.012),vec2(-.119-.012*k,.321-.064*k),.009));
		d=min(d,capsule(q,vec2(.09,.024),vec2(.114+.014*k,.29-.078*k),.007));
	}
	return 1.-smoothstep(-.014,.016,d);
}
void fragment(){
	vec2 p=UV*vec2(5.2,2.45);
	float water=texture(noise_map,p*.277).g;
	float tears=texture(noise_map,p*vec2(2.61,.367)-vec2(0.,age*.116)).r;
	float flow=texture(noise_map,p*vec2(12.,.42)-vec2(0.,age*.389)).g;
	p.x+=.056*(tears-.5)+.0031*(flow-.5);
	vec3 c=mix(vec3(.007,.02,.021),vec3(.16,.075,.029),1.-smoothstep(.0,1.358,length(p-vec2(2.43,.86))));
	c+=vec3(.28,.079,.016)*(1.-smoothstep(.0,.863,length(p-vec2(3.78,.638))));
	c+=vec3(.044,.136,.145)*(1.-smoothstep(.0,1.98,length(p-vec2(1.17,1.413))));
	vec2 offset=p-vec2(2.96+.019*sin(age),.922);
	float body=mask(offset);
	c*=mix(1.,.016,body*silhouette);
	c*=.674+.61*water+.23*tears;
	c+=vec3(.047,.061,.064)*smoothstep(.63,.871,flow);
	c+=vec3(.091,.051,.013)*dawn;
	ALBEDO=c*glow;
}
