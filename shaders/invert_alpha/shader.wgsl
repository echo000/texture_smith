// Fragment shader for alpha inversion
// Note: Uses shared fullscreen quad vertex shader (vs_main)

struct VertexOutput {
    @builtin(position) vert_pos: vec4<f32>,
    @location(0) tex_coords: vec2<f32>,
}

@group(0) @binding(0)
var input_texture: texture_2d<f32>;
@group(0) @binding(1)
var input_sampler: sampler;

// Inverts the alpha channel by computing (1.0 - alpha)
// RGB channels are preserved
// Useful for flipping opacity masks, or gloss/roughness packed in alpha

@fragment
fn fs_main(input: VertexOutput) -> @location(0) vec4<f32> {
    let pixel = textureSample(input_texture, input_sampler, input.tex_coords);

    // Preserve original RGB, invert alpha
    return vec4<f32>(pixel.rgb, 1.0 - pixel.a);
}
