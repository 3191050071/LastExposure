shader_type spatial;
render_mode cull_back;
uniform sampler2D sitting : source_color, filter_linear_mipmap, repeat_disable;
uniform float revealed = 0.;

void fragment(){
    vec2 p=UV-.5;
    vec2 uv=.5 - p*vec2(.813,.991);
    float vignette=1.-smoothstep(.243,.643,length(p));
    float grain=fract(52.982*fract(dot(floor(UV*vec2(541.,409.)),vec2(.06711056,.00583715))));
    float grey=dot(texture(sitting,uv).rgb,vec3(.279,.597,.124));
    vec3 negative=vec3(.381,.571,.523)*(1.-pow(grey,.481))*vignette;
    float edge=(revealed-.36)*2.1-UV.x+.29*UV.y+.076*grain;
    float warm=smoothstep(-.43,.0,edge);
    vec3 paper=mix(negative,vec3(.616,.372,.153),warm);
    paper+=vec3(1.28,.619,.234)*exp(-abs(edge)*11.)*warm;
    paper*=smoothstep(.013,.262,revealed);
    paper+=vec3(.027,.068,.073)*(.26+vignette*.873);
    paper*=.81+.36*grain;
    ALBEDO = paper*.32;
    EMISSION = paper*.714;
    ROUGHNESS=.516;
}
