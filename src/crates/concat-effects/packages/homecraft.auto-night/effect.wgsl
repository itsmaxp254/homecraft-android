struct Params { amount: f32 }

// Night lifted without noise: shadows up, highlights cool, colour held.
fn effect(uv: vec2<f32>) -> vec4<f32> {
    let c = sample(uv);

    var out = white_balance(c.rgb, 6700.0);
    out = lift_gamma_gain(out, vec3<f32>(0.03, 0.03, 0.05), vec3<f32>(1.05), vec3<f32>(0.98));
    out = film_curve(out, 0.05, 0.30);
    out = saturation(out, 0.98);
    out = vibrance(out, 0.25);
    out = split_tone(out, vec3<f32>(-0.02, 0.01, 0.06), vec3<f32>(0.03, 0.02, 0.0), 0.7);
    out = vignette(out, uv, 0.18);

    return vec4<f32>(mix(c.rgb, out, params.amount / 100.0), c.a);
}
