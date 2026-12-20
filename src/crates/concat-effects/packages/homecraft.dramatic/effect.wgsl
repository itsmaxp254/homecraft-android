struct Params { amount: f32 }

// Rich and heavy: deep contrast, dark corners, colour in the mids.
// The look at full strength, then mixed back towards the picture by Amount: the
// presets are meant to be seen, so nothing here is held at half.
fn effect(uv: vec2<f32>) -> vec4<f32> {
    let c = sample(uv);
    let s = params.amount / 100.0;

    var out = contrast(c.rgb, 1.40);
    out = film_curve(out, 0.35, 0.30);
    out = split_tone(out, vec3<f32>(-0.03, -0.01, 0.09), vec3<f32>(0.09, 0.04, -0.02), 0.9);
    out = saturation(out, 1.10);
    out += grain_at(uv, 0.06);
    out = vignette(out, uv, 0.55);

    return vec4<f32>(mix(c.rgb, out, s), c.a);
}
