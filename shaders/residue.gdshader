shader_type canvas_item;
render_mode unshaded;
uniform sampler2D still : hint_screen_texture, repeat_disable, filter_linear;
uniform float serial;
float noise(vec2 p){
	vec3 q = fract(vec3(p.xyx)*vec3(0.1031,0.11369,0.13787));
	q += dot(q,q.yzx+19.19);
	return fract((q.x+q.y)*q.z);
}
void fragment(){
	vec2 uv = SCREEN_UV;
	vec2 d = uv - vec2(0.5);
	vec2 film = uv + d*dot(d,d)*0.046;
	vec3 picture = texture(still,film).rgb;
	float gray = dot(picture,vec3(0.31,0.58,0.11));
	float silver = smoothstep(0.01,0.974,gray*0.928+0.094);
	silver = pow(silver,0.834);
	vec2 cell = floor(uv * vec2(1080.,720.));
	float speck = noise(cell+serial*397.);
	float scratch = noise(vec2(floor(uv.x*769.),serial*3.+8.));
	float scuff = step(0.997,scratch)*(0.11+0.157*speck)*noise(floor(uv*vec2(769.,17.)));
	float grain = (speck-0.5)*0.099+(noise(cell*0.86)-.5)*0.063;
	vec3 ink = mix(vec3(0.026,0.021,0.018),vec3(1.0,.931,.836),silver);
	ink += (picture-vec3(gray))*0.312;
	ink *= 1.0-0.71*smoothstep(.107,.594,dot(d,d));
	ink += vec3(grain+scuff+step(.99947,speck)*.51);
	COLOR = vec4(ink,1.0);
}
