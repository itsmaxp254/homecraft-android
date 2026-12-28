struct Params { amount: f32 }

// Balanced first, then separated: white is neutral, the curve is a soft film one, and each hue
// takes its own small lift - greens and foliage more than skin - so no colour drags another.
fn effect(uv: vec2<f32>) -> vec4<f32> {
    let c = sample(uv);
    // Measured against a TikTok export of the same take: luma 101 -> 96, saturation 13.6 -> 19.4,
    // the blue-difference channel 118.7 -> 114.9. That is a real grade, not a nudge.
    var out = white_balance(c.rgb, 6300.0);
    out = film_curve(out, 0.25, 0.22);
    out = s_curve(out, 0.30);
    out = saturation(out, 1.22);
    out = vibrance(out, 0.18);
    // greens: richer and a touch lighter, the foliage not the subject
    out = hsl_band(out, 110.0, 50.0, 0.0, 1.16, 1.05);
    // sky and shade: a little more blue in what is already blue
    out = hsl_band(out, 215.0, 45.0, 0.0, 1.12, 1.0);
    // skin held: richer, warmer, never orange
    out = hsl_band(out, 25.0, 35.0, 0.0, 1.10, 1.04);
    // a cool floor and warm windows, the separation that reads as "graded"
    out = split_tone(out, vec3<f32>(-0.02, 0.0, 0.04), vec3<f32>(0.04, 0.02, -0.02), 0.6);
    out = vignette(out, uv, 0.12);
    return vec4<f32>(mix(c.rgb, out, params.amount / 100.0), c.a);
}
