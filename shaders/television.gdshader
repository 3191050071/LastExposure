shader_type spatial;
render_mode unshaded,cull_disabled;
uniform sampler2D signal_photo : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D face : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D test_card : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D closed_circuit : source_color, filter_linear, repeat_disable;
uniform float tuning=0.;
uniform int channel=4;
uniform float detune=0.;
uniform float zap=0.;
uniform float low_flash=0.;
uniform float reception=0.;
uniform float corruption=.65;
uniform float power=1.;
uniform float freeze=0.;

float random(vec2 p){
	vec3 p3=fract(p.xyx*.1031);
	p3+=dot(p3,p3.yzx+31.32);
	return fract((p3.x+p3.y)*p3.z);
}

float digit(vec2 pt,int number){
	if(pt.x<-.12 || pt.y<-.12 || pt.x>1.15 || pt.y>2.12){
		return 0.;
	}
	int segments=0;
	switch(number){
		case 0:segments=63;break;
		case 1:segments=6;break;
		case 2:segments=91;break;
		case 3:segments=79;break;
		case 4:segments=102;break;
		case 5:segments=109;break;
		case 6:segments=125;break;
		case 7:segments=7;break;
		case 8:segments=127;break;
		case 9:segments=111;break;
	}
	float d=1.;
	if((segments&1)!=0){d=min(d,length(pt-vec2(clamp(pt.x,.097,.903),0.)));}
	if((segments&2)!=0){d=min(d,length(pt-vec2(1.,clamp(pt.y,.079,.924))));}
	if((segments&4)!=0){d=min(d,length(pt-vec2(1.,clamp(pt.y,1.079,1.924))));}
	if((segments&8)!=0){d=min(d,length(pt-vec2(clamp(pt.x,.097,.903),2.)));}
	if((segments&16)!=0){d=min(d,length(pt-vec2(0.,clamp(pt.y,1.079,1.924))));}
	if((segments&32)!=0){d=min(d,length(pt-vec2(0.,clamp(pt.y,.079,.924))));}
	if((segments&64)!=0){d=min(d,length(pt-vec2(clamp(pt.x,.097,.903),1.)));}
	return 1.-smoothstep(.056,.121,d);
}

void fragment(){
	vec2 uv=UV;
	vec2 u=uv-.5;
	uv+=u*dot(u,u)*.25;
	float tn=TIME*(1.-freeze);
	float frame=floor(tn*24.);
	float line=floor(uv.y*252.);
	float roll=fract(uv.y-tn*.23);
	float harsh=1.-low_flash*.79;
	float wave=(random(vec2(line,frame))-.5)*(.0015+.011*corruption+.112*zap*harsh);
	uv.x+=wave+.003*sin(uv.y*31.+tn*7.)+smoothstep(.967,1.,roll)*.044;
	float grain=random(vec2(floor(uv.x*338.)+frame,line+frame));
	vec3 img=texture(signal_photo,uv).rgb;
	float l=dot(img,vec3(.299,.587,.114));
	float eye1=length((uv-vec2(.27,.458))*vec2(1.3,1.));
	float eye2=length((uv-vec2(.72,.431))*vec2(1.3,1.));
	float eye3=length((uv-vec2(.5,.273))*vec2(1.3,1.));
	float m=min(eye2,eye3);
	float missing=1.-smoothstep(.084,.165,m+(grain-.5)*.029);
	vec3 scene=vec3(l*1.78+.061)*vec3(.67,.827,.816);
	scene=mix(scene,vec3(.007,.021,.019),corruption*missing);
	scene+=.097*(grain-.5);
	vec3 snow=vec3(.617,.902,.997)*mix(.413,pow(grain,.9),harsh)*(.416+.22*sin(line*.9+frame)*harsh);
	vec3 c=mix(snow,scene,reception*.96);
	if(tuning>.0){
		vec2 tvuv=uv;
		float drift=abs(detune);
		tvuv.x+=.03*detune*sin(uv.y*24.+tn*3.)+.018*detune*cos(frame*.42);
		float snow_mix=.168;
		vec3 image=snow;
		if(channel==9){
			vec3 a=texture(signal_photo,tvuv+vec2(.138,.019)*detune).rgb;
			vec3 b=texture(signal_photo,tvuv-vec2(.147,.012)*detune).rgb;
			vec3 echo=vec3(a.r,b.g,b.b);
			float faded=dot(a*.48+b*.52,vec3(.21,.8,.2));
			image=mix(vec3(.57,.778,.78)*faded,echo,.43)*1.44+.024;
			snow_mix=.036+.49*drift;
		}else if(channel==4){
			vec3 cc=texture(closed_circuit,tvuv).rgb;
			float value=dot(cc,vec3(.27,.54,.19));
			image=vec3(.64,.848,.709)*clamp(value*2.23,.0,.834);
			float circle=1.-smoothstep(.011,.013,length((uv-vec2(.098,.107))*vec2(1.33,1.)));
			image=mix(image,vec3(.81,.014,.009),circle*(.75+.25*sin(tn*5.)));
			snow_mix=.097;
		}else if(channel==6){
			float col=floor(tvuv.x*7.);
			float red=step(3.5,col);
			float green=step(1.5,mod(col,4.));
			float blue=step(.5,mod(col,2.));
			image=vec3(1.)-vec3(red,green,blue);
			image*=tvuv.y<.672?.582:.024;
			snow_mix=.113;
		}else if(channel==3 || channel==11){
			vec2 head=(tvuv-.5)*vec2(.821,.42)+vec2(.49,.403);
			head+=vec2(.006*sin(tn*2.),.017*cos(tn*1.72));
			vec3 print_pic=texture(face,head).rgb;
			float luma=dot(print_pic,vec3(.31,.64,.05));
			image=vec3(.518,.746,.77)*(1.-smoothstep(.05,1.,luma));
			image*=.46-.19*sin(tn*.56);
			if(channel==11){image=vec3(.56,.109,.062)*luma;}
			snow_mix=.22;
		}else if(channel==8){
			image=texture(test_card,tvuv).rgb*vec3(.53,.638,.724);
			snow_mix=.181;
		}else if(channel==12){
			image=vec3(.007,.008,.006);
			snow_mix=.06;
		}
		c=mix(c,mix(image,snow,min(1.,snow_mix+zap*harsh)),tuning);
		vec2 grid=(uv-vec2(.798,.091))*vec2(24.,17.);
		float number=max(digit(grid,channel/10),digit(grid-vec2(1.46,0.),channel%10));
		c=mix(c,vec3(.127,.949,.28),number*tuning);
	}
	c*=1.-.32*fract(line*.5)*2.;
	c+=.091*smoothstep(.951,1.,roll);
	float mask=1.-smoothstep(.474,.514,max(abs(uv.x-.5),abs(uv.y-.5)));
	c*=mask*clamp(1.22-length(u)*.71,.0,1.);
	ALBEDO=mix(vec3(.012,.023,.028),c,power);
}
