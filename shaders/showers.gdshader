shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never, shadows_disabled, fog_disabled;
uniform float age=0.;
uniform float wind=.31;
uniform float intensity=1.;
uniform float bolt=0.;
varying float alpha;
void vertex(){
	vec3 p=MODEL_MATRIX[3].xyz;
	vec4 v=INSTANCE_CUSTOM;
	float drop=fract(v.x+age*(.91+v.z*.739));
	p.y=(1.-drop)*9.52;
	p.x+=wind*drop+sin(p.z*1.57+age*1.76)*(.07+.15*v.z);
	float dist=distance(p,CAMERA_POSITION_WORLD);
	alpha=v.y*(.082+.145*v.z)*smoothstep(.33,1.09,dist)*(1.-smoothstep(11.,23.,dist));
	alpha*=smoothstep(-.011,.31,p.y);
	vec3 right=INV_VIEW_MATRIX[0].xyz;
	p+=right*VERTEX.x*(.009+.002*dist)*(.5+.7*v.w);
	p+=vec3(-wind*.131,1.,.015)*VERTEX.y*(.139+.16*v.w);
	POSITION=PROJECTION_MATRIX*VIEW_MATRIX*vec4(p,1.);
}
void fragment(){
	vec2 q=abs(UV-.5)*2.;
	float streak=(1.-smoothstep(.0,1.,q.x))*(1.-q.y*q.y);
	ALBEDO=vec3(.387,.553,.629)+vec3(.54,.65,.76)*bolt;
	ALPHA=alpha*streak*intensity;
}
