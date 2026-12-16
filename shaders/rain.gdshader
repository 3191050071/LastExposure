shader_type spatial;
render_mode unshaded,cull_disabled;
uniform vec3 sky : source_color=vec3(.11,.26,.31);
uniform float brightness=1.;
uniform float lightning=0.;
varying vec3 world;

void vertex(){world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}

float hash(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx)*.1031);
	p3 += dot(p3,p3.yzx+33.33);
	return fract((p3.x+p3.y)*p3.z);
}

vec3 raindrops(vec2 uv,float tick) {
	uv*=vec2(1.,.22);
	vec2 id=floor(uv);
	uv.y+=hash(vec2(id.x,41.))*8.-tick*(.48+.44*hash(vec2(id.x,5.7)));
	id=floor(uv);
	vec2 p=fract(uv)-.5;
	float seed=hash(id);
	p.x+=.62*(seed-.5)+.042*sin((uv.y+id.x)*17.);
	p.y+=.18*sin(tick+seed*7.);
	float d=length(p*vec2(1.,2.34));
	float drop=1.-smoothstep(.065,.135,d);
	float trail=(1.-smoothstep(.009,.049,abs(p.x)))*smoothstep(-.48,-.11,p.y)*(1.-step(0.,p.y));
	return vec3((drop+trail*.38)*p.xy,.25*trail+drop*max(.042,-p.x-p.y));
}

float halo(vec2 uv,vec2 center,vec2 size){
	return exp(-length((uv-center)/size));
}

void fragment(){
	vec3 v=normalize(CAMERA_POSITION_WORLD-world);
	vec2 uv=UV+vec2(v.x*.21,-v.y*.09);
	vec3 g=raindrops(UV*vec2(23.,10.),TIME*.78);
	g+=raindrops(UV*vec2(53.,23.)+4.,TIME*.62);
	g+=raindrops(UV*vec2(103.,46.)-3.,TIME*.24)*.56;
	uv+=g.xy*.231;
	float y=uv.y;
	vec3 city=sky*(.82+.58*max(0.,1.-y));
	vec2 b=vec2(uv.x*8.,uv.y*9.);
	float roof=.15+.329*hash(vec2(floor(b.x),.3));
	city*=1.-smoothstep(roof-.09,roof+.09,y)*.74;
	vec2 tiles=vec2(uv.x*36.,uv.y*14.);
	float lit=hash(floor(tiles));
	vec2 wc=abs(fract(tiles)-.5);
	if(lit>.766 && y>roof+.062){
		float w=exp(-length(wc*vec2(4.,4.72)));
		city+=mix(vec3(.032,.146,.175),vec3(.32,.147,.046),step(.949,lit))*w;
	}
	float shimmer=sin(TIME*7.44)*.011+.985;
	city+=vec3(.028,.264,.329)*halo(uv,vec2(.36,.38),vec2(.14,.24));
	city+=vec3(.672,.038,.009)*halo(uv,vec2(.702,.52),vec2(.065,.31))*shimmer;
	city+=vec3(.406,.212,.076)*halo(uv,vec2(.229,.71),vec2(.072,.14));
	city+=vec3(.174,.393,.492)*halo(uv,vec2(.519,.64),vec2(.03,.073));
	city+=vec3(.96,.236,.019)*halo(uv,vec2(.845,.689),vec2(.04,.04));
	float streak=hash(floor(UV*vec2(426.,1.)));
	float dust=hash(floor(UV*vec2(1700.,830.)));
	float grime=(.67+.19*streak+.21*dust);
	float falls=step(.976,hash(floor((UV+vec2(-.076*UV.y,-TIME*.82))*vec2(460.,31.))));
	city+=g.z*vec3(.149,.297,.327)+falls*.041;
	city*=grime*brightness;
	ALBEDO=city+vec3(.52,.72,.95)*lightning*(1.-.68*y);
}
