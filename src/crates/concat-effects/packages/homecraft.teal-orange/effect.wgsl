struct Params { amount: f32 }

// The blockbuster split: teal shadows, orange skin, a hard contrast.
// The look at full strength, then mixed back towards the picture by Amount: the
// presets are meant to be seen, so nothing here is held at half.
fn effect(uv: vec2<f32>) -> vec4<f32> {
    let c = sample(uv);
    let s = params.amount / 100.0;

    let keep = 1.0 - skin_mask(c.rgb) * 0.35;
    var out = split_tone(c.rgb, vec3<f32>(-0.13, 0.05, 0.17), vec3<f32>(0.18, 0.05, -0.13), keep);
    out = contrast(out, 1.28);
    out = saturation(out, 1.12);
    out = film_curve(out, 0.25, 0.20);

    return vec4<f32>(mix(c.rgb, out, s), c.a);
}
