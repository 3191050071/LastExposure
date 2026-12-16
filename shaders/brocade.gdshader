shader_type spatial;
render_mode cull_disabled;
uniform float lifted=0.;
uniform float phase=0.;
varying float peeled;
varying vec2 coordinates;

void vertex(){
	coordinates=VERTEX.xy;
	float col=floor(UV.x);
	float height=(1.-UV.y)*2.04;
	float edge=.11+.58*fract(sin(col*4.716)*6543.);
	float t=clamp(lifted*1.86-edge,0.,1.);
	float length=t*(.31+1.455*fract(sin(col*2.51+1.)*364.821));
	float q=max(0.,length-height);
	float a=q*4.81+sin(phase*.85+col)*.11;
	peeled=q;
	VERTEX.y+=q-.209*sin(a)*smoothstep(.0,.119,q);
	VERTEX.z+=.311*(1.-cos(a))*smoothstep(.0,.109,q)+q*.111;
}

void fragment(){
	vec2 p=coordinates*vec2(5.,4.);
	p.x+=.5*floor(p.y);
	p=fract(p)-.5;
	p=abs(p);
	float leaf=abs(length((p-vec2(.138,.271))*vec2(1.,.487))-.085);
	float line=abs(p.x+p.y*.514-.24);
	float flower=1.-smoothstep(.001,.017,min(leaf,line));
	float pat=1.-smoothstep(.011,.032,abs(length(p)-.055));
	float dots=fract(sin(dot(floor(coordinates*508.),vec2(62.55,68.))) * 19048.);
	vec3 silk=vec3(.611,.507,.321)*(.95+.072*dots);
	silk=mix(silk,vec3(.231,.16,.107),(.482*flower+.347*pat));
	if(!FRONT_FACING){
		silk=vec3(.108,.139,.129)*(.97+.23*dots);
		silk+=.31*step(.71,fract(p.y*52.));
	}
	ALBEDO=silk*COLOR.rgb*(1.-.334*smoothstep(.0,.44,peeled));
	ROUGHNESS=.846;
	SPECULAR=.14;
}
