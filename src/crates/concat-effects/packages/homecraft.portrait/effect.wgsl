struct Params { amount: f32 }

// Soft, warm skin, milky blacks and a gentle curve: flattering on faces.
// The look at full strength, then mixed back towards the picture by Amount: the
// presets are meant to be seen, so nothing here is held at half.
fn effect(uv: vec2<f32>) -> vec4<f32> {
    let c = sample(uv);
    let s = params.amount / 100.0;

    var out = matte(c.rgb, 0.035, 0.99);
    out = tint_midtones(out, vec3<f32>(0.06, 0.02, -0.02), 0.9);
    out = saturation(out, 1.05);
    out = contrast(out, 1.06);
    out = s_curve(out, 0.10);
    out = split_tone(out, vec3<f32>(0.0, 0.01, 0.03), vec3<f32>(0.05, 0.02, 0.0), 0.5);

    return vec4<f32>(mix(c.rgb, out, s), c.a);
}
