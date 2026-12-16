shader_type spatial;
render_mode specular_schlick_ggx, cull_back;
uniform float close_iris = 0.;
varying vec3 axial;

// Incoming ray in the lens' coordinate frame.
void vertex(){
    vec3 eye = (inverse(MODEL_MATRIX) * vec4(CAMERA_POSITION_WORLD, 1.)).xyz;
    vec3 ray = normalize(eye - VERTEX);
    axial = vec3(-ray.x, -ray.y, -ray.z);
}

float light_box(vec2 p, vec2 size, float soft){
    vec2 d = abs(p)-size;
    return 1.-smoothstep(-soft,soft,max(d.x,d.y));
}

void fragment(){
    vec2 q = UV*2.-1.;
    float r = length(q);
    vec2 inner = q - .22*axial.xy;
    float ir = length(inner);
    float theta = atan(inner.y,inner.x+.00001) + close_iris*.33;
    float blade = mod(theta + PI/8.,PI/4.)-PI/8.;
    float iris = smoothstep(.301,.317,ir*cos(blade)+close_iris*.279);
    float edge = smoothstep(.64,.928,r);
    float reflection = .5+.5*dot(normalize(inner+vec2(.0001)),normalize(vec2(.54,-.87)));
    vec3 metal = vec3(.044,.052,.046)*(.52+.5*sin(theta-blade))*iris;
    metal *= 1.-smoothstep(.51,.612,ir);
    vec3 coat = mix(vec3(.008,.018,.022),vec3(.019,.051,.049),reflection)*(1.-.872*edge);
    coat += metal;
    coat += vec3(.036,.022,.008)*exp(-abs(ir-.578)*91.);
    coat += vec3(.002,.042,.059)*exp(-abs(r-.737)*68.);
    coat += vec3(.019,.025,.039)*exp(-abs(r-.865)*90.);
    coat+=vec3(.049,.027,.004)*(.6+.4*cos(r*154.))*smoothstep(.838,.977,r);
    vec2 lamp = q + axial.xy*.83 - vec2(-.353,-.344);
    lamp += vec2(.17*lamp.y,-.17*lamp.x);
    vec3 flare = vec3(1.,.715,.386)*(.129*exp(-length(lamp)*5.)+1.32*light_box(lamp,vec2(.164,.082),.039));
    flare *= .41+.59*smoothstep(.0,.013,abs(lamp.x));
    vec2 fill = q - axial.xy*.47 - vec2(.391,.281);
    flare += vec3(.386,.753,.808)*(.71*exp(-length(fill)*49.)+.127*exp(-length(fill)*10.));
    flare += vec3(.363,.522,.527)*smoothstep(.69,.97,r)*pow(1.-reflection,12.);
    ALBEDO = coat;
    EMISSION = coat*.91 + flare*(1.-smoothstep(.94,1.,r));
    ROUGHNESS = .186;
    METALLIC = .35;
}
