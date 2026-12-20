struct Params { amount: f32 }

// Faded print: milky blacks, yellowed mids, muted colour, grain and a heavy vignette.
// The look at full strength, then mixed back towards the picture by Amount: the
// presets are meant to be seen, so nothing here is held at half.
fn effect(uv: vec2<f32>) -> vec4<f32> {
    let c = sample(uv);
    let s = params.amount / 100.0;

    var out = matte(c.rgb, 0.08, 0.92);
    out = tint_midtones(out, vec3<f32>(0.08, 0.05, -0.06), 1.0);
    out = saturation(out, 0.78);
    out = contrast(out, 0.92);
    out += grain_at(uv, 0.12);
    out = vignette(out, uv, 0.40);

    return vec4<f32>(mix(c.rgb, out, s), c.a);
}
