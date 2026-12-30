// Fragment shader for creating a solid colour texture
// Note: Uses shared fullscreen quad vertex shader (vs_main)

struct VertexOutput {
    @builtin(position) vert_pos: vec4<f32>,
    @location(0) tex_coords: vec2<f32>,
}

// Parameters uniform buffer (group 1), in the same order as config.toml
struct Parameters {
    width: f32,  // Used by the app to size the output
    height: f32,
    red: f32,    // Colour channels are 0-255
    green: f32,
    blue: f32,
    alpha: f32,
}

@group(1) @binding(0)
var<uniform> params: Parameters;

@fragment
fn fs_main(input: VertexOutput) -> @location(0) vec4<f32> {
    // Output the specified RGBA values as a solid colour
    return vec4<f32>(params.red, params.green, params.blue, params.alpha) / 255.0;
}
