struct Params { amount: f32, greens: f32, blues: f32, warmth: f32 }

// Golden light, milky blacks, a film print's warmth.
fn effect(uv: vec2<f32>) -> vec4<f32> {
    let c = sample(uv);
    let greens = 1.0 + params.greens / 100.0 * 0.45;
    let blues = 1.0 + params.blues / 100.0 * 0.40;
    let warmth = params.warmth / 100.0;

    var out = white_balance(c.rgb, 5100.0);
    out = film_curve(out, 0.32, 0.28);
    out = contrast(out, 1.08);
    out = matte(out, 0.035, 0.985);
    out = saturation(out, 1.04);
    out = tint_midtones(out, vec3<f32>(0.07, 0.035, -0.05), 1.0);
    out = split_tone(out, vec3<f32>(0.0, -0.01, 0.02), vec3<f32>(0.07, 0.04, -0.03), 0.8);

    // the colour controls, independent of the look itself
    out = hsl_band(out, 120.0, 60.0, 0.0, greens, 1.0);
    out = hsl_band(out, 215.0, 55.0, 0.0, blues, 1.0);
    out = tint_midtones(out, vec3<f32>(0.05, 0.02, -0.03), warmth * 0.8);
    return vec4<f32>(mix(c.rgb, out, params.amount / 100.0), c.a);
}
