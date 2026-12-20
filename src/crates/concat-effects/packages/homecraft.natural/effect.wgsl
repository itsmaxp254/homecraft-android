struct Params { amount: f32 }

// Clean and true: a touch of contrast and colour, nothing more.
// The look at full strength, then mixed back towards the picture by Amount: the
// presets are meant to be seen, so nothing here is held at half.
fn effect(uv: vec2<f32>) -> vec4<f32> {
    let c = sample(uv);
    let s = params.amount / 100.0;

    var out = white_balance(c.rgb, 5400.0);
    out = contrast(out, 1.08);
    out = saturation(out, 1.10);
    out = s_curve(out, 0.12);

    return vec4<f32>(mix(c.rgb, out, s), c.a);
}
