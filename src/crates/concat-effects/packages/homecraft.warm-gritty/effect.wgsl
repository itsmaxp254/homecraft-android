struct Params { amount: f32 }

// Golden warmth, crushed blacks, drained colour and film grain.
// The look at full strength, then mixed back towards the picture by Amount: the
// presets are meant to be seen, so nothing here is held at half.
fn effect(uv: vec2<f32>) -> vec4<f32> {
    let c = sample(uv);
    let s = params.amount / 100.0;

    var out = film_curve(c.rgb, 0.45, 0.25);
    out = saturation(out, 0.82);
    out = tint_midtones(out, vec3<f32>(0.10, 0.04, -0.07), 1.0);
    out = split_tone(out, vec3<f32>(0.0, -0.02, 0.03), vec3<f32>(0.08, 0.04, -0.05), 0.6);
    out = contrast(out, 1.15);
    out += grain_at(uv, 0.18);
    out = vignette(out, uv, 0.45);

    return vec4<f32>(mix(c.rgb, out, s), c.a);
}
