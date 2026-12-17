shader_type spatial;
render_mode blend_mix, depth_draw_never, shadows_disabled;

// Coordinates in millimetres. UV.y increases in the direction of the toes.
float drop(vec2 xy) {
	vec2 cell=floor(xy);
	vec2 seed=fract(sin(vec2(dot(cell,vec2(27.1,58.7)),dot(cell,vec2(117.3,13.8))))*9415.63);
	vec2 p=fract(xy)-(.23+.54*seed);
	return length(p)-(.012+seed.x*seed.y*.23);
}

void fragment() {
	vec2 p=(UV-.5)*vec2(230.,374.);
	float aa=clamp(.58*fwidth(p.y),.85,7.);
	float ball=(length((p-vec2(3.,66.))/vec2(58.,83.))-1.)*58.;
	float heel=(length((p+vec2(4.,87.))/vec2(44.,47.))-1.)*44.;
	float bridge=max(abs(p.x-33.)-6.,abs(p.y+29.)-39.);
	float edge=min(min(heel,ball),bridge);
	float teeth=abs(fract((p.y-.34*abs(p.x)+5.)/24.)-.5)*24.;
	float rib=smoothstep(2.-aa,2.+aa,teeth);
	float cut=mix(rib,1.,smoothstep(-10.,-6.,edge));
	float spray=drop(p*.059);
	float beads=(1.-smoothstep(-.043,.064,spray))*(1.-smoothstep(17.,46.,edge));
	float sole=1.-smoothstep(-aa,aa,edge);
	float rim=1.-smoothstep(1.6,4.+aa,abs(edge+1.));
	float grit=fract(sin(dot(floor(p*.32),vec2(32.41,67.02)))*3445.14);
	float glint=rim*(.26+.46*grit)+.33*beads;
	ALBEDO=vec3(.018,.031,.031)+vec3(.24,.31,.29)*glint;
	EMISSION=vec3(.066,.112,.107)*glint*(OUTPUT_IS_SRGB ? 3.15 : 1.);
	ROUGHNESS=.19+.13*grit;
	SPECULAR=.41;
	ALPHA=max(sole*(.14+.79*cut),beads*.79)*(.79+.21*grit);
}
