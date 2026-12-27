shader_type canvas_item;

void fragment() {
    vec2 p = (UV - vec2(0.5, 0.47)) * vec2(1.41, 1.14);
    float falloff = smoothstep(0.16, 0.91, dot(p,p));
    COLOR = vec4(0.018, 0.012, 0.008, 0.62 * falloff);
}
