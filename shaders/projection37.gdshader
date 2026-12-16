shader_type spatial;
render_mode diffuse_burley, cull_disabled;
// The registration marks live on the creased lake muslin. Optical silhouettes
// use the props' orthographic negatives, including on the compatibility driver.
uniform sampler2D picture : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D seat : filter_linear_mipmap, repeat_disable;
uniform sampler2D stand : filter_linear_mipmap, repeat_disable;
uniform sampler2D figure : filter_linear_mipmap, repeat_disable;
uniform vec3 centers = vec3(-1.2,0.,1.2);
uniform vec3 power = vec3(1.);
uniform vec3 fitted = vec3(0.);
uniform float cursor = -1.;
uniform float rise = 0.;
uniform float activity = 1.;
uniform float pulse = 0.;

float brass(vec2 p, float active, float latched) {
	float L=length(p);
	float circle=1.-smoothstep(.004,.011,abs(L-.070));
	float tack=1.-smoothstep(.011,.026,L);
	float mark=(1.-smoothstep(.004,.01,abs(p.x)))*(1.-smoothstep(.064,.102,abs(p.y)));
	float glow=(1.-smoothstep(.04,.17,L))*(.08+.16*active);
	return max(tack,max(mark,circle))*(.57+active*.39+latched*.2)+glow;
}
void fragment(){
	vec2 p=(vec2(UV.x,1.-UV.y)-vec2(.5,0.))*vec2(5.082,2.84);
	vec3 paint=texture(picture,UV).rgb*COLOR.rgb;
	vec3 c=paint;
	vec3 outline=vec3(0.);
	vec3 halo=vec3(0.);
	vec3 level=vec3(1.91,2.23,1.91);
	vec3 pin=vec3(-1.34,0.,1.34);
	vec3 tack=vec3(.0);
	for(int i=0;i<3;i++){
		float x=centers[i];
		vec2 d=p-vec2(x,1.35);
		float h=i==1 ? 3.15 : 3.64;
		vec2 uv=vec2(.5+(p.x-x)/h,.962-p.y/h);
		float shade= i==1 ? textureLod(stand,uv,2.5).r : textureLod(seat,uv,2.4).r;
		halo[i]=power[i]*(1.-smoothstep(.52,1.84,length(d*vec2(1.15,.86))));
		outline[i]=shade*power[i];
		float active=1.-step(.45,abs(cursor-float(i)));
		float aim=1.-smoothstep(.009,.019,abs(p.x-x));
		aim*=1.-smoothstep(.08,.17,abs(p.y-level[i]));
		if(p.y>level[i])aim=0.;
		tack+=vec3(.96,.57,.22)*aim*power[i]*(.16+active*.56);
		vec3 metal=mix(vec3(1.,.62,.17),vec3(.16,1.,.72),fitted[i]);
		tack+=metal*brass(p-vec2(pin[i],level[i]),active,fitted[i])*(.51+active*(.34+.14*pulse));
	}
	vec3 glow=halo.x*vec3(1.,.58,.23)+halo.y*vec3(.92,.81,.55)+halo.z*vec3(.28,.65,1.);
	float residual=1.-clamp(dot(power,vec3(.57)),0.,1.);
	vec2 ghost_uv=vec2(.5+(p.x-.056+.015*sin(p.y*7.+pulse))/2.66,.955-p.y/(2.02+rise*.97));
	float hair=textureLod(figure,ghost_uv,2.).r;
	float mask=1.-clamp((1.-outline.x*.90)*(1.-outline.y*.90)*(1.-outline.z*.90),0.,1.);
	float hidden=max(mask,hair*(.27+.72*residual));
	c*=1.-hidden*.988;
	vec3 red=vec3(.97,.055,.017)*residual*(.237+.55*exp(-.6*length(p-vec2(.0,1.4))));
	vec3 lit=c*(glow*.811+red)+(.087*glow+.31*red)*(1.-hidden);
	lit+=tack*(1.-smoothstep(.0,.39,rise));
	ALBEDO=mix(paint,c,activity);
	EMISSION=mix(.019*paint,lit,activity);
	ROUGHNESS=.87;
	SPECULAR=.07;
}
