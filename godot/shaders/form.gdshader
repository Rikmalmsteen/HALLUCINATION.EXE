shader_type spatial;
render_mode cull_disabled;
uniform sampler2D sheet : source_color, filter_linear, repeat_disable;
uniform float feed : hint_range(0.0,1.0) = 0.0;

void fragment() {
    // Paper advances a line at a time around the actual curved exit guide.
    float row = UV.y + 1.0 - floor(feed*30.0)/30.0;
    if (row > 1.0) { discard; }
    vec3 ink = texture(sheet,vec2(UV.x,row)).rgb;
    ALBEDO = ink * (0.945 + 0.055 * cos(row * 615.75));
    ROUGHNESS = 0.87;
}
