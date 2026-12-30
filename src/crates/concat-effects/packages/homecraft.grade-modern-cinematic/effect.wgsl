struct Params { amount: f32, greens: f32, blues: f32, warmth: f32 }

// Modern Cinematic, tuned to the reference tile: measured across the same frame,
// luma 101 -> 95, saturation 13.6 -> 24.9, red-difference down (warm -> teal),
// blue held. Strong on purpose.
fn effect(uv: vec2<f32>) -> vec4<f32> {
    let c = sample(uv);
    let greens = 1.0 + params.greens / 100.0 * 0.45;
    let blues = 1.0 + params.blues / 100.0 * 0.40;
    let warmth = params.warmth / 100.0;

    var out = white_balance(c.rgb, 6500.0);
    out = out * 0.94;
    out = film_curve(out, 0.25, 0.30);
    out = contrast(out, 1.25);
    out = saturation(out, 1.80);
    out = split_tone(out, vec3<f32>(-0.05, 0.03, 0.10), vec3<f32>(0.04, 0.02, -0.03), 1.0);
    out = tint_midtones(out, vec3<f32>(-0.02, 0.02, 0.03), 1.0);
    out = hsl_band(out, 25.0, 38.0, 0.0, 1.05, 1.02);

    out = hsl_band(out, 120.0, 60.0, 0.0, greens, 1.0);
    out = hsl_band(out, 215.0, 55.0, 0.0, blues, 1.0);
    out = tint_midtones(out, vec3<f32>(0.05, 0.02, -0.03), warmth * 0.8);
    return vec4<f32>(mix(c.rgb, out, params.amount / 100.0), c.a);
}
