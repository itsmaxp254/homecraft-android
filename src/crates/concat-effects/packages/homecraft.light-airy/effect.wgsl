struct Params { amount: f32 }

// Bright and open: lifted blacks, pale mids, soft colour.
// The look at full strength, then mixed back towards the picture by Amount: the
// presets are meant to be seen, so nothing here is held at half.
fn effect(uv: vec2<f32>) -> vec4<f32> {
    let c = sample(uv);
    let s = params.amount / 100.0;

    var out = c.rgb * 1.37;
    out = fade(out, 0.09);
    out = tint_midtones(out, vec3<f32>(0.03, 0.02, 0.0), 0.8);
    out = saturation(out, 1.05);
    out = contrast(out, 0.94);

    return vec4<f32>(mix(c.rgb, out, s), c.a);
}
