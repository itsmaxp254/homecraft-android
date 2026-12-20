struct Params { amount: f32 }

// Hard light: crushed shadows, blown highlights, colour kept loud.
// The look at full strength, then mixed back towards the picture by Amount: the
// presets are meant to be seen, so nothing here is held at half.
fn effect(uv: vec2<f32>) -> vec4<f32> {
    let c = sample(uv);
    let s = params.amount / 100.0;

    var out = contrast(c.rgb, 1.45);
    out = s_curve(out, 0.40);
    out = saturation(out, 1.22);
    out = vibrance(out, 0.25);

    return vec4<f32>(mix(c.rgb, out, s), c.a);
}
