shader_type spatial;
uniform int period=0;
uniform bool detailed=true;
varying vec3 world;
void vertex(){
	world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
float noise2(vec2 p){
	vec3 h=fract(p.xyx*vec3(.107,.113,.139));
	h+=dot(h,h.yzx+29.17);
	return fract((h.x+h.y)*h.z);
}
void fragment(){
	vec2 p=world.xz;
	vec2 wood=p*vec2(.44,3.4);
	wood.x+=floor(wood.y)*.381;
	float n=noise2(floor(wood));
	vec2 edge=(.5-abs(fract(wood)-.5))*vec2(2.27,.294);
	float joint=min(edge.x,edge.y);
	vec3 oak=mix(vec3(.29,.115,.047),vec3(.52,.257,.105),n);
	if(detailed){
		float grain=wood.y*39.+sin(p.x*2.+n*19.)*1.7+sin(wood.y*11.+p.x);
		oak*=.985+.031*sin(grain)+.018*sin(2.*grain);
	}
	oak*=.69+.31*smoothstep(.0,.012,joint);
	oak*=.69+.31*smoothstep(0.,1.12,min(6.-abs(p.x),4.-abs(p.y)));
	vec2 sun=vec2(p.x+4.1-(p.y+4.)*(period==0?.446:.72),p.y+1.24);
	float patch=(1.-smoothstep(1.12,1.23,abs(sun.x)))*(1.-smoothstep(1.55,1.71,abs(sun.y)));
	patch*=smoothstep(.02,.09,abs(sun.x))*smoothstep(.02,.09,abs(sun.y));
	ALBEDO=oak;
	EMISSION=vec3(.29,.168,.06)*patch*(period==2?.33:.83);
	ROUGHNESS=.72;
}
