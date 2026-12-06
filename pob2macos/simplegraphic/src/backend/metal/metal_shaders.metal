#include <metal_stdlib>
using namespace metal;

struct VertexIn {
    float2 position [[attribute(0)]];
    float2 texCoord [[attribute(1)]];
    float4 color [[attribute(2)]];
    float layerIndex [[attribute(3)]];  // NEW: layer index for texture arrays
};

struct VertexOut {
    float4 position [[position]];
    float3 texCoord;  // CHANGED: float2 -> float3 (z = layer index)
    float4 color;
};

vertex VertexOut vertex_main(VertexIn in [[stage_in]]) {
    VertexOut out;
    out.position = float4(in.position, 0.0, 1.0);
    // Extend texCoord to float3, z = layer index from vertex data
    out.texCoord = float3(in.texCoord, in.layerIndex);
    out.color = in.color;
    return out;
}

fragment float4 fragment_main(VertexOut in [[stage_in]],
                              texture2d_array<float> tex [[texture(0)]],
                              sampler sam [[sampler(0)]]) {
    // Sample texture array using xy for UV coords, z for layer
    // Metal requires layer index to be uint
    float4 texColor = tex.sample(sam, in.texCoord.xy, uint(in.texCoord.z));

    // For R8Unorm textures (glyph atlas), red channel is alpha
    // Heuristic: if R is non-zero but G, B are zero, it's likely R8 format (glyph)
    if (texColor.r > 0.0 && texColor.g == 0.0 && texColor.b == 0.0) {
        float alpha = texColor.r;
        return float4(in.color.rgb, alpha * in.color.a);
    }

    // For RGBA textures (images) or dummy white texture, multiply by vertex color
    return texColor * in.color;
}
