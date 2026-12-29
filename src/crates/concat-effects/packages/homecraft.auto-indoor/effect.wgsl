struct Params { amount: f32 }

// Tungsten balanced: the yellow cast out, white walls white, skin left alone.
fn effect(uv: vec2<f32>) -> vec4<f32> {
    let c = sample(uv);

    var out = white_balance(c.rgb, 5200.0);
    out = film_curve(out, 0.10, 0.25);
    out = contrast(out, 1.08);
    out = saturation(out, 1.04);
    out = split_tone(out, vec3<f32>(0.0, 0.0, 0.02), vec3<f32>(0.02, 0.01, -0.01), 0.4);

    return vec4<f32>(mix(c.rgb, out, params.amount / 100.0), c.a);
}
