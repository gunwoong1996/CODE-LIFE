shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
void fragment(){
	vec2 p=(UV-.5)*2.;
	float d=dot(p,p);
	float feather=1.-smoothstep(.07,1.,d);
	ALBEDO=vec3(.048,.062,.112);
	ALPHA=.32*feather*feather;
}
