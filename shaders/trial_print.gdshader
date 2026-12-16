shader_type canvas_item;
render_mode unshaded;
uniform sampler2D developed: hint_screen_texture, filter_linear, repeat_disable;
uniform float shake=1.;
uniform float contrast=1.;
float rng(vec2 uv){
	return fract(sin(dot(uv,vec2(128.71,317.59)))*28476.419);
}
void fragment(){
	vec2 pos=SCREEN_UV;
	float speed=.168+.28*smoothstep(.32,.76,pos.x)+.62*smoothstep(.63,.81,pos.x);
	vec2 along=vec2(.0124,.0037)*speed*shake;
	vec3 c=texture(developed,pos).rgb*.32;
	vec3 tint=vec3(1.,.994,.951);
	for (int i=0;i<9;i++){
		c+=texture(developed,pos+along*(float(i)-3.7)/8.).rgb*.07555;
	}
	float grain=rng(floor(FRAGCOORD.xy));
	float falloff=dot(pos-.5,pos-.5);
	c=(c-.34)*contrast+.34;
	c=mix(c,vec3(.297,.196,.074),.063);
	c*=tint*(1.-.52*falloff);
	c+=(grain-.5)*.054;
	c+=.019*shake*vec3(.932,.443,.133);
	COLOR=vec4(c,1.);
}
