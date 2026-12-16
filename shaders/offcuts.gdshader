shader_type spatial;
render_mode cull_disabled, diffuse_burley;
uniform sampler2D sheet : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform int material_kind = 0;
varying vec4 cuts;
void vertex() {
	cuts = INSTANCE_CUSTOM;
	if(material_kind!=1) {
		float end = sign(UV.y-.5)*pow(abs(UV.y-.5),1.71);
		VERTEX.z += (sin(TIME*5.21+cuts.y*46.+UV.y*3.14)*.17+.085)*end;
	}
}
void fragment() {
	vec2 p = UV;
	if (material_kind == 1){
		// Asymmetric triangular pieces. A bright ridge on the broken edge.
		float mid = .12 + .73*cuts.z;
		float split = .075+.36*cuts.x;
		float ridge = mix(mid,.5,p.y);
		float radius = min(p.y*(.48+split)+.052,.48);
		float t = radius-abs(p.x-ridge);
		t=min(t,1.-p.y-(.026+.35*cuts.y)*p.x);
		t=min(t,p.x+p.y*(.62+cuts.w)-.152*cuts.z);
		t=min(t,1.-p.x-p.y*.16*cuts.w);
		if (t<0.0) discard;
		float side = abs(dot(normalize(NORMAL),VIEW));
		float rim = 1.-smoothstep(.0,.029,t);
		float gleam = pow(clamp(dot(reflect(-VIEW,normalize(NORMAL)),normalize(vec3(.3,.7,.6))),0.,1.),14.);
		vec3 cold = mix(vec3(.042,.072,.088),vec3(.457,.578,.613),side*side);
		cold *= .684+.492*cuts.x;
		ALBEDO=cold;
		METALLIC=.46;
		ROUGHNESS=.234;
		EMISSION=cold*(.127+gleam*1.04+rim*.708);
	} else {
		float id = floor(cuts.x*15.99);
		vec2 atlas=vec2(mod(id,4.),floor(id*.25));
		vec2 co = p;
		bool tape = material_kind==2;
		if (tape){
			if(abs(p.x-.5)>.414 && abs(p.x-.5)<.479 && fract(p.y*17.)>.421) discard;
			co.y = fract(p.y*3.);
			co.x = clamp(p.x*1.276-.138,0.,1.);
		}
		vec3 rgb=texture(sheet,(atlas+clamp(co,vec2(.025),vec2(.975)))*.25).rgb;
		float outside=step(tape?.379:.435,abs(p.x-.5))+step(.439,abs(co.y-.5));
		if(tape) {
			ALBEDO=mix((vec3(.777)-rgb)*vec3(.34,.156,.072),vec3(.014,.009,.009),min(1.,outside));
			ROUGHNESS=.301;
			METALLIC=.271;
		} else {
			ALBEDO=mix(rgb,vec3(.671,.563,.421),min(1.,outside));
			if (!FRONT_FACING) ALBEDO=mix(ALBEDO,vec3(.592,.527,.406),.86);
			ROUGHNESS=.711;
		}
		EMISSION=ALBEDO*.037;
	}
	if (!FRONT_FACING) NORMAL=-NORMAL;
}
