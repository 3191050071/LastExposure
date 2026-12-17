shader_type spatial;
render_mode cull_disabled, diffuse_burley;
uniform sampler2D photograph : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D fiber : filter_linear_mipmap, repeat_enable;
uniform float separation : hint_range(0.,1.) = 0.;
uniform float grin : hint_range(0.,1.) = 0.;
uniform float flare : hint_range(0.,1.) = 0.;
uniform vec2 gaze = vec2(0.);
uniform float blink = 0.;
uniform bool outer = true;

float speck(vec2 p) {
	vec3 r = fract(p.xyx * .1031);
	r += dot(r, r.yzx + 33.33);
	return fract((r.x + r.y) * r.z);
}

void vertex(){
	float side = COLOR.r > .5 ? 1. : -1.;
	float line = .491 + .032 * sin(UV.y * 23.) + .011 * sin(UV.y * 127.);
	float part = clamp((separation - .324 * UV.y) * 1.49, 0., 1.);
	if (outer) {
		float fold = pow(max(0., 1. - 1.81 * abs(UV.x - line)), 1.32);
		float bend = part * fold * 3.23;
		VERTEX.x += side * (.096 * (1. - cos(bend)) + part * .056);
		VERTEX.z += .094 * sin(bend) - part * .032;
		VERTEX.y += .021 * part * side * sin(4. * UV.x + 3. * UV.y);
		NORMAL.x += side * sin(bend);
		NORMAL.z -= (1. - cos(bend));
		NORMAL = normalize(NORMAL);
	} else {
		float center = 1. - smoothstep(.097,.362,abs(UV.x-.538));
		VERTEX.z += center * grin * .005 * exp(-pow((UV.y-.57)*10.,2.));
		VERTEX.z -= center * grin * .008 * exp(-pow((UV.y-.704)*14.,2.));
	}
}
void fragment(){
	vec2 p = UV;
	vec2 paper = texture(fiber, UV * vec2(1.4, 2.12)).rg;
	float fleck = speck(floor(UV * vec2(702., 913.)));
	float stripe = speck(vec2(floor(UV.x * 386.), 3.));
	float line = .491 + .032 * sin(UV.y * 23.) + .011 * sin(UV.y * 127.);
	float edge = min(min(p.x, 1.-p.x), min(p.y, 1.-p.y));
	vec2 iris = vec2(abs(p.x-.501)-.2,p.y-.391);
	vec2 lip = vec2(p.x-.49,p.y-.718);
	vec2 st = p;
	if (!outer) {
		lip = vec2(p.x-.538,p.y-.698);
		float cheek = smoothstep(.03,.167,abs(lip.x))*(1.-smoothstep(.164,.347,abs(lip.x)));
		st.y += .041 * grin * (1.-smoothstep(.0,.157,abs(lip.y))) * cheek;
		st.x -= .026 * grin * sign(lip.x)*cheek*(1.-smoothstep(.0,.168,abs(lip.y)));
		iris = vec2(abs(p.x-.496)-.169,p.y-.392+(p.x-.5)*.036);
	}
	vec2 uv = outer ? st * vec2(.632,.546) + vec2(.181,.203) : st * vec2(.288,.536) + vec2(.354,.142);
	vec3 c = texture(photograph,uv).rgb;
	float bw = dot(c,vec3(.27,.59,.14));
	float ash = clamp(pow(bw,.747) * 1.57 - .081 + fleck*.05, .0, 1.);
	vec3 silver = mix(vec3(.751,.622,.487),vec3(.78,.811,.72),step(.4,bw)) * ash;
	c = mix(c,silver,outer ? .987 : .81);
	c *= (.81 + paper.r * .32);
	float stain = 1.-smoothstep(.002,.13,length(iris*vec2(.99,1.44))+.021*fleck);
	float slit = 1.-smoothstep(.013,.057,abs(iris.y)+.091*abs(iris.x)+.049*stripe);
	float ink = 1.-smoothstep(.002,.014,abs(iris.x+.005*sin(p.y*47.)+sign(p.x-.5)*.012)+.011*fleck);
	ink *= step(.0,iris.y)*(1.-smoothstep(.08,.53,iris.y));
	float scale = outer ? 1. : grin;
	float cut=lip.y+lip.x*lip.x*(outer ? 1.21 : .937)+.004*sin(lip.x*86.)+.002*fleck;
	float mouth=(1.-smoothstep(.002,.009+.01*scale,abs(cut)+.006*fleck))*(1.-smoothstep(.119,.224,abs(lip.x)));
	float cracks=mouth*smoothstep(.577,.89,stripe)*smoothstep(.09,.2,abs(lip.x));
	mouth+=cracks;
	c = mix(c, vec3(.004,.001,.003), clamp(stain*1.48+ink+mouth*.973*scale+slit*.83*scale,0.,1.));
	if (outer) {
		float side = COLOR.r > .5 ? 1. : -1.;
		float dist = (UV.x-line)*side;
		if(dist < -.002-fleck*.003)discard;
		c = mix(c,vec3(.703,.57,.45)*paper.r,(1.-smoothstep(.0,.013,dist+.009*fleck))*min(separation*2.,1.));
		if (!FRONT_FACING)c = vec3(.414,.26,.166)*paper.g;
	}
	float frame = 1.-smoothstep(.023,.03,edge+.009*fleck);
	c = mix(c,vec3(.74,.69,.582)*paper.r,frame);
	vec2 dot_eye=iris-vec2(gaze.x*sign(p.x-.5),gaze.y);
	float glint = (1.-smoothstep(.0015,.0095,length(dot_eye * vec2(1.,.81))))*(1.-blink);
	ALBEDO = c;
	ROUGHNESS = .852;
	EMISSION = c * (outer ? .233 : .352) + vec3(1.16,.704,.43) * glint * (1.+scale*1.74) + flare * vec3(.784,.663,.594);
}
