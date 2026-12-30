struct Params { amount: f32, greens: f32, blues: f32, warmth: f32 }

// Warm Film Look, tuned to its tile: luma held (101 -> 101), saturation 13.6 -> 29,
// blue-difference down to 110 (golden), red up to 139. A print, not a filter.
fn effect(uv: vec2<f32>) -> vec4<f32> {
    let c = sample(uv);
    let greens = 1.0 + params.greens / 100.0 * 0.45;
    let blues = 1.0 + params.blues / 100.0 * 0.40;
    let warmth = params.warmth / 100.0;

    var out = white_balance(c.rgb, 5000.0);
    out = film_curve(out, 0.30, 0.25);
    out = matte(out, 0.04, 0.98);
    out = contrast(out, 1.06);
    out = saturation(out, 1.95);
    out = tint_midtones(out, vec3<f32>(0.09, 0.05, -0.06), 1.0);
    out = split_tone(out, vec3<f32>(0.0, -0.01, 0.02), vec3<f32>(0.06, 0.04, -0.02), 0.8);

    out = hsl_band(out, 120.0, 60.0, 0.0, greens, 1.0);
    out = hsl_band(out, 215.0, 55.0, 0.0, blues, 1.0);
    out = tint_midtones(out, vec3<f32>(0.05, 0.02, -0.03), warmth * 0.8);
    return vec4<f32>(mix(c.rgb, out, params.amount / 100.0), c.a);
}
