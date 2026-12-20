struct Params { amount: f32 }

// Punchy skies and rich greens, the way a landscape photo is graded.
// The look at full strength, then mixed back towards the picture by Amount: the
// presets are meant to be seen, so nothing here is held at half.
fn effect(uv: vec2<f32>) -> vec4<f32> {
    let c = sample(uv);
    let s = params.amount / 100.0;

    var out = vibrance(c.rgb, 0.55);
    out = saturation(out, 1.20);
    out = contrast(out, 1.18);
    out = hsl_band(out, 120.0, 70.0, 0.0, 1.35, 1.0);
    out = hsl_band(out, 215.0, 60.0, 0.0, 1.25, 1.0);
    out = split_tone(out, vec3<f32>(-0.03, 0.02, 0.05), vec3<f32>(0.05, 0.03, -0.02), 0.8);

    return vec4<f32>(mix(c.rgb, out, s), c.a);
}
