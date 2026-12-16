shader_type canvas_item;
render_mode unshaded;

uniform float moment=0.0;
uniform float wet=0.0;
uniform float progress=0.0;
uniform float target=0.65;
uniform sampler2D fiber : source_color, repeat_enable, filter_linear;

float hash(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * vec3(.1031,.1030,.0973));
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x+p3.y)*p3.z);
}

void fragment(){
	vec2 uv=UV;
	float salt=hash(floor(uv*vec2(831.,554.)));
	vec2 st=uv*vec2(1.5,1.);
	vec3 grain=texture(fiber,.71*st+vec2(.05,.11)).rgb;
	float age=dot(grain,vec3(.29,.57,.14));
	float wave=sin(length((st-vec2(1.31,.71)))*42.-moment*6.44)+sin(st.x*42.+st.y*16.+moment*3.32);
	float current=sin(st.y*22.+moment*1.87)+sin(st.x*11.-st.y*17.+moment*1.81);
	vec2 shift=vec2(.0017*wave,.0025*current)*wet;
	vec3 emulsion=texture(TEXTURE,clamp(uv+shift,vec2(.0),vec2(.999))).rgb;
	float luma=dot(emulsion,vec3(.29,.62,.09));
	float n=clamp(progress/target,0.,1.4);
	float density=smoothstep(.015,1.,n-.088*wave*(1.-n)-.041*current+(.57-age)*.619+salt*.076);
	float veil=smoothstep(1.12,1.55,n);
	vec3 reprint=vec3(.035,.006,.013)+vec3(1.12,.482,.323)*pow(luma,.695)+emulsion*.24;
	vec3 base=vec3(.985,.536,.393)*(.49+age*.788);
	vec3 color=mix(base,reprint,density);
	color*=1.-veil*.76;
	float edges=length((uv-.5)*vec2(.9,.9));
	color*=1.-pow(edges,3.)*.784;
	color+=vec3(.066,.051,.028)*(grain.r+salt-.87);
	color+=vec3(.18,.047,.014)*smoothstep(1.68,1.981,wave)*wet*(.26+.64*uv.y);
	color+=vec3(.13,.033,.025)*smoothstep(1.75,2.,current)*wet;
	COLOR=vec4(color,1.);
}
