shader_type spatial;
render_mode cull_disabled, diffuse_burley;
uniform sampler2D album:source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform vec2 left_eye;
uniform vec2 right_eye;
uniform vec2 gaze;
uniform float lid=0.;
uniform float decay=0.;
uniform float smile=0.;
uniform float print_strength=.1;
uniform float remember=0.;
uniform float speaking=0.;
uniform float lip_level=61.8;

// The portrait is tilted on the paper. Use coordinates along the eyes so
// the jaw opens vertically in the face, even when the head is turned.
vec2 face_point(vec2 uv){
	vec2 eye_axis=normalize(right_eye-left_eye);
	vec2 d=uv*vec2(900.,600.)-.5*(left_eye+right_eye);
	return vec2(dot(d,eye_axis),dot(d,vec2(-eye_axis.y,eye_axis.x)));
}

void vertex(){
	if(speaking>.001){
		vec2 p=face_point(UV);
		float hinge=smoothstep(lip_level-2.9,lip_level+7.6,p.y)*(1.-smoothstep(15.,78.,abs(p.x)));
		float angle=.069*speaking*hinge;
		mat2 pitch=mat2(vec2(cos(angle),sin(angle)),vec2(-sin(angle),cos(angle)));
		vec2 pivot=vec2(.077,.024);
		VERTEX.yz=pivot+pitch*(VERTEX.yz-pivot);
		NORMAL.yz=pitch*NORMAL.yz;
	}
}

float pencil(vec2 p, vec2 a, vec2 b, float width){
	vec2 path=b-a;
	float f=clamp(dot(p-a,path)/dot(path,path),.0,1.);
	float d=length((p-a)-f*path);
	return (1.-smoothstep(.05,width,d))*sin(f*3.14159);
}

void fragment(){
	vec2 uv=UV;
	vec2 pixels=UV*vec2(900.,600.);
	vec2 near=length(pixels-left_eye)<length(pixels-right_eye) ? left_eye : right_eye;
	vec2 eye=pixels-near;
	float sclera=1.-smoothstep(4.,10.6,length(eye*vec2(.56,1.43)));
	vec2 shift=vec2(gaze.x*2.7,gaze.y*1.33);
	uv-=shift/vec2(900.,600.)*sclera;
	vec2 centre=(left_eye+right_eye)*.5;
	vec2 cheek=pixels-centre;
	float lip_edge=1.-smoothstep(.0,23.,length(vec2(abs(cheek.x)-24.,(cheek.y-54.)*1.06)));
	uv.y+=smile*lip_edge*.0114;
	uv.x-=sign(cheek.x)*smile*lip_edge*.0043;
	vec3 c=texture(album,uv).rgb;
	if(speaking>.001){
		vec2 p=face_point(uv);
		float v=p.y-lip_level+.0037*p.x*p.x;
		float opening=(1.-smoothstep(7.,22.,abs(p.x)))*speaking;
		float inside=1.-smoothstep(1.56*opening,1.56*opening+.83,abs(v-.61));
		c=mix(c,vec3(.036,.009,.006),inside*min(1.,opening*1.9));
	}
	// On the test exposure the retoucher's ink is lifting. These are the
	// same three creases and the little diagonal mark as on the enlargements.
	if(remember>.001){
		float wrinkles=0.;
		for(int k=-1;k<2;k++){
			vec2 a=vec2(294.,280.+1.25*float(k));
			vec2 b=vec2(309.,281.+6.4*float(k));
			vec2 curve=vec2(.0,.91*sin((pixels.x-294.)*.211));
			wrinkles+=pencil(pixels-curve,a,b,1.29);
		}
		vec2 at=pixels+vec2(.21*cos(pixels.y*1.08),.0);
		float scar=pencil(at,vec2(286.,301.),vec2(298.,329.),1.18);
		float shine=pencil(at+vec2(1.,.0),vec2(286.,301.),vec2(298.,329.),1.61);
		c*=1.-.53*remember*(scar+wrinkles);
		c+=vec3(.18,.131,.096)*remember*shine;
	}
	vec2 tangent=normalize(right_eye-left_eye);
	float u=abs(dot(cheek,tangent));
	float jaw=dot(cheek,vec2(-tangent.y,tangent.x));
	float band=smoothstep(54.,73.,u+smoothstep(14.,62.,jaw)*8.)*smoothstep(-18.,19.,jaw);
	band=max(band,smoothstep(74.,95.,jaw));
	c=mix(c,vec3(.513,.247,.148),band);
	vec3 lip=texture(album,uv-vec2(0.,8.5/600.)).rgb;
	c=mix(c,lip,lid*sclera);
	float ink=1.-smoothstep(.6,8.,length(eye*vec2(.746,1.54)));
	float y=dot(c,vec3(.268,.642,.09));
	float scratch=sin(pixels.y*6.8+pixels.x*2.81)*.024;
	vec3 paper=vec3(.746,.811,.727)*pow(y,.819);
	paper*=1.-smoothstep(.13,.99,decay)*.32;
	c=mix(c,paper,decay);
	c=mix(c,vec3(.002),ink*decay);
	c+=scratch*decay;
	ALBEDO=c*(OUTPUT_IS_SRGB ? .88 : 1.057);
	ROUGHNESS=.727;
	SPECULAR=.136;
	float glint=1.-smoothstep(.25,1.46,length(eye-shift));
	EMISSION=c*print_strength+vec3(.929,.691,.386)*glint*decay;
}
