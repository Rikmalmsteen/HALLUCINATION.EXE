shader_type canvas_item;

uniform float elapsed = 0.0;

float blink(float time, float period, float offset) {
    float t = mod(time + offset, period);
    return smoothstep(0.0, 0.10, t) * (1.0 - smoothstep(0.10, 0.23, t));
}

void fragment() {
    vec2 uv = UV;
    vec4 base = texture(TEXTURE, uv);
    // Breathing light from the fluorescent fixture and the phosphor.
    float neon = 0.96 + 0.035 * sin(elapsed * 1.7) + 0.012 * sin(elapsed * 9.0);
    float computer = exp(-dot((uv - vec2(0.502,0.533))*vec2(8.0,5.0),
                             (uv - vec2(0.502,0.533))*vec2(8.0,5.0)));
    base.rgb *= neon;
    base.rgb += vec3(0.02,0.06,0.006) * computer * (0.5 + 0.5*sin(elapsed*3.1));
    // The main eye closes with a dark lid along the illustrated eye contour.
    vec2 eye = (uv - vec2(0.713,0.307)) / vec2(0.046,0.052);
    float shape = smoothstep(1.0,0.80, length(eye));
    float closing = blink(elapsed, 5.9, 0.8);
    float eyelid = smoothstep(1.0-closing*2.15, 1.1-closing*2.15, abs(eye.y));
    base.rgb = mix(base.rgb, vec3(0.075,0.020,0.064), shape * eyelid * closing);
    // Red pinpoint glints drift within the original painted irises.
    vec2 dotpos = uv - vec2(0.709 + 0.002*sin(elapsed*0.8),0.303 + 0.001*sin(elapsed*1.1));
    float glint = smoothstep(0.0028,0.0012,length(dotpos));
    base.rgb += vec3(0.25,0.055,0.035)*glint*(1.0-closing);
    COLOR = base;
}
