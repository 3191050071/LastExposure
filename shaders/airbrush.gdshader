shader_type spatial;
render_mode cull_disabled, diffuse_burley;
uniform sampler2D paper: filter_linear_mipmap,repeat_enable;
uniform sampler2D photo: source_color,filter_linear_mipmap_anisotropic,repeat_disable;
uniform float seconds = .0;
void fragment(){
	vec2 uv=UV;
	vec3 grain=texture(paper,uv*1.42).rgb;
	float wave=sin(length(uv-vec2(.58,.45))*89.-seconds*6.1);
	float swirl=sin(47.*uv.x+wave*.674+seconds*3.07);
	uv+=vec2(wave,swirl)*(.0021+.0022*exp(-seconds*.9));
	vec2 p=uv*vec2(.485,.931)+vec2(.258,.016);
	vec2 mouth=(p-vec2(.507,.518))*vec2(1.5,1.);
	vec2 eye=(p-vec2(.565,.417))*vec2(1.5,1.);
	float masking=smoothstep(.41,1.17,seconds);
	// The darkroom pencil removes the mole first. The mouth follows.
	float line=smoothstep(.873,1.679,seconds+grain.x*.044);
	float corner=smoothstep(.0,.103,abs(mouth.x));
	p.y+=.064*line*corner*exp(-abs(mouth.y)*22.)*(1.-smoothstep(.087,.152,abs(mouth.x)));
	p.x-=.016*sign(mouth.x)*line*corner*exp(-abs(mouth.y)*24.)*(1.-smoothstep(.091,.157,abs(mouth.x)));
	vec3 ink=texture(photo,p).rgb;
	ink=mix(ink,texture(photo,p+vec2(.012,.014)).rgb,masking*(1.-smoothstep(.0,.009,length(eye))));
	float oval=abs(mouth.y+.088*pow(min(abs(mouth.x)*8.9,1.),2.19))+.061*abs(mouth.x)+grain.r*.009;
	float smile=(1.-smoothstep(.008,.017,oval))*(1.-smoothstep(.086,.122,abs(mouth.x)));
	ink=mix(ink,vec3(.11,.004,.004),smile*.84*line);
	float density=dot(ink,vec3(.309,.581,.11));
	float wet=smoothstep(.12,.624,seconds+.174*grain.r-.12*uv.y);
	vec3 developed=mix(vec3(.005,.003,.002),vec3(.95,.861,.721),pow(density,.797));
	vec3 raw=vec3(.823,.763,.593);
	float frame=min(min(UV.x,1.-UV.x),min(UV.y,1.-UV.y));
	vec3 c=mix(raw,developed,wet*smoothstep(.035,.036,frame)*step(UV.y,.903));
	float exposed=1.+.047*wave+.044*swirl;
	c*=grain*.53+.719;
	ALBEDO=c*exposed;
	ROUGHNESS=.369;
	SPECULAR=.177;
	EMISSION=c*vec3(.22,.138,.108)*exposed;
}
