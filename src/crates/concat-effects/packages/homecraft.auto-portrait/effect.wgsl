struct Params { amount: f32 }

// Faces first: soft contrast, warm skin held, background settled.
fn effect(uv: vec2<f32>) -> vec4<f32> {
    let c = sample(uv);

    let skin = skin_mask(c.rgb);
    var out = white_balance(c.rgb, 6400.0);
    out = film_curve(out, 0.12, 0.20);
    out = contrast(out, 1.06);
    out = saturation(out, 1.02);
    out = hsl_band(out, 25.0, 40.0, 0.0, 1.06, 1.03);
    out = split_tone(out, vec3<f32>(-0.01, 0.0, 0.02), vec3<f32>(0.03, 0.015, -0.01), 0.5);
    out = mix(out, mix(c.rgb, saturation(c.rgb, 1.03), 1.0), skin * 0.45);
    out = vignette(out, uv, 0.10);

    return vec4<f32>(mix(c.rgb, out, params.amount / 100.0), c.a);
}
