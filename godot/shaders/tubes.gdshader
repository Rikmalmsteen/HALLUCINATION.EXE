shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, fog_disabled;

// Localised light scatter around the pendant, occluded by the CRT.
void fragment() {
    vec2 delta = abs(UV - vec2(0.5)) * vec2(3.35, 1.08);
    delta.x = max(0.0, delta.x - 0.866);
    float r = length(delta);
    float halo = 0.19 * exp(-6.5*r) + 0.23 * exp(-23.0*r);
    ALBEDO = vec3(1.0, 0.72, 0.32);
    ALPHA = halo * (1.0 - smoothstep(0.35, 0.53, r));
}
