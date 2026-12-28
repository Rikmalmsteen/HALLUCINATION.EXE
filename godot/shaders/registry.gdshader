shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;

uniform vec2 observation = vec2(0.0);
uniform float rise = 0.0;
uniform sampler2D portrait : source_color, filter_linear_mipmap, repeat_disable;
varying vec3 world;
varying vec3 origin;

float random(vec2 p) {
	return fract(52.982 * fract(dot(p,vec2(0.06711,0.00584))));
}

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX,1.0)).xyz;
	origin = MODEL_MATRIX[3].xyz;
}

float band(float x, float width) {
	return 1.0-smoothstep(width,width+0.009,abs(x));
}

vec3 broadcast(vec2 uv) {
	vec2 p = (uv-0.5)*vec2(2.176,1.0);
	float on = smoothstep(0.59,0.74,rise);
	float slit = smoothstep(0.70,0.88,rise);
	float row = floor(uv.y*210.);
	float snow = random(floor(uv*vec2(490,210))+floor(TIME*9.));
	p.x += (random(vec2(row,floor(TIME*7.)))-0.5)*(0.008+0.089*(1.0-slit));
	float upper = (0.014+0.368*slit) * (1.-p.x*p.x*1.52);
	float gap = upper-abs(p.y+0.063*p.x);
	vec2 at = p-vec2(0.034*sin(1.37*TIME)+0.34*(1.-slit),-0.008);
	at -= observation*vec2(0.21,0.058);
	float r = length(at);
	float a = atan(at.y,at.x);
	float fibres = random(vec2(floor(a*79.0 + 1.7*sin(r*83.)),0.4));
	float iris = (0.22+fibres*0.52+0.09*sin(64.*a))*smoothstep(0.137,0.144,r);
	iris *= 1.0-smoothstep(0.265,0.34,r);
	float eye = mix(iris, 0.98-0.65*r,smoothstep(0.334,0.352,r));
	eye += 0.73*band(at.y+0.127,0.014)*band(at.x+0.11,0.088);
	float light = mix(0.042,eye,smoothstep(0.0,0.037,gap));
	light += 0.92*band(at.y+0.115,0.017)*band(at.x+0.12,0.083);
	light += 0.57*band(at.y+0.167,0.013)*band(at.x+0.12,0.073);
	light += 0.34*band(gap,0.009);
	light += 0.10*band(abs(gap)-0.041,0.007);
	light *= 0.75+0.23*sin(uv.y*750.);
	light += snow*0.13+0.045*sin(row*0.61+TIME);
	light *= 1.0-0.55*smoothstep(0.62,1.1,abs(p.x));
	vec2 grid = abs(fract(uv*vec2(12.,6.))-.5);
	light *= 1.0-0.72*step(0.487,max(grid.x,grid.y));
	return on*(vec3(1.,0.616,0.305)*light*1.5+vec3(0.13,0.018,0.006));
}

vec3 banner(vec2 uv) {
	vec2 d = (uv-vec2(.5,.389))*vec2(2.,5.54);
	float r=length(d);
	float ink = band(r-0.764,.017)+band(r-.69,.028);
	ink += band(abs(d.y)+d.x*d.x-.335,.033)*step(abs(d.x),.614);
	ink += band(r-.196,.064);
	ink += band(abs(d.x)-.79,.018)*step(.81,d.y);
	ink += band(abs(d.x)-.917,.013);
	ink += band(d.y-1.29,.027)*step(abs(d.x),.49);
	ink += band(d.y-1.45,.027)*step(abs(d.x),.315);
	vec3 cloth = mix(vec3(0.71,.075,.028),vec3(1.,.693,.342),clamp(ink,0.,1.));
	return cloth * (.79+.12*sin(uv.x*28.)+.073*cos(uv.x*49.))*smoothstep(0.,.42,rise);
}

void fragment() {
	int kind = int(UV2.x+0.5);
	float id = random(origin.xz);
	float distance_back = max(-world.z,0.);
	float depth = clamp(distance_back/34.,0.,1.);
	float wake = smoothstep(0.04,0.21,rise - 0.014*distance_back-0.008*abs(world.x));
	float power = smoothstep(0.135,0.215,rise - 0.015*distance_back-0.073*id-0.006*abs(world.x));
	float dust = random(floor(world.xy*160.)+floor(world.z*110.));
	vec3 col = COLOR.rgb;
	vec3 tint = mix(vec3(.39,.91,.74),vec3(1.,.493,.19),step(.84,id));
	if (kind == 1) {
		vec2 p = UV*2.-1.;
		vec2 p4 = p*p*p*p;
		float mask = 1.-smoothstep(.88,1.13,dot(p4,p4));
		vec2 q = vec2(p.x*.394+.5,p.y*.335+.488);
		float face = texture(portrait,q).g;
		float scan = 0.83+0.17*cos(p.y*110.);
		col = tint * power * mask * (0.096+smoothstep(.152,.69,face)) * scan * (1.24-.24*id);
	} else if (kind == 2 || kind == 3) {
		col *= (kind == 3 ? power : wake)*1.38;
	} else if (kind == 4) {
		col = broadcast(UV);
	} else if (kind == 5) {
		col = banner(UV)*(.91+.14*dust);
	} else {
		float lamp = exp(-0.2*pow(abs(world.y-3.1),2.));
		float side = 0.79+0.21*cos(world.x*1.468);
		float pools = 0.78+0.22*cos(world.z*2.027);
		col *= (0.215+0.82*lamp)*pools*side*(0.2+0.8*wake);
		float lateral = abs(world.x-origin.x);
		if (origin.z<0.0 || abs(origin.x)>0.) {
			float beam = exp(-1.06*lateral*lateral);
			col *= 0.45+beam*0.52;
			col *= mix(vec3(0.42,0.36,0.32),vec3(1.15,1.06,0.91),smoothstep(.85,2.72,world.y));
			col += tint * beam * power * 0.082 * exp(-pow(abs(world.y-1.42)*2.84,2.));
		}
		col *= vec3(1.0,.866,.694)*(0.81+0.22*dust);
		if (kind == 7) {
			vec2 tiles = fract(world.xz*1.43);
			col *= 0.24+0.72*step(.024,min(tiles.x,tiles.y));
		}
		if (kind == 6 && world.y < 2.64) {
			col += tint*(.17*power*exp(-abs(world.y-1.88)*2.5))*col;
		}
	}
	float veil = smoothstep(4.,38.,distance_back);
	if (kind == 4 || kind == 5) { veil *= .3; }
	col = mix(col, vec3(.136,.102,.069)*rise,veil*.88);
	col += vec3(.090,.039,.013)*rise*exp(-.124*abs(world.z+13.))*smoothstep(3.,7.,world.y);
	ALBEDO = col;
}
