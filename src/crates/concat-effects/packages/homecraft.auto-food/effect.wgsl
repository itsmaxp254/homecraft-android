struct Params { amount: f32 }

// Warm and rich where food lives: reds and oranges first, cool plate behind.
fn effect(uv: vec2<f32>) -> vec4<f32> {
    let c = sample(uv);

    var out = white_balance(c.rgb, 6000.0);
    out = contrast(out, 1.14);
    out = saturation(out, 1.18);
    out = vibrance(out, 0.30);
    out = hsl_band(out, 20.0, 45.0, 0.0, 1.22, 1.03);
    out = hsl_band(out, 60.0, 40.0, 0.0, 1.12, 1.0);
    out = split_tone(out, vec3<f32>(-0.01, 0.0, 0.03), vec3<f32>(0.04, 0.02, -0.02), 0.6);
    out = vignette(out, uv, 0.20);

    return vec4<f32>(mix(c.rgb, out, params.amount / 100.0), c.a);
}
