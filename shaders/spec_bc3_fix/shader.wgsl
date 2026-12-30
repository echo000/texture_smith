// Fragment shader for BC1/BC3-safe specular maps
// Note: Uses shared fullscreen quad vertex shader (vs_main)

struct VertexOutput {
    @builtin(position) vert_pos: vec4<f32>,
    @location(0) tex_coords: vec2<f32>,
}

@group(0) @binding(0)
var spec_texture: texture_2d<f32>;
@group(0) @binding(1)
var spec_sampler: sampler;

// Optional: the app binds a white texture here when no gloss is loaded
@group(0) @binding(2)
var gloss_texture: texture_2d<f32>;
@group(0) @binding(3)
var gloss_sampler: sampler;

struct Parameters {
    gloss_from_alpha: f32,
}

@group(1) @binding(0)
var<uniform> params: Parameters;

// BC1/BC3 store colour as 5:6:5 bits. #363636 rounds to #393439 (purple tint),
// while #383838 rounds to #393839, which is within one level of neutral.
const SOURCE_BASE: f32 = 54.0 / 255.0; // #363636
const TARGET_BASE: f32 = 56.0 / 255.0; // #383838
const TOLERANCE: f32 = 1.5 / 255.0;    // also catches #353535 and #373737

@fragment
fn fs_main(input: VertexOutput) -> @location(0) vec4<f32> {
    let spec = textureSample(spec_texture, spec_sampler, input.tex_coords);
    let gloss = textureSample(gloss_texture, gloss_sampler, input.tex_coords);

    // Only the base grey is changed; every other colour passes through
    let is_base = all(abs(spec.rgb - vec3<f32>(SOURCE_BASE)) < vec3<f32>(TOLERANCE));
    let rgb = select(spec.rgb, vec3<f32>(TARGET_BASE), is_base);

    // With no gloss loaded this multiplies by 1.0, keeping the original alpha
    let gloss_value = select(gloss.r, gloss.a, params.gloss_from_alpha >= 0.5);
    return vec4<f32>(rgb, spec.a * gloss_value);
}
