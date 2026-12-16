shader_type spatial;
render_mode unshaded;
uniform float phase;
uniform float dark;
float hash(vec2 v){return fract(6423.891*sin(dot(v,vec2(52.97,24.32))));}
void fragment(){
	vec2 p=UV;
	vec2 q=p-.5;
	p+=q*dot(q,q)*.142;
	float t=floor(mod(phase,6.4)*12.)/12.;
	vec3 cream=vec3(.93,.756,.483);
	vec3 ink=vec3(.061,.085,.052);
	vec3 c=mix(vec3(.183,.59,.617),cream,smoothstep(.0,.646,p.y));
	if(length((p-vec2(.213,.238))*vec2(1.,.782))<.086)c=vec3(.903,.229,.062);
	if(p.y>.446+.034*sin(19.*p.x)+.061*cos(12.*p.x))c=vec3(.041,.186,.154);
	if(p.y>.57){
		c=vec3(.061,.417,.382);
		float v=sin(p.x*41.+p.y*119.+t*3.)+cos(p.y*227.+t*1.6);
		c+=.181*smoothstep(1.274,1.652,v);
	}
	vec2 b=p-vec2(t*.193-.12,.716+.01*cos(6.12*t));
	if(abs(b.x)<.107-.964*b.y && b.y>-.007 && b.y<.046)c=mix(cream,vec3(1.,.912,.749),step(b.x,.0));
	if(b.y<-.007 && b.y>-.143 && abs(b.x+.016)<(b.y+.151)*.515)c=cream;
	float arc=length((p-vec2(.619,.751))*vec2(1.,.801));
	if(arc>.182&&p.y<.752&&p.y>.35+abs(p.x-.619)*.264){
		c=ink;
		if(p.y>.369+abs(p.x-.619)*.264&&arc>.205)c=vec3(.618,.157,.064);
	}
	float static_fx=hash(floor(UV*vec2(386.,253.))+floor(phase*17.));
	c+=.062*static_fx;
	c*=1.-.151*cos(UV.y*1209.);
	c*=1.-.48*dot(q,q);
	ALBEDO=mix(c*1.42,vec3(.021,.026,.018)*static_fx,dark);
}
