shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;

// U runs between locks, V follows the comb from the crown to the ends.
// The coarser bands remain when the finer strands are minified.
float strand(float x){
	float p=floor(x);
	float f=fract(x);
	vec2 r=fract(sin(vec2(p,p+1.)*43.1612)*39891.314);
	return mix(r.x,r.y,smoothstep(.0,1.,f));
}

void fragment(){
	float comb=UV.x*64.;
	float t=UV.y;
	float u=comb+.073*sin(5.3*t+.74*comb)+.064*sin(11.4*t+comb*.46);
	float grooves=strand(u*1.38);
	float sub=strand(u*6.9);
	float threads=strand(u*25.9);
	float filter_amount=smoothstep(.045,.571,fwidth(comb));
	float ridge=sin(u*4.21+sub*.711);
	float hairs=mix(.362*sub+.65*threads,.51,filter_amount);
	float value=.65+grooves*.57+ridge*.126+hairs*.227;
	vec3 pigment=COLOR.rgb*value;
	float gloss=smoothstep(.12,.72,grooves*.38+hairs*.73);
	NORMAL=normalize(NORMAL+TANGENT*(.108*ridge+.054*(hairs-.5)));
	float edge=1.-abs(dot(NORMAL,VIEW));
	ALBEDO=pigment+vec3(.019,.013,.011)*edge*edge;
	ROUGHNESS=.577-.172*gloss;
	SPECULAR=.179+gloss*.058;
}
