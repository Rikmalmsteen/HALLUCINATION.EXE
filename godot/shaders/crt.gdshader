shader_type canvas_item;
uniform sampler2D screen_texture : hint_screen_texture, filter_nearest;
uniform float interference : hint_range(0.0, 1.0) = 0.35;
void fragment() {
 vec2 uv = SCREEN_UV;
 float band = step(0.992, fract(uv.y * 11.0 + TIME * 0.27));
 uv.x += band * sin(TIME * 31.0) * 0.009 * interference;
 vec4 tex = texture(screen_texture, uv);
 float scan = 0.88 + 0.12 * sin(uv.y * 800.0);
 float vignette = 1.0 - smoothstep(0.25, 0.75, distance(UV, vec2(0.5)));
 float noise = fract(sin(dot(floor(UV * vec2(600.0, 400.0)) + floor(TIME * 18.0), vec2(12.9898,78.233))) * 43758.5453);
 COLOR = vec4(tex.rgb * scan * vignette + noise * 0.025 * interference, 1.0);
}
