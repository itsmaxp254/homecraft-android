struct Params { amount: f32, greens: f32, blues: f32, warmth: f32 }

// Cool Cinematic, tuned to its tile: luma 101 -> 90 (deep), saturation 13.6 -> 23,
// blue-difference up to 125 (steel), red down to 126.
fn effect(uv: vec2<f32>) -> vec4<f32> {
    let c = sample(uv);
    let greens = 1.0 + params.greens / 100.0 * 0.45;
    let blues = 1.0 + params.blues / 100.0 * 0.40;
    let warmth = params.warmth / 100.0;

    var out = white_balance(c.rgb, 7600.0);
    out = out * 0.89;
    out = film_curve(out, 0.24, 0.26);
    out = contrast(out, 1.18);
    out = saturation(out, 1.70);
    out = tint_midtones(out, vec3<f32>(-0.05, 0.0, 0.07), 1.0);
    out = split_tone(out, vec3<f32>(0.0, 0.02, 0.08), vec3<f32>(0.02, 0.01, 0.02), 0.9);

    out = hsl_band(out, 120.0, 60.0, 0.0, greens, 1.0);
    out = hsl_band(out, 215.0, 55.0, 0.0, blues, 1.0);
    out = tint_midtones(out, vec3<f32>(0.05, 0.02, -0.03), warmth * 0.8);
    return vec4<f32>(mix(c.rgb, out, params.amount / 100.0), c.a);
}
