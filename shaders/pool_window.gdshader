shader_type spatial;
render_mode unshaded, cull_disabled;
uniform float phase;
uniform float dark;
float random(vec2 uv){return fract(sin(dot(uv,vec2(52.51,61.279)))*42334.67);}
void fragment(){
	vec2 p=UV*vec2(1.5,1.);
	vec3 sky=mix(vec3(.012,.057,.097),vec3(.086,.271,.304),smoothstep(.01,.719,p.y));
	for(int i=0;i<3;i++){
		float id=float(i);
		float size=7.-id*1.62;
		vec2 grid=p*size+vec2(id*.22,.0);
		float width=floor(grid.x);
		float roof=.157+random(vec2(width,71.+id))*.38+.238*id;
		if(p.y>=roof){
			sky=vec3(.032,.091,.108)/(1.+id*2.18);
			vec2 frame=(grid-vec2(.0,roof*size))*vec2(9.,11.);
			if(random(floor(frame)+id)>.827 && max(abs(fract(frame.x)-.46),abs(fract(frame.y)-.51))<.31){
				float light=random(floor(frame)*vec2(51.,113.));
				sky=mix(vec3(.131,.327,.327),vec3(.813,.54,.243),light);
			}
		}
	}
	for(int i=0;i<2;i++){
		vec2 d=vec2(p.x*93.+float(i)*.334,p.y*7.33);
		float a=random(vec2(floor(d.x),float(i)+.61));
		d.y-=phase*(1.66+1.73*a)+a*100.;
		float streak=(1.-smoothstep(.0,.121,abs(fract(d.x)-.5)))*(1.-smoothstep(.0,.261,abs(fract(d.y)-.5)));
		sky+=.176*vec3(.072,.367,.455)*streak;
	}
	ALBEDO=sky*(1.-.95*dark)*(.71+.34*smoothstep(.0,.41,UV.y));
}
