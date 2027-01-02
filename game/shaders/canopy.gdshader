shader_type spatial;
render_mode diffuse_lambert_wrap, specular_disabled, cull_disabled;
#include "res://shaders/breeze.gdshaderinc"
varying vec3 pos;
void vertex(){
	pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	float gust=wind_at(pos,TIME);
	VERTEX.x+=.05*gust*(.5+VERTEX.y);
	NORMAL=normalize(NORMAL+vec3(0.,.68,0.));
}
float dab(vec2 p){
	vec2 i=floor(p);
	vec2 f=fract(p)-.5;
	float h=fract(sin(dot(i,vec2(37.3,71.9)))*4697.);
	return h*(1.-smoothstep(.12,.29,dot(f,f)));
}
void fragment(){
	vec2 uv=vec2(pos.x+.53*pos.z,pos.y+.39*pos.z);
	float fleck=dab(uv*vec2(6.,10.))+.6*dab(uv*vec2(14.,19.));
	vec3 tint=mix(COLOR.rgb*.83,COLOR.rgb+vec3(.16,.14,.035),smoothstep(.25,.62,fleck));
	ALBEDO=tint*mix(vec3(.74,.89,.92),vec3(1.08,1.04,.89),smoothstep(2.,6.5,pos.y));
	ROUGHNESS=1.;
}
