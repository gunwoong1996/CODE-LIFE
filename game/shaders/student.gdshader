shader_type spatial;
render_mode unshaded;
uniform vec3 jacket;
uniform bool plaid=false;
varying vec3 local_pos;
uniform vec3 key = vec3(-0.5,0.75,0.45);
uniform vec3 sunlight = vec3(1.0,0.95,0.86);
varying vec3 world_normal;
varying float height;
void vertex(){
	world_normal = MODEL_NORMAL_MATRIX * NORMAL;
	height = VERTEX.y;
	local_pos=VERTEX;
}
void fragment(){
	vec3 n=normalize(world_normal);
	vec3 pigment=COLOR.rgb;
	if (COLOR.a>.9 && pigment.g>pigment.r*2. && pigment.b>.4 && height<1.32) {
		pigment=jacket;
		if(plaid){
			vec2 uv=vec2(local_pos.x+.53*local_pos.z,local_pos.y)*11.;
			vec2 d=abs(fract(uv)-.5);
			vec2 fade=1.-smoothstep(vec2(.1),vec2(.45),fwidth(uv));
			vec2 checks=(1.-smoothstep(vec2(.13),vec2(.16),d))*fade;
			vec2 seams=(1.-smoothstep(vec2(.012),vec2(.032),abs(d-.29)))*fade;
			pigment=mix(jacket,vec3(.09,.13,.2),.27*(checks.x+checks.y));
			pigment+=vec3(.19,.16,.12)*max(seams.x,seams.y);
		}
	}
	float incidence=dot(n,normalize(key));
	float wrap=0.18*max(n.y,0.0);
	float band=incidence+wrap;
	float shade=smoothstep(-0.12,-0.045,band);
	float glow=smoothstep(0.62,0.71,band);
	vec3 cool=vec3(0.68,0.65,0.81)*pigment+vec3(0.028,0.019,0.055);
	vec3 base=mix(cool,pigment*vec3(0.97,0.96,0.99),shade);
	base=mix(base,pigment*1.07+vec3(.038,.025,.012),glow);
	float rim=smoothstep(.56,.92,1.0-abs(dot(NORMAL,VIEW)));
	if(COLOR.a<.38){
		float shine=smoothstep(.09,.18,band)*smoothstep(.16,.24,1.-abs(n.y));
		float ribbon=1.-smoothstep(.016,.032,abs(height-(plaid?1.617:1.695)-.019*n.x+.012*n.z));
		base+=vec3(.18,.087,.052)*ribbon*shine;
		base+=vec3(.042,.011,.01)*smoothstep(1.52,1.82,height);
	} else if(COLOR.a<.62){
		float lit=smoothstep(-.46,-.35,band);
		base=pigment*mix(vec3(.94,.76,.78),vec3(1.,1.,1.025),lit);
	} else if(COLOR.a<.88){
		base=pigment;
	}
	base+=rim*vec3(.21,.15,.064)*smoothstep(.05,.6,band);
	base*=mix(vec3(1.),sunlight,.45);
	ALBEDO=OUTPUT_IS_SRGB ? base : pow(base,vec3(2.2));
}
