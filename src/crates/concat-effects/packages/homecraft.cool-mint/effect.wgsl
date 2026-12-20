struct Params { amount: f32 }

// A cool, minty cast with airy blacks, like glass and water.
// The look at full strength, then mixed back towards the picture by Amount: the
// presets are meant to be seen, so nothing here is held at half.
fn effect(uv: vec2<f32>) -> vec4<f32> {
    let c = sample(uv);
    let s = params.amount / 100.0;

    var out = white_balance(c.rgb, 8800.0);
    out = tint_midtones(out, vec3<f32>(-0.02, 0.06, 0.05), 0.9);
    out = fade(out, 0.03);
    out = contrast(out, 1.08);
    out = saturation(out, 0.95);

    return vec4<f32>(mix(c.rgb, out, s), c.a);
}
