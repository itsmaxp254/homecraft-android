struct Params { amount: f32 }

// After sunset: blue and violet shadows, a warm spark in the sky.
// The look at full strength, then mixed back towards the picture by Amount: the
// presets are meant to be seen, so nothing here is held at half.
fn effect(uv: vec2<f32>) -> vec4<f32> {
    let c = sample(uv);
    let s = params.amount / 100.0;

    var out = white_balance(c.rgb, 9200.0);
    out = split_tone(out, vec3<f32>(-0.05, -0.02, 0.13), vec3<f32>(0.06, 0.0, 0.10), 0.9);
    out = contrast(out, 1.16);
    out = matte(out, 0.02, 0.99);
    out = saturation(out, 1.08);
    out = vignette(out, uv, 0.35);

    return vec4<f32>(mix(c.rgb, out, s), c.a);
}
