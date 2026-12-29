struct Params { amount: f32 }

// Golden hour held: warm highs, magenta air, cool floor for contrast.
fn effect(uv: vec2<f32>) -> vec4<f32> {
    let c = sample(uv);

    var out = white_balance(c.rgb, 4800.0);
    out = film_curve(out, 0.15, 0.25);
    out = contrast(out, 1.10);
    out = saturation(out, 1.15);
    out = split_tone(out, vec3<f32>(-0.02, 0.0, 0.05), vec3<f32>(0.06, 0.02, 0.02), 0.8);
    out = hsl_band(out, 330.0, 50.0, 0.0, 1.15, 1.0);
    out = vignette(out, uv, 0.22);

    return vec4<f32>(mix(c.rgb, out, params.amount / 100.0), c.a);
}
