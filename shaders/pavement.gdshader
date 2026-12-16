shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
uniform sampler2D reflection : source_color, filter_linear, repeat_disable;
uniform sampler2D cement : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D grain : filter_linear_mipmap_anisotropic, repeat_enable;
uniform float age=0.;
uniform float shower=1.;
uniform float wet=1.;
uniform float planar=0.;
uniform float dawn=0.;
uniform bool simple=false;
varying vec3 world;

float hash(vec2 p) {
	vec3 q=fract(p.xyx*vec3(.1234,.1058,.1171));
	q+=dot(q,q.zyx+33.33);
	return fract((q.x+q.y)*q.z);
}
vec2 ripple(vec2 p, float moment) {
	vec2 cell=floor(p);
	float h=hash(cell+52.);
	float a=fract(moment*.867+h*31.);
	vec2 q=fract(p)-vec2(.5)+.37*(vec2(hash(cell),hash(cell+91.))-.5);
	float radius=length(q);
	float wave=radius-a*.36;
	float rim=sin(wave*106.)*(1.-smoothstep(.0,.092,abs(wave)));
	return q/max(.01,radius)*rim*smoothstep(0.,.12,a)*(1.-smoothstep(.12,.97,a))*step(.37,h);
}
void vertex() {
	world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment() {
	vec2 pt=world.xz;
	float dist=length(VERTEX);
	vec2 tile=pt/vec2(1.05,.67);
	tile.x+=floor(tile.y)*.5;
	float block=hash(floor(tile));
	vec2 edge=min(fract(tile),1.-fract(tile));
	float seam=1.-smoothstep(.003,.018,min(edge.x,edge.y));
	vec3 base=texture(cement,pt*.36).rgb;
	vec3 c=texture(grain,pt*.67).rgb;
	float streak=texture(cement,pt*vec2(.09,.52)).r;
	float var=(base.r*.58+streak*.64+block*.05);
	float pool=clamp((.64-var)*3.7+.14,0.,1.)*wet;
	vec2 pits=c.xy-.5;
	vec2 wind=vec2(sin(pt.x*8.+pt.y*7.+age*.57),sin(pt.x*2.-pt.y*21.-age*.86));
	vec2 rings=vec2(0.);
	if(!simple) {
		rings=ripple(pt*1.63,age*1.23)+ripple(pt*2.7+71.,age*1.65)*.69;
	}
	rings*=shower*(1.-smoothstep(8.,24.,dist));
	float far=1.-smoothstep(7.,31.,dist);
	vec2 bend=(pits*(.51-.422*pool)+.015*wind+.029*rings)*far;
	vec2 uv=vec2(SCREEN_UV.x,1.-SCREEN_UV.y);
	vec2 offset=bend*vec2(.29,.49)+vec2(0.,.072*(streak-.32)*(.84-.56*pool));
	offset.y+=.0009*sin(pt.y*79.+age*1.42)*shower;
	vec2 s=clamp(uv+offset,.002,.998);
	vec3 light=texture(reflection,s).rgb;
	if(!simple){
		vec2 bl=vec2(.00097,.0024)*(.917+.85*(1.-pool));
		light=(light*2.+texture(reflection,s+bl).rgb+texture(reflection,s-bl).rgb)*.25;
	}
	float facing=clamp(dot(NORMAL,VIEW),0.,1.);
	float shine=(.27+.59*pow(1.-facing,2.25))*(.27+.843*pool);
	vec3 paving=vec3(.064,.08,.084)*(.21+base.r*1.51)*(.916+.375*block);
	paving*=1.-.46*seam;
	ALBEDO=paving*(1.-.34*pool);
	METALLIC=.145;
	ROUGHNESS=clamp(.55-.43*pool+.142*seam+length(rings)*.19,.08,.82);
	SPECULAR=.52;
	NORMAL_MAP=vec3(.5+bend*.744,1.);
	NORMAL_MAP_DEPTH=1.;
	vec3 film=light*(1.-seam*.38)*shine*planar;
	film+=vec3(.076,.099,.126)*(length(rings)*.39+pool*.031)*(1.+dawn*.34);
	EMISSION=film;
}
