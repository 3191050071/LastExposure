shader_type spatial;
render_mode blend_add, unshaded, cull_disabled, depth_draw_never, shadows_disabled;
varying float opacity;
void vertex() {
	vec3 center=MODEL_MATRIX[3].xyz;
	float seed=COLOR.r;
	float rate=TIME*(.125+seed*.13);
	center.xz+=vec2(sin(rate*1.32+center.y*8.),cos(rate*.78+center.x*4.))*.08;
	center.y+=.18*sin(rate+center.z*3.);
	float dist=length(CAMERA_POSITION_WORLD-center);
	opacity=smoothstep(.24,.87,dist)*(1.-smoothstep(3.,7.,dist))*(.076+.11*COLOR.a)*(.73+.27*sin(TIME*1.47+center.x*7.4));
	float r=length(MODEL_MATRIX[0].xyz);
	MODELVIEW_MATRIX=VIEW_MATRIX*mat4(vec4(INV_VIEW_MATRIX[0].xyz*r,0.),vec4(INV_VIEW_MATRIX[1].xyz*r,0.),vec4(INV_VIEW_MATRIX[2].xyz*r,0.),vec4(center,1.));
}
void fragment(){
	ALBEDO=vec3(.85,.69,.52);
	ALPHA=(1.-smoothstep(.13,.5,length(UV-.5)))*opacity;
}
