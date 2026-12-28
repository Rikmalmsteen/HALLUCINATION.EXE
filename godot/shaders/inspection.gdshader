shader_type spatial;
render_mode unshaded, cull_disabled;

// The dial cap is still underneath the eye. A split in the porcelain
// uncovers a convex surface, with a different opening for each lid.
uniform float opening : hint_range(0.0,1.0) = 0.0;
uniform vec2 gaze = vec2(0.0);
uniform float pupil = 0.215;
uniform float seed = 0.0;
varying vec2 face;

void vertex() {
    face = vec2(VERTEX.x, -VERTEX.z);
    VERTEX.y = 0.38 * opening * VERTEX.y;
}

float hash(vec2 p) {
    vec3 n = fract(p.xyx * vec3(0.1031,0.1030,0.0973));
    n += dot(n, n.yzx+33.33);
    return fract((n.x+n.y)*n.z);
}

float glint(vec2 uv, vec2 centre, vec2 size) {
    vec2 d = (uv - centre) / size;
    return exp(-dot(d,d));
}

void fragment() {
    vec2 p = face;
    float x = p.x;
    float arch = max(0.0, 1.0 - x*x);
    float seam = p.y + x*0.065 - 0.024*sin(x*5.0+seed);
    float upper = (0.057 + 0.835*opening)*pow(arch,0.76) - seam;
    float lower = (0.044 + 0.685*opening)*pow(arch,0.80) + seam;
    float edge = min(upper,lower);
    if (edge < 0.0 || dot(p,p)>0.997) { discard; }

    vec3 normal = normalize(vec3(0.865*p, sqrt(max(0.001,1.0-0.748*dot(p,p)))));
    vec3 target = normalize(vec3(gaze,1.0));
    vec3 right = normalize(cross(vec3(0.0,1.0,0.0),target));
    vec2 uv = vec2(dot(normal,right),dot(normal,cross(target,right)));
    float r = length(uv);
    float a = atan(uv.y,uv.x) + seed;
    float grain = hash(floor(p*164.0));

    // Fine vessels fork towards the limbus from the more inflamed corners.
    float vein_coord = 4.7*a + sin(r*27.0+a*2.0)*0.33 + 0.25*sin(r*52.0+a*6.0);
    float veins = exp(-abs(sin(vein_coord))*17.0);
    veins += 0.57 * exp(-abs(sin(vein_coord*2.0+r*12.0))*23.0);
    vec3 white = mix(vec3(0.98,0.843,0.625),vec3(0.64,0.145,0.075),
                     smoothstep(0.35,1.0,length(p))*0.92);
    white -= vec3(0.09,0.39,0.26)*veins*smoothstep(0.35,0.8,r);
    float streak = a + 0.022*sin(51.0*r+sin(a*16.0)) + 0.03*sin(a*8.0);
    float fibres = hash(vec2(floor(streak*73.0),seed));
    float rays = 0.51+0.29*sin(53.0*streak)+0.20*sin(91.0*streak);
    vec3 iris = mix(vec3(0.099,0.024,0.009),vec3(0.95,0.53,0.14),rays*0.68+fibres*0.32);
    iris *= 0.46 + 0.64*smoothstep(0.19,0.34,r);
    iris += vec3(0.36,0.13,0.028)*exp(-abs(r-pupil-0.032-0.017*rays)*49.0);
    iris *= 1.0-0.95*smoothstep(0.34,0.429,r);
    iris = mix(vec3(0.013,0.006,0.012),iris,smoothstep(pupil-0.01,pupil+0.006,r));
    vec3 eye = mix(iris,white,smoothstep(0.421,0.457,r));
    eye *= 0.68 + 0.33 * dot(normal,normalize(vec3(-0.4,0.75,0.9)));
    eye *= 0.58 + 0.42*smoothstep(0.05,0.32,upper);
    // Reflection of the two warm tubes and the magenta lamp on the cornea.
    vec2 bent = vec2(p.x,p.y+0.33*p.x*p.x);
    eye += vec3(1.0,0.92,0.74)*(0.81*glint(bent,vec2(-0.13,0.25),vec2(0.28,0.038))
           +0.46*glint(bent,vec2(-0.13,0.318),vec2(0.26,0.027))
           +1.4*glint(p,vec2(-0.147,0.175),vec2(0.056)));
    eye += vec3(0.92,0.035,0.19)*glint(p,vec2(0.18,-0.28),vec2(0.074,0.03));
    vec3 rim = mix(vec3(0.067,0.012,0.007),vec3(0.53,0.083,0.043),smoothstep(0.007,0.068,edge));
    rim += vec3(0.39,0.162,0.071) * exp(-abs(edge-0.061)*101.0) * (0.3+grain);
    ALBEDO = mix(rim,eye,smoothstep(0.084,0.128,edge)) * (0.946+0.094*grain);
}
