shader_type spatial;
render_mode diffuse_lambert_wrap, specular_disabled;

uniform int surface_kind = 0;
uniform bool simple = false;
uniform vec3 sky_tone = vec3(1.0);
varying vec3 world;
varying vec3 local;
varying vec3 face;

void vertex() {
	local = VERTEX;
	face = NORMAL;
	world = (MODEL_MATRIX * vec4(VERTEX,1.0)).xyz;
	if(surface_kind==4 && !simple) {
		float gust=sin(world.x*1.6+world.z+TIME*2.1);
		VERTEX.x+=gust*.14*(VERTEX.y+.5);
	}
}

void fragment() {
	vec3 paint=COLOR.rgb;
	vec2 p=world.xz;
	float occlusion=1.0;
	if(surface_kind==1) {
		float plank=floor(p.y*2.0);
		float offset=fract(plank*.618)*3.0;
		float line=abs(fract((p.x+offset)/3.0)-.5);
		float grain=p.y*130.0+sin(p.x*2.7+plank)*1.3+sin(p.x*.47)*3.7;
		paint*=.96+.04*sin(grain)+.025*sin(grain*2.6+p.x);
		paint*=1.-.25*smoothstep(.493,.499,line);
		occlusion=.73+.27*smoothstep(0.,1.1,min(6.-abs(p.x),4.+p.y));
	} else if(surface_kind==2) {
		float band=local.x+local.y*.67;
		float streak=1.-smoothstep(.02,.06,abs(band-.16));
		paint=mix(paint,vec3(.77,.94,1.)*sky_tone,.15+.3*(local.y+.5)+.17*streak);
		EMISSION=paint*.09;
	} else if(surface_kind==3) {
		float t=TIME*.85;
		float phase=sin(p.y*9.+sin(p.x*1.3+t)*1.85+t);
		float glint=smoothstep(.8,1.,phase)*smoothstep(.3,.92,sin(p.x*2.4-t));
		float edge=max(abs(local.x),abs(local.z));
		paint=mix(vec3(.12,.48,.59),vec3(.4,.82,.73),smoothstep(.22,.5,edge));
		paint+=vec3(.39,.31,.24)*glint+.17*smoothstep(.479,.49,edge);
		EMISSION=paint*.11;
	} else if(surface_kind==4) {
		paint*=.76+.42*(local.y+.5);
	} else {
		paint*=.96+.055*(local.y+.5);
		if(!simple) {
			vec3 seams=smoothstep(vec3(.475),vec3(.5),abs(local))*(1.-abs(face));
			float rim=max(seams.x,max(seams.y,seams.z));
			paint=mix(paint,paint*1.05+vec3(.027,.019,.011),rim);
		}
	}
	ALBEDO=paint*occlusion;
}
