shader_type sky;
uniform vec3 horizon=vec3(.65,.88,1.);
uniform float storm=0.;
uniform float night=0.;
uniform float dusk=0.;
float hash(vec2 p){return fract(sin(dot(p,vec2(43.71,72.1)))*15473.3);}
float noise(vec2 p){
    vec2 i=floor(p),t=smoothstep(vec2(0.),vec2(1.),fract(p));
    return mix(mix(hash(i),hash(i+vec2(1,0)),t.x),mix(hash(i+vec2(0,1)),hash(i+1.),t.x),t.y);
}
void sky(){
    vec2 p=EYEDIR.xz*1.12/max(.06,EYEDIR.y+.09)+vec2(.016*TIME,0.);
    float n=noise(p)*.62+noise(p*2.31)*.26+noise(p*6.)*.12+.13*storm;
    vec3 sky_color=mix(horizon,vec3(.09,.52,.89),smoothstep(.0,.68,EYEDIR.y));
    sky_color=mix(sky_color,mix(horizon,vec3(.26,.27,.56),smoothstep(.03,.8,EYEDIR.y)),dusk);
	vec3 cloud=mix(horizon,vec3(1.,.99,.94),smoothstep(.54,.63,n));
    cloud=mix(cloud,vec3(1.,.74,.62),dusk*.57);
	float sun=dot(EYEDIR,normalize(vec3(.32,.21,.84)));
	sky_color+=vec3(.98,.68,.32)*(smoothstep(.998,.9986,sun)+.36*pow(max(0.,sun),23.))*(1.-storm);
	float star=step(.995,hash(floor(p*48.)))*smoothstep(.14,.4,EYEDIR.y);
	vec3 moon=mix(vec3(.18,.24,.42),vec3(.032,.055,.16),smoothstep(.0,.7,EYEDIR.y))+vec3(.86,.92,1.)*(star+smoothstep(.9982,.9987,sun));
	COLOR=mix(sky_color,cloud,smoothstep(.5,.54,n)) * mix(vec3(1.),vec3(.68,.76,.85),storm);
	COLOR=mix(COLOR,mix(moon,vec3(.24,.28,.43),smoothstep(.53,.71,n)),night);
}
