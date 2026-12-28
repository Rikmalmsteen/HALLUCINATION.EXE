shader_type spatial;
render_mode unshaded, cull_back, fog_disabled;

uniform sampler2D phosphor : source_color, filter_linear, repeat_disable;
uniform float room_light = 0.0;

// The mesh supplies the curvature. Keep the raster and mouse coordinates identical.
void fragment() {
    vec2 p = UV * 2.0 - 1.0;
    vec2 p2 = p*p;
    float rim = smoothstep(0.54, 1.23, dot(p2,p2));
    float scan = 0.967 + 0.033*cos(UV.y*6.283185*154.0);
    float hum = 1.0 - 0.035*exp(-85.0*pow(abs(fract(UV.y-TIME*0.16)-0.5), 2.0));
    vec3 screen = texture(phosphor,UV).rgb * scan * hum;
    float grain = fract(52.982 * fract(dot(floor(FRAGCOORD.xy) + floor(TIME*9.0),
                                           vec2(0.06711,0.00584))));
    // Reflected strip light across the top of the dome, clear of the dossier.
    vec2 strip = vec2(p.x-0.18, p.y+0.9-0.22*p2.x);
    float glint = exp(-12.0*strip.x*strip.x - 1000.0*strip.y*strip.y);
    float slats = 0.7 + 0.3*smoothstep(0.03,0.09,abs(fract(strip.x*14.0)-0.5));
    float edges = exp(-2300.0*pow(abs(abs(p.x)-0.928+0.33*p2.y),2.0) - 53.0*(p.y+0.35)*(p.y+0.35));
    vec3 reflection = vec3(0.87,0.95,0.69)*(0.18*glint*slats+0.092*edges);
    vec3 black = vec3(0.016,0.033,0.003)*(1.0-0.42*dot(p,p));
    ALBEDO = (screen + (black + reflection)*room_light + (grain-0.5)*0.019) * (1.0-rim*0.67);
}
