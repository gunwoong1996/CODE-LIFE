shader_type spatial;
render_mode cull_front, unshaded;
uniform float width=.004;
void vertex() {
	float distance_to_eye=length((MODELVIEW_MATRIX*vec4(VERTEX,1.)).xyz);
	VERTEX+=NORMAL*clamp(.0019*distance_to_eye,.00075,width);
}
void fragment(){ALBEDO=vec3(.16,.105,.17);}
