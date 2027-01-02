float wind_at(vec3 point, float seconds) {
	vec2 p = point.xz;
	float gust = .55 + .45*sin(dot(p,vec2(.37,.24))-seconds*1.18);
	return gust*(sin(dot(p,vec2(1.25,.63))-seconds*2.3)+.34*sin(p.y*2.9-seconds*4.1));
}
