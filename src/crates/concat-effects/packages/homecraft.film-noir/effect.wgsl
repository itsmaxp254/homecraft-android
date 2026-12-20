struct Params { amount: f32 }

// Black and white at full weight: hard contrast, deep vignette, grain.
// The look at full strength, then mixed back towards the picture by Amount: the
// presets are meant to be seen, so nothing here is held at half.
fn effect(uv: vec2<f32>) -> vec4<f32> {
    let c = sample(uv);
    let s = params.amount / 100.0;

    var out = mono(c.rgb, vec3<f32>(0.35, 0.45, 0.20));
    out = contrast(out, 1.35);
    out = s_curve(out, 0.35);
    out = film_curve(out, 0.30, 0.20);
    out += grain_at(uv, 0.10);
    out = vignette(out, uv, 0.55);

    return vec4<f32>(mix(c.rgb, out, s), c.a);
}
