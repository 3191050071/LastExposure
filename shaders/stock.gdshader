shader_type canvas_item;
render_mode unshaded;
uniform float elapsed=0.;
uniform float aim=0.;
uniform float fear=0.;
uniform float freedom=0.;
uniform float lamp_gain=1.;
uniform float flash=0.;
uniform float shut=0.;
uniform float shock=0.;
uniform float fade=1.;
uniform float cover=0.;
uniform float red=0.;
uniform float darkness=0.;
uniform float noise_level=1.;
uniform float optics=1.;
uniform float aspect=1.777778;
uniform float distortion=.012;
uniform bool reduced=false;
uniform bool economy=false;
uniform vec2 focuspoint=vec2(.753,.47);

float random(vec2 p){
	vec3 p3=fract(p.xyx*vec3(.1031,.1030,.0973));
	p3+=dot(p3,p3.yzx+33.33);
	return fract((p3.x+p3.y)*p3.z);
}
float edge_line(vec2 p,float seed,float tick){
	float x=random(vec2(floor(tick*.16),seed));
	float scratch=1.-smoothstep(.0,.00093,abs(p.x-x+.0004*sin(p.y*72.+tick)));
	return scratch*step(.86,random(vec2(seed,floor(tick*.235))));
}
void fragment(){
	vec2 uv=UV;
	vec2 q=uv-.5;
	vec2 r=q*vec2(aspect,1.);
	float rad=length(q);
	float f=max(fear,shock*.51);
	float t=floor(elapsed*22.);
	float film=random(vec2(t,71.9));
	float sub=fract(elapsed*.647+q.y);
	float rough=random(vec2(t,floor(UV.y*91.)));
	float static_noise=random(floor(uv*vec2(1420.,817.))+t*4.79);
	float harsh=reduced?.13:1.;
	float wobble=max(0.,rough-.89)*.057*shock*harsh;
	vec2 s=uv+(dot(q,q)-.194)*q*(distortion+.027*aim+.028*f);
	s.x+=wobble+cover*.00079*(film-.5)+.002*shock*harsh*sin(18.*sub);
	s.y+=(film-.5)*(.0012*aim+.00078*cover+.009*f*harsh);
	float fringe=optics*(.00092+.0014*aim+.00394*f)*(.42+rad);
	vec3 color=texture(TEXTURE,clamp(s,.001,.999)).rgb;
	if(!economy){
		color.r=texture(TEXTURE,clamp(s+fringe*q,.001,.999)).r;
		color.b=texture(TEXTURE,clamp(s-fringe*q,.001,.999)).b;
	}
	float lum=dot(color,vec3(.251,.663,.086));
	vec3 base=mix(vec3(lum),color,1.-.32*f);
	vec3 lows=vec3(.022,.047,.049);
	vec3 highs=vec3(1.079,1.022,.96);
	base=base*highs+lows*(1.-smoothstep(.0,.346,lum));
	base=mix(base,base*base*(3.-2.*base),.147);
	base=clamp((base-vec3(.025,.022,.023))*1.041,.0,1.);
	// The finder is cold silver, with coarse emulsion in the shadows.
	vec3 silver=vec3(.87,1.041,1.019)*(.031+smoothstep(.0,.997,pow(max(lum,.0),.823))*.929);
	silver=mix(silver,color,.14);
	color=mix(base,silver,aim);
	if (cover>0.) {
		float under=1.-smoothstep(.16,.696,uv.x);
		vec3 tint=vec3(.39,.522,.503)+vec3(.67,.504,.441)*smoothstep(.409,.697,uv.x);
		vec3 bg=base*tint*(1.-under*.868);
		bg+=vec3(.016,.025,.023)*under;
		color=mix(color,bg,cover);
	}
	float vignette=dot(r*vec2(.697,1.),r*vec2(.697,1.));
	color*=1.-smoothstep(.083,.698,vignette)*(.565+.286*f+.11*aim);
	color*=1.-.24*cover*smoothstep(.226,.879,length((uv-focuspoint)*vec2(1.,.88)));
	color*=mix(1.,.62,darkness);
	color=mix(color,vec3(dot(color,vec3(.333)))*vec3(.97,.39,.29),red*.69);
	color+=vec3(.178,.001,.0)*f*smoothstep(.197,.632,rad)*(.61+.23*sin(elapsed*8.477));
	color=mix(color,color*vec3(.8,.326,.224),f*.19);
	float grain=(static_noise-.5)*(1.-.542*lum);
	color+=(.034+.029*aim+.047*f+.112*shock)*grain*noise_level;
	color+=vec3(.073)*noise_level*(aim+.61*cover+f)*(edge_line(uv,2.13,t)+edge_line(uv,4.4,t));
	color*=1.+(.004+.014*aim+.018*cover)*(film-.5);
	if(shock>.0) {
		color=mix(color,vec3(static_noise*.76),shock*harsh*(.084+.34*step(.94,rough)));
	}
	color=pow(max(color,vec3(.0)),vec3(1./lamp_gain));
	float slit=1.-smoothstep(.49-shut*.537,.526-shut*.537,abs(q.y));
	color*=slit;
	color=mix(color,vec3(1.,.921,.771),flash*(reduced?.121:.808));
	COLOR=vec4(mix(color,vec3(.008,.009,.009),fade),1.);
}
