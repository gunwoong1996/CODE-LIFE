shader_type spatial;
render_mode diffuse_lambert_wrap;

#include "res://shaders/breeze.gdshaderinc"
uniform float glow=.12;
uniform int quality=2;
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
		float gust=wind_at(world,TIME);
		VERTEX.x+=gust*.14*(VERTEX.y+.5);
	} else if(surface_kind==9 && !simple){
		VERTEX.xz+=vec2(.037,.014)*wind_at(world,TIME)*(.5+local.y);
	} else if(surface_kind==12 && quality>0){
		VERTEX.z+=.67*wind_at(world,TIME)*(.5-local.y);
	}
}

float grain_hash(vec2 p){
	vec3 h=fract(p.xyx*vec3(.1031,.1030,.0973));
	h+=dot(h,h.yzx+33.33);
	return fract((h.x+h.y)*h.z);
}
void fragment() {
	vec3 paint=COLOR.rgb;
	vec2 p=world.xz;
	float occlusion=1.0;
	vec2 wall=abs(face.x)>.5?world.zy:world.xy;
	if(abs(face.y)>.5) wall=p;
	float dist_fade=1.-smoothstep(12.,32.,length(VERTEX));
	ROUGHNESS=.9;
	if(surface_kind==1) {
		float plank=floor(p.y*2.0);
		float offset=fract(plank*.618)*3.0;
		float line=abs(fract((p.x+offset)/3.0)-.5);
		float grain=p.y*130.0+sin(p.x*2.7+plank)*1.3+sin(p.x*.47)*3.7;
		paint*=.96+.04*sin(grain)+.025*sin(grain*2.6+p.x);
		paint*=1.-.25*smoothstep(.493,.499,line);
		if(abs(p.x)<6. && abs(p.y)<4.) occlusion=.77+.23*smoothstep(0.,1.1,min(6.-abs(p.x),4.+p.y));
	} else if(surface_kind==2) {
		float band=local.x+local.y*.67;
		float streak=1.-smoothstep(.02,.06,abs(band-.16));
		paint=mix(paint,vec3(.77,.94,1.)*sky_tone,.15+.3*(local.y+.5)+.17*streak);
		EMISSION=paint*.09;
	} else if(surface_kind==3) {
		float t=TIME*.85;
		if(quality>1) p.y+=.05*wind_at(world,TIME);
		float phase=sin(p.y*9.+sin(p.x*1.3+t)*1.85+t);
		float glint=smoothstep(.8,1.,phase)*smoothstep(.3,.92,sin(p.x*2.4-t));
		float edge=max(abs(local.x),abs(local.z));
		paint=mix(vec3(.12,.48,.59),vec3(.4,.82,.73),smoothstep(.22,.5,edge));
		paint+=vec3(.39,.31,.24)*glint+.17*smoothstep(.479,.49,edge);
		float wave=sin(p.x*1.4+t+sin(p.y*3.7-t));
		paint*=mix(vec3(1.),sky_tone,.37)*(.96+.065*wave);
		EMISSION=paint*.105;
		ROUGHNESS=.24;
	} else if(surface_kind==4) {
		paint*=.76+.42*(local.y+.5);
	} else if(surface_kind==5){
		bool paving=abs(face.y)>.5;
		vec2 course=wall*(paving?vec2(1.45,3.05):vec2(1.84,4.68));
		course.x+=.5*mod(floor(course.y),2.);
		vec2 edge=abs(fract(course)-.5);
		float seam=smoothstep(.456,.495,max(edge.x,edge.y));
		float grain=grain_hash(floor(course));
		paint*=.84+.25*grain;
		if(paving){
			paint=mix(paint,vec3(.33,.155,.105),.31*grain);
			paint*=.72+.2*grain;
			if(!simple) paint*=1.-.14*smoothstep(.398,.485,max(edge.x,edge.y))*dist_fade;
		}
		paint=mix(paint,vec3(.85,.71,.54),.54*seam*dist_fade);
	} else if(surface_kind==6){
		float rim=pow(1.-abs(dot(NORMAL,VIEW)),2.);
		paint+=vec3(.20,.14,.055)*rim;
		METALLIC=.32;
		ROUGHNESS=.38;
	} else if(surface_kind==7){
		if(!simple) paint*=.94+.115*grain_hash(floor(wall*33.))*dist_fade;
		paint*=.92+.08*smoothstep(-.5,.4,local.y);
	} else if(surface_kind==8 || surface_kind==12){
		paint*=.92+.08*sin(local.x*21.)+.038*cos(local.x*37.);
		if(quality==3) paint+=vec3(.016)*sin(local.y*112.)*dist_fade;
	} else if(surface_kind==9){
		paint*=mix(vec3(.69,.79,.85),vec3(1.16,1.12,.93),smoothstep(-.48,.38,local.y));
		if(!simple) paint*=.92+.14*grain_hash(floor((world.xy+world.z*.4)*9.));
	} else if(surface_kind==10){
		EMISSION=paint*glow;
	} else if(surface_kind==11){
		vec2 tile=floor((vec2(abs(face.x)>.5?local.z:local.x,local.y)+.5)*vec2(6.,12.));
		vec2 cell=fract((vec2(abs(face.x)>.5?local.z:local.x,local.y)+.5)*vec2(6.,12.));
		float win=step(.17,cell.x)*step(.35,cell.y)*step(.5,abs(face.x)+abs(face.z));
		float lit=step(.69,grain_hash(tile+floor(world.xz*.04)));
		paint=mix(paint,paint*vec3(.53,.69,.86),win);
		EMISSION=vec3(.85,.51,.18)*glow*win*lit;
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

void light() {
	float incidence=dot(NORMAL,LIGHT);
	float ramp=.64*smoothstep(-.15,.17,incidence)+.36*smoothstep(.37,.77,incidence);
	DIFFUSE_LIGHT+=LIGHT_COLOR*ATTENUATION*mix(max(incidence,0.),ramp,.64)/PI;
	if(surface_kind==6 || surface_kind==2 || surface_kind==3) {
		float sheen=smoothstep(.92,.995,dot(NORMAL,normalize(LIGHT+VIEW)));
		SPECULAR_LIGHT+=LIGHT_COLOR*ATTENUATION*sheen*.083;
	}
}
