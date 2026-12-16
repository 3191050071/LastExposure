shader_type spatial;
render_mode blend_mix,unshaded,cull_disabled,depth_draw_never,shadows_disabled;
void fragment() {
	vec2 v=abs(UV*2.-1.);
	float dist=pow(pow(v.x,2.87)+pow(v.y,2.87),1./2.87);
	float fade=1.-smoothstep(.23,1.,dist);
	ALBEDO=vec3(.002,.001,.0008);
	ALPHA=fade*COLOR.a;
}
