struct Params { amount: f32 }

// Balanced first, then separated: white is neutral, the curve is a soft film one, and each hue
// takes its own small lift - greens and foliage more than skin - so no colour drags another.
fn effect(uv: vec2<f32>) -> vec4<f32> {
    let c = sample(uv);
    var out = white_balance(c.rgb, 6100.0);
    out = film_curve(out, 0.18, 0.22);
    out = s_curve(out, 0.18);
    out = saturation(out, 0.98);
    out = vibrance(out, 0.22);
    // greens: richer and a touch lighter, the foliage not the subject
    out = hsl_band(out, 110.0, 50.0, 0.0, 1.12, 1.04);
    // sky and shade: a little more blue in what is already blue
    out = hsl_band(out, 215.0, 45.0, 0.0, 1.06, 0.99);
    // skin held: a touch richer, never orange
    out = hsl_band(out, 25.0, 35.0, 0.0, 1.05, 1.02);
    // a cool floor and warm windows, the separation that reads as "graded"
    out = split_tone(out, vec3<f32>(-0.01, 0.0, 0.03), vec3<f32>(0.03, 0.02, -0.01), 0.5);
    out = vignette(out, uv, 0.10);
    return vec4<f32>(mix(c.rgb, out, params.amount / 100.0), c.a);
}
