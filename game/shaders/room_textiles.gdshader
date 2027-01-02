shader_type spatial;
render_mode cull_disabled;
uniform bool carpet=false;
uniform bool mint=false;
uniform bool weave=true;
float stripe(float d,float w){
	float aa=max(.0008,fwidth(d));
	return 1.-smoothstep(w,w+aa,abs(d));
}
void fragment(){
	vec2 p=UV-.5;
	vec2 a=abs(p);
	vec3 cream=vec3(.94,.77,.49);
	vec3 dye=vec3(.049,.34,.34);
	if(carpet){
		dye=mint?vec3(.05,.35,.32):vec3(.43,.105,.065);
		float rim=max(a.x,a.y);
		float motif=abs(fract(p.x*9.+.5)-.5)+abs(fract(p.y*5.+.5)-.5);
		dye*=.84+.16*step(.48,motif);
		dye=mix(dye,cream,.46*stripe(motif-.31,.018));
		dye=mix(dye,vec3(.045,.14,.15),smoothstep(.396,.402,rim));
		dye=mix(dye,cream,max(stripe(rim-.415,.006),stripe(rim-.48,.006)));
		float diamond=a.x*1.72+a.y;
		dye=mix(dye,cream,stripe(diamond-.26,.012));
		dye=mix(dye,vec3(.86,.41,.12),1.-smoothstep(.105,.113,diamond));
	}else{
		vec2 cell=fract(UV*vec2(6.,7.));
		float seams=min(min(cell.x,1.-cell.x),min(cell.y,1.-cell.y));
		dye*=.82+.18*smoothstep(.0,.16,seams);
		dye=mix(dye,vec3(.83,.66,.4),1.-smoothstep(.103,.109,UV.y));
		dye=mix(dye,cream,max(stripe(UV.y-.82,.017),stripe(UV.y-.858,.005)));
		dye=mix(dye,cream,stripe(a.x-.414,.005));
	}
	if(weave){
		float fade=1.-smoothstep(.001,.007,length(fwidth(UV)));
		dye*=1.+fade*.045*sin(UV.x*916.)*sin(UV.y*935.);
	}
	ALBEDO=dye;
	ROUGHNESS=.94;
}
