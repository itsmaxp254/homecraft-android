struct Params { amount: f32, edge: f32, noise: f32 }

// Contrast-adaptive sharpening: each pixel is pushed away from its four neighbours' average, by an
// amount that grows with the local contrast (so text and edges crisp up, flat sky stays flat), and
// the push is gated below a noise floor so grain is not cut into.
fn effect(uv: vec2<f32>) -> vec4<f32> {
    let c = sample(uv);
    let t = texel();
    let l = sample(uv - vec2<f32>(t.x, 0.0)).rgb;
    let r = sample(uv + vec2<f32>(t.x, 0.0)).rgb;
    let u = sample(uv - vec2<f32>(0.0, t.y)).rgb;
    let d = sample(uv + vec2<f32>(0.0, t.y)).rgb;
    let across = (l + r + u + d) * 0.25;
    let mn = min(min(l, r), min(u, d));
    let mx = max(max(l, r), max(u, d));
    // how much room the neighbourhood gives: little in flat areas, plenty at an edge
    let range = clamp((mx - mn) * 4.0, vec3<f32>(0.0), vec3<f32>(1.0));
    let strength = params.amount / 100.0 * (0.35 + params.edge / 100.0 * 0.65);
    let push = (c.rgb - across) * strength * (0.55 + range * 0.9);
    // the gate: differences smaller than the floor are treated as grain, not detail
    let floor = params.noise / 100.0 * 0.05;
    let diff = abs(c.rgb - across);
    let gate = smoothstep(vec3<f32>(floor), vec3<f32>(floor + 0.012), diff);
    let out = clamp(c.rgb + push * gate, vec3<f32>(0.0), vec3<f32>(1.0));
    return vec4<f32>(out, c.a);
}
