shader_type spatial;
render_mode cull_front, unshaded;
uniform float width=.004;
void vertex() {
	float distance_to_eye=length((MODELVIEW_MATRIX*vec4(VERTEX,1.)).xyz);
	VERTEX+=NORMAL*clamp(.00057*distance_to_eye,.0006,width)*(1.-.62*smoothstep(7.,18.,distance_to_eye));
}
void fragment(){ALBEDO=vec3(.11,.088,.14);}
