struct Params { amount: f32 }

// Burning sky: orange and magenta highlights, cool shadow floor.
// The look at full strength, then mixed back towards the picture by Amount: the
// presets are meant to be seen, so nothing here is held at half.
fn effect(uv: vec2<f32>) -> vec4<f32> {
    let c = sample(uv);
    let s = params.amount / 100.0;

    var out = white_balance(c.rgb, 4300.0);
    out = split_tone(out, vec3<f32>(-0.03, 0.0, 0.10), vec3<f32>(0.16, 0.06, -0.09), 1.0);
    out = saturation(out, 1.25);
    out = film_curve(out, 0.20, 0.15);
    out = vignette(out, uv, 0.30);

    return vec4<f32>(mix(c.rgb, out, s), c.a);
}
