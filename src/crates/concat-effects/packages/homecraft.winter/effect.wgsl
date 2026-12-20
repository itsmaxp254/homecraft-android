struct Params { amount: f32 }

// Cold and quiet: blue light, drained colour, clean bright edges.
// The look at full strength, then mixed back towards the picture by Amount: the
// presets are meant to be seen, so nothing here is held at half.
fn effect(uv: vec2<f32>) -> vec4<f32> {
    let c = sample(uv);
    let s = params.amount / 100.0;

    var out = white_balance(c.rgb, 9800.0);
    out = lift_gamma_gain(out, vec3<f32>(0.02, 0.02, 0.05), vec3<f32>(1.0), vec3<f32>(0.98));
    out = saturation(out, 0.72);
    out = contrast(out, 1.12);
    out = s_curve(out, 0.15);

    return vec4<f32>(mix(c.rgb, out, s), c.a);
}
