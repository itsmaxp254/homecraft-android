struct Params { amount: f32 }

// Low sun: warm highlights, golden mids, soft corners.
// The look at full strength, then mixed back towards the picture by Amount: the
// presets are meant to be seen, so nothing here is held at half.
fn effect(uv: vec2<f32>) -> vec4<f32> {
    let c = sample(uv);
    let s = params.amount / 100.0;

    var out = white_balance(c.rgb, 4600.0);
    out = out * 1.19;
    out = split_tone(out, vec3<f32>(0.02, 0.0, -0.02), vec3<f32>(0.14, 0.06, -0.08), 1.0);
    out = film_curve(out, 0.20, 0.25);
    out = saturation(out, 1.15);
    out = vignette(out, uv, 0.25);

    return vec4<f32>(mix(c.rgb, out, s), c.a);
}
