shader_type spatial;
render_mode diffuse_lambert_wrap,specular_disabled;
varying vec2 uvw;
void vertex(){uvw=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;}

float hash(vec2 p){return fract(sin(dot(p,vec2(43.71,72.1)))*15473.3);}
float noise(vec2 p){
    vec2 i=floor(p),t=smoothstep(vec2(0.),vec2(1.),fract(p));
    return mix(mix(hash(i),hash(i+vec2(1,0)),t.x),mix(hash(i+vec2(0,1)),hash(i+1.),t.x),t.y);
}

void fragment(){
    float hue=noise(uvw*.62)*.54+noise(uvw*2.3)*.31+noise(uvw*19.)*.15;
    ALBEDO=mix(vec3(.19,.48,.29),vec3(.78,.9,.32),smoothstep(.24,.81,hue));
}
