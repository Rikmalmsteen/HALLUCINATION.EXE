shader_type canvas_item;
uniform sampler2D screen_texture : hint_screen_texture, filter_nearest;
uniform float amount : hint_range(0.0,1.0) = 0.0;
void fragment() {
    float steps = mix(1280.0, 160.0, smoothstep(0.0, 0.8, amount));
    vec2 resolution = vec2(steps, steps * 0.5625);
    vec2 coord = (floor(SCREEN_UV * resolution) + 0.5) / resolution;
    vec3 c = texture(screen_texture, coord).rgb;
    c = floor(c * mix(32.0, 5.0, amount)) / mix(32.0, 5.0, amount);
    COLOR = vec4(c * (1.0-smoothstep(0.55,1.0,amount)), 1.0);
}
