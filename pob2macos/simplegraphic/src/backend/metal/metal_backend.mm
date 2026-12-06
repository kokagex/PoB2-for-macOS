/*
 * SimpleGraphic - Metal Backend
 * Metal rendering implementation for macOS
 */

#import <Metal/Metal.h>
#import <MetalKit/MetalKit.h>
#import <QuartzCore/CAMetalLayer.h>

#include "sg_internal.h"
#include "dds_loader.h"
#include <stdio.h>
#include <GLFW/glfw3.h>

#define GLFW_EXPOSE_NATIVE_COCOA
#include <GLFW/glfw3native.h>

/* ===== Metal Context ===== */

// Vertex structure for text rendering
// CRITICAL: sizeof(TextVertex) must match stride in vertex descriptor
typedef struct TextVertex {
    float position[2];      // 8 bytes (offset 0)
    float texCoord[2];      // 8 bytes (offset 8)
    float color[4];         // 16 bytes (offset 16)
    float layerIndex;       // 4 bytes (offset 32) - for texture2d_array
    // Total: 36 bytes - matches stride below
} TextVertex;

#define METAL_FRAMES_IN_FLIGHT 3
#define METAL_VERTEX_CAPACITY 200000

typedef struct MetalContext {
    id<MTLDevice> device;
    id<MTLCommandQueue> commandQueue;
    CAMetalLayer* metalLayer;
    id<MTLRenderPipelineState> pipelineState;
    id<MTLLibrary> library;
    id<MTLSamplerState> samplerState;

    id<MTLCommandBuffer> commandBuffer;
    id<MTLRenderCommandEncoder> renderEncoder;
    id<CAMetalDrawable> currentDrawable;

    id<MTLBuffer> vertexBuffers[METAL_FRAMES_IN_FLIGHT];
    id<MTLBuffer> currentVertexBuffer;
    NSUInteger vertexBufferSize;
    NSUInteger textVertexCount;
    NSUInteger flushedVertexCount;
    id<MTLTexture> currentTexture;
    NSUInteger frameIndex;
    dispatch_semaphore_t frameSlots;
    bool frameHoldsSlot;

    id<MTLTexture> dummyWhiteTexture;

    float clearColor[4];
    float drawColor[4];
} MetalContext;

typedef struct QuadCorner {
    float x, y, s, t;
} QuadCorner;

/* ===== Forward Declarations ===== */

static bool metal_init(SGContext* ctx);
static void metal_shutdown(SGContext* ctx);
static void metal_begin_frame(SGContext* ctx);
static void metal_end_frame(SGContext* ctx);
static void metal_present(SGContext* ctx);
static void metal_set_clear_color(float r, float g, float b, float a);
static void metal_set_draw_color(float r, float g, float b, float a);
static void metal_set_viewport(int x, int y, int width, int height);
static void* metal_create_texture(int width, int height, const void* data);
static void* metal_create_compressed_texture(int width, int height, uint32_t format, const void* data, size_t dataSize);
static void* metal_create_compressed_texture_array(int width, int height, uint32_t format, const void* dds_tex_ptr, const void* decompressed_data_ptr);
static void metal_destroy_texture(void* texture);
static void metal_update_texture(void* texture, const void* data);
static void metal_draw_glyph(void* texture, int x, int y, int width, int height,
                             float u0, float v0, float u1, float v1,
                             float r, float g, float b, float a);
static void metal_draw_image(struct ImageHandle_s* handle, float left, float top,
                             float width, float height,
                             float tcLeft, float tcTop, float tcRight, float tcBottom);
static void metal_draw_quad(struct ImageHandle_s* handle,
                           float x1, float y1, float x2, float y2,
                           float x3, float y3, float x4, float y4,
                           float s1, float t1, float s2, float t2,
                           float s3, float t3, float s4, float t4);

/* ===== Metal Shader Source ===== */

static const char* metalShaderSource = R"(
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
)";

/* ===== Initialization ===== */

static bool metal_init(SGContext* ctx) {
    if (!ctx) return false;

    printf("Metal: Initializing\n");

    // Create Metal context
    MetalContext* metal = (MetalContext*)calloc(1, sizeof(MetalContext));
    if (!metal) {
        fprintf(stderr, "Metal: Failed to allocate context\n");
        return false;
    }

    // Get Metal device
    metal->device = MTLCreateSystemDefaultDevice();
    if (!metal->device) {
        fprintf(stderr, "Metal: No Metal-capable device found\n");
        free(metal);
        return false;
    }

    printf("Metal: Using device: %s\n", [[metal->device name] UTF8String]);

    // Create command queue
    metal->commandQueue = [metal->device newCommandQueue];
    if (!metal->commandQueue) {
        fprintf(stderr, "Metal: Failed to create command queue\n");
        free(metal);
        return false;
    }

    // Compile shader library from source
    NSString* shaderSource = [NSString stringWithUTF8String:metalShaderSource];
    NSError* error = nil;
    metal->library = [metal->device newLibraryWithSource:shaderSource options:nil error:&error];
    if (!metal->library) {
        fprintf(stderr, "Metal: Failed to compile shaders: %s\n",
                [[error localizedDescription] UTF8String]);
        free(metal);
        return false;
    }
    printf("Metal: Shaders compiled successfully\n");

    // Get native window handle
    NSWindow* nsWindow = glfwGetCocoaWindow((GLFWwindow*)ctx->window);
    if (!nsWindow) {
        fprintf(stderr, "Metal: Failed to get Cocoa window\n");
        free(metal);
        return false;
    }

    // Create Metal layer
    metal->metalLayer = [CAMetalLayer layer];
    metal->metalLayer.device = metal->device;
    metal->metalLayer.pixelFormat = MTLPixelFormatBGRA8Unorm;
    metal->metalLayer.framebufferOnly = YES;
    metal->metalLayer.opaque = YES;

    // Set layer size
    CGSize drawableSize = CGSizeMake(ctx->width, ctx->height);
    metal->metalLayer.drawableSize = drawableSize;
    metal->metalLayer.contentsScale = ctx->dpi_scale;

    // Attach layer to window
    NSView* contentView = [nsWindow contentView];
    [contentView setWantsLayer:YES];
    [contentView setLayer:metal->metalLayer];

    // Initialize clear color
    metal->clearColor[0] = 0.0f;
    metal->clearColor[1] = 0.0f;
    metal->clearColor[2] = 0.0f;
    metal->clearColor[3] = 1.0f;

    metal->drawColor[0] = 1.0f;
    metal->drawColor[1] = 1.0f;
    metal->drawColor[2] = 1.0f;
    metal->drawColor[3] = 1.0f;

    // Create render pipeline state
    id<MTLFunction> vertexFunction = [metal->library newFunctionWithName:@"vertex_main"];
    id<MTLFunction> fragmentFunction = [metal->library newFunctionWithName:@"fragment_main"];

    if (!vertexFunction || !fragmentFunction) {
        fprintf(stderr, "Metal: Failed to load shader functions\n");
        free(metal);
        return false;
    }

    // Create vertex descriptor
    MTLVertexDescriptor* vertexDesc = [[MTLVertexDescriptor alloc] init];

    // Position (float2)
    vertexDesc.attributes[0].format = MTLVertexFormatFloat2;
    vertexDesc.attributes[0].offset = 0;
    vertexDesc.attributes[0].bufferIndex = 0;

    // TexCoord (float2)
    vertexDesc.attributes[1].format = MTLVertexFormatFloat2;
    vertexDesc.attributes[1].offset = 8;
    vertexDesc.attributes[1].bufferIndex = 0;

    // Color (float4)
    vertexDesc.attributes[2].format = MTLVertexFormatFloat4;
    vertexDesc.attributes[2].offset = 16;
    vertexDesc.attributes[2].bufferIndex = 0;

    // Layer Index (float) - for texture2d_array sampling
    vertexDesc.attributes[3].format = MTLVertexFormatFloat;
    vertexDesc.attributes[3].offset = 32;
    vertexDesc.attributes[3].bufferIndex = 0;

    // Layout - CRITICAL: stride must be 36 bytes to match TextVertex struct
    // position(8) + texCoord(8) + color(16) + layerIndex(4) = 36 bytes
    vertexDesc.layouts[0].stride = sizeof(TextVertex);  // Must be 36
    if (sizeof(TextVertex) != 36) {
        fprintf(stderr, "Metal: ERROR - TextVertex size is %zu, expected 36 bytes\n", sizeof(TextVertex));
    }
    vertexDesc.layouts[0].stepFunction = MTLVertexStepFunctionPerVertex;
    vertexDesc.layouts[0].stepRate = 1;

    MTLRenderPipelineDescriptor* pipelineDesc = [[MTLRenderPipelineDescriptor alloc] init];
    pipelineDesc.vertexFunction = vertexFunction;
    pipelineDesc.fragmentFunction = fragmentFunction;
    pipelineDesc.vertexDescriptor = vertexDesc;
    pipelineDesc.colorAttachments[0].pixelFormat = MTLPixelFormatBGRA8Unorm;

    // Enable alpha blending
    pipelineDesc.colorAttachments[0].blendingEnabled = YES;
    pipelineDesc.colorAttachments[0].sourceRGBBlendFactor = MTLBlendFactorSourceAlpha;
    pipelineDesc.colorAttachments[0].destinationRGBBlendFactor = MTLBlendFactorOneMinusSourceAlpha;
    pipelineDesc.colorAttachments[0].rgbBlendOperation = MTLBlendOperationAdd;
    pipelineDesc.colorAttachments[0].sourceAlphaBlendFactor = MTLBlendFactorOne;
    pipelineDesc.colorAttachments[0].destinationAlphaBlendFactor = MTLBlendFactorOneMinusSourceAlpha;
    pipelineDesc.colorAttachments[0].alphaBlendOperation = MTLBlendOperationAdd;

    metal->pipelineState = [metal->device newRenderPipelineStateWithDescriptor:pipelineDesc error:&error];
    if (!metal->pipelineState) {
        fprintf(stderr, "Metal: Failed to create pipeline state: %s\n",
                [[error localizedDescription] UTF8String]);
        free(metal);
        return false;
    }

    // Create sampler state for texture filtering (texture2d_array requires all 3 dimensions)
    MTLSamplerDescriptor* samplerDesc = [[MTLSamplerDescriptor alloc] init];
    samplerDesc.minFilter = MTLSamplerMinMagFilterLinear;
    samplerDesc.magFilter = MTLSamplerMinMagFilterLinear;
    samplerDesc.sAddressMode = MTLSamplerAddressModeClampToEdge;  // U axis - No tiling, prevents artifacts with BC7
    samplerDesc.tAddressMode = MTLSamplerAddressModeClampToEdge;  // V axis - No tiling, prevents artifacts with BC7
    samplerDesc.rAddressMode = MTLSamplerAddressModeClampToEdge;  // Layer axis - Required for texture2d_array
    metal->samplerState = [metal->device newSamplerStateWithDescriptor:samplerDesc];

    metal->vertexBufferSize = METAL_VERTEX_CAPACITY * sizeof(TextVertex);
    for (int i = 0; i < METAL_FRAMES_IN_FLIGHT; i++) {
        metal->vertexBuffers[i] = [metal->device newBufferWithLength:metal->vertexBufferSize
                                                             options:MTLResourceStorageModeShared];
    }
    metal->currentVertexBuffer = metal->vertexBuffers[0];
    metal->frameSlots = dispatch_semaphore_create(METAL_FRAMES_IN_FLIGHT);

    // Store in renderer
    ctx->renderer->backend_data = metal;

    // Create dummy 1x1 white texture for solid color rendering
    // CRITICAL: Must be texture2d_array to match shader expectations
    MTLTextureDescriptor* dummyDesc = [MTLTextureDescriptor new];
    dummyDesc.textureType = MTLTextureType2DArray;  // Match shader
    dummyDesc.pixelFormat = MTLPixelFormatRGBA8Unorm;
    dummyDesc.width = 1;
    dummyDesc.height = 1;
    dummyDesc.arrayLength = 1;  // Single layer
    dummyDesc.usage = MTLTextureUsageShaderRead;
    dummyDesc.storageMode = MTLStorageModeShared;
    dummyDesc.mipmapLevelCount = 1;

    metal->dummyWhiteTexture = [metal->device newTextureWithDescriptor:dummyDesc];
    uint32_t white = 0xFFFFFFFF;  // RGBA white
    [metal->dummyWhiteTexture replaceRegion:MTLRegionMake2D(0, 0, 1, 1)
                                mipmapLevel:0
                                      slice:0  // Layer 0
                                  withBytes:&white
                                bytesPerRow:4
                              bytesPerImage:4];

    printf("Metal: Initialization complete\n");
    return true;
}

static void metal_shutdown(SGContext* ctx) {
    if (!ctx || !ctx->renderer) return;

    MetalContext* metal = (MetalContext*)ctx->renderer->backend_data;
    if (!metal) return;

    printf("Metal: Shutting down\n");

    // Release Metal objects (ARC will handle it)
    metal->commandQueue = nil;
    metal->device = nil;
    metal->metalLayer = nil;
    metal->pipelineState = nil;
    metal->library = nil;

    free(metal);
    ctx->renderer->backend_data = NULL;
}

static void metal_release_frame_slot(MetalContext* metal) {
    if (metal->frameSlots && metal->frameHoldsSlot) {
        metal->frameHoldsSlot = false;
        dispatch_semaphore_signal(metal->frameSlots);
    }
}

static void metal_begin_frame(SGContext* ctx) {
    if (!ctx || !ctx->renderer) return;

    MetalContext* metal = (MetalContext*)ctx->renderer->backend_data;
    if (!metal) return;

    if (metal->frameSlots) {
        dispatch_semaphore_wait(metal->frameSlots, DISPATCH_TIME_FOREVER);
        metal->frameHoldsSlot = true;
    }

    metal->textVertexCount = 0;
    metal->flushedVertexCount = 0;
    metal->currentTexture = nil;
    metal->frameIndex = (metal->frameIndex + 1) % METAL_FRAMES_IN_FLIGHT;
    metal->currentVertexBuffer = metal->vertexBuffers[metal->frameIndex];

    metal->currentDrawable = [metal->metalLayer nextDrawable];
    if (!metal->currentDrawable) {
        metal_release_frame_slot(metal);
        return;
    }

    metal->commandBuffer = [metal->commandQueue commandBuffer];

    MTLRenderPassDescriptor* renderPass = [MTLRenderPassDescriptor renderPassDescriptor];
    renderPass.colorAttachments[0].texture = metal->currentDrawable.texture;
    renderPass.colorAttachments[0].loadAction = MTLLoadActionClear;
    renderPass.colorAttachments[0].storeAction = MTLStoreActionStore;
    renderPass.colorAttachments[0].clearColor = MTLClearColorMake(
        metal->clearColor[0],
        metal->clearColor[1],
        metal->clearColor[2],
        metal->clearColor[3]
    );

    metal->renderEncoder = [metal->commandBuffer renderCommandEncoderWithDescriptor:renderPass];

    MTLScissorRect fullScreen = { 0, 0, metal->currentDrawable.texture.width, metal->currentDrawable.texture.height };
    [metal->renderEncoder setScissorRect:fullScreen];
}

static void metal_flush_batch(MetalContext* metal) {
    if (metal->currentTexture && metal->textVertexCount > metal->flushedVertexCount) {
        [metal->renderEncoder setRenderPipelineState:metal->pipelineState];
        [metal->renderEncoder setVertexBuffer:metal->currentVertexBuffer offset:0 atIndex:0];
        [metal->renderEncoder setFragmentTexture:metal->currentTexture atIndex:0];
        [metal->renderEncoder setFragmentSamplerState:metal->samplerState atIndex:0];
        [metal->renderEncoder drawPrimitives:MTLPrimitiveTypeTriangle
                                  vertexStart:metal->flushedVertexCount
                                  vertexCount:metal->textVertexCount - metal->flushedVertexCount];
    }
    metal->flushedVertexCount = metal->textVertexCount;
}

static void metal_end_frame(SGContext* ctx) {
    if (!ctx || !ctx->renderer) return;

    MetalContext* metal = (MetalContext*)ctx->renderer->backend_data;
    if (!metal) return;
    if (!metal->renderEncoder) {
        metal_release_frame_slot(metal);
        return;
    }

    @try {
        metal_flush_batch(metal);
        metal->textVertexCount = 0;
        metal->flushedVertexCount = 0;

        [metal->renderEncoder endEncoding];
        metal->renderEncoder = nil;

        dispatch_semaphore_t frameSlots = metal->frameSlots;
        if (frameSlots) {
            [metal->commandBuffer addCompletedHandler:^(id<MTLCommandBuffer> buffer) {
                (void)buffer;
                dispatch_semaphore_signal(frameSlots);
            }];
            metal->frameHoldsSlot = false;
        }

        [metal->commandBuffer presentDrawable:metal->currentDrawable];
        [metal->commandBuffer commit];

        metal->commandBuffer = nil;
        metal->currentDrawable = nil;
    }
    @catch (NSException *exception) {
        fprintf(stderr, "METAL ERROR in end_frame: %s - %s\n",
                [[exception name] UTF8String],
                [[exception reason] UTF8String]);
    }
}

static void metal_present(SGContext* ctx) {
    (void)ctx;
    // Already presented in begin_frame
}

static void metal_set_clear_color(float r, float g, float b, float a) {
    if (!g_ctx || !g_ctx->renderer) return;

    MetalContext* metal = (MetalContext*)g_ctx->renderer->backend_data;
    if (!metal) return;

    metal->clearColor[0] = r;
    metal->clearColor[1] = g;
    metal->clearColor[2] = b;
    metal->clearColor[3] = a;
}

static void metal_set_draw_color(float r, float g, float b, float a) {
    if (!g_ctx || !g_ctx->renderer) return;

    MetalContext* metal = (MetalContext*)g_ctx->renderer->backend_data;
    if (!metal) return;

    metal->drawColor[0] = r;
    metal->drawColor[1] = g;
    metal->drawColor[2] = b;
    metal->drawColor[3] = a;
}

static void metal_set_viewport(int x, int y, int width, int height) {
    if (!g_ctx || !g_ctx->renderer) return;

    MetalContext* metal = (MetalContext*)g_ctx->renderer->backend_data;
    if (!metal || !metal->renderEncoder) return;

    metal_flush_batch(metal);

    NSUInteger sx = (NSUInteger)(NSInteger)x;
    NSUInteger sy = (NSUInteger)(NSInteger)y;
    NSUInteger sw = (NSUInteger)(NSInteger)width;
    NSUInteger sh = (NSUInteger)(NSInteger)height;

    if (metal->currentDrawable) {
        NSUInteger drawableW = metal->currentDrawable.texture.width;
        NSUInteger drawableH = metal->currentDrawable.texture.height;

        if (sx >= drawableW) sx = drawableW > 0 ? drawableW - 1 : 0;
        if (sy >= drawableH) sy = drawableH > 0 ? drawableH - 1 : 0;
        if (sx + sw > drawableW) sw = drawableW - sx;
        if (sy + sh > drawableH) sh = drawableH - sy;
        if (sw == 0) sw = 1;
        if (sh == 0) sh = 1;
    }

    MTLScissorRect scissor = { sx, sy, sw, sh };
    [metal->renderEncoder setScissorRect:scissor];
}

static void* metal_create_texture(int width, int height, const void* data) {
    if (!g_ctx || !g_ctx->renderer) return NULL;

    MetalContext* metal = (MetalContext*)g_ctx->renderer->backend_data;
    if (!metal || !metal->device) return NULL;

    printf("Metal: Creating RGBA texture %dx%d\n", width, height);

    MTLTextureDescriptor* desc = [MTLTextureDescriptor new];
    desc.textureType = MTLTextureType2DArray;
    desc.width = width;
    desc.height = height;
    desc.arrayLength = 1;
    desc.pixelFormat = MTLPixelFormatRGBA8Unorm;
    desc.usage = MTLTextureUsageShaderRead;
    desc.storageMode = MTLStorageModeShared;
    desc.mipmapLevelCount = 1;

    id<MTLTexture> texture = [metal->device newTextureWithDescriptor:desc];
    if (!texture) {
        fprintf(stderr, "Metal: Failed to create texture array\n");
        return NULL;
    }

    if (data) {
        NSUInteger bytesPerRow = (NSUInteger)(width * 4);
        [texture replaceRegion:MTLRegionMake2D(0, 0, width, height)
                   mipmapLevel:0
                         slice:0
                     withBytes:data
                   bytesPerRow:bytesPerRow
                 bytesPerImage:bytesPerRow * height];
    }

    return (__bridge_retained void*)texture;
}

static void* metal_create_compressed_texture(int width, int height, uint32_t format, const void* data, size_t dataSize) {
    if (!g_ctx || !g_ctx->renderer) return NULL;

    MetalContext* metal = (MetalContext*)g_ctx->renderer->backend_data;
    if (!metal || !metal->device) return NULL;

    // Map DDS/DXGI formats to Metal pixel formats
    MTLPixelFormat pixelFormat;
    switch (format) {
        case 0x47:  // DXGI_FORMAT_BC1_UNORM
            pixelFormat = MTLPixelFormatBC1_RGBA;
            break;
        case 0x62:  // DXGI_FORMAT_BC7_UNORM
            pixelFormat = MTLPixelFormatBC7_RGBAUnorm;
            break;
        default:
            fprintf(stderr, "Metal: Unsupported compressed format: 0x%X\n", format);
            return NULL;
    }

    printf("Metal: Creating compressed texture array %dx%d, format=0x%X (MTL=%d), arrayLength=1\n",
           width, height, format, (int)pixelFormat);

    // Create texture descriptor as texture2d_array with arrayLength=1
    MTLTextureDescriptor* desc = [MTLTextureDescriptor new];
    desc.textureType = MTLTextureType2DArray;  // Array type for consistency
    desc.width = width;
    desc.height = height;
    desc.arrayLength = 1;  // Single layer for non-array compressed textures
    desc.pixelFormat = pixelFormat;
    desc.usage = MTLTextureUsageShaderRead;
    desc.storageMode = MTLStorageModeManaged;
    desc.mipmapLevelCount = 1;

    // Create texture
    id<MTLTexture> texture = [metal->device newTextureWithDescriptor:desc];
    if (!texture) {
        fprintf(stderr, "Metal: Failed to create compressed texture array\n");
        return NULL;
    }

    // Upload compressed data (to layer 0)
    if (data && dataSize > 0) {
        // Calculate bytes per row for compressed formats
        // BC1: 8 bytes per 4x4 block
        // BC7: 16 bytes per 4x4 block
        int bytesPerBlock = (format == 0x47) ? 8 : 16;
        int blocksWide = (width + 3) / 4;
        int blocksHigh = (height + 3) / 4;
        NSUInteger bytesPerRow = blocksWide * bytesPerBlock;
        NSUInteger bytesPerImage = bytesPerRow * blocksHigh;

        MTLRegion region = MTLRegionMake2D(0, 0, width, height);
        [texture replaceRegion:region
                   mipmapLevel:0
                         slice:0  // Layer 0
                     withBytes:data
                   bytesPerRow:bytesPerRow
                 bytesPerImage:bytesPerImage];

        printf("Metal: Uploaded %zu bytes of compressed data to layer 0\n", dataSize);
    }

    // Retain the texture to keep it alive
    return (__bridge_retained void*)texture;
}

static void* metal_create_compressed_texture_array(int width, int height, uint32_t format, const void* dds_tex_ptr, const void* decompressed_data_ptr) {
    if (!g_ctx || !g_ctx->renderer) return NULL;
    if (!dds_tex_ptr) return NULL;

    const DDS_Texture* dds_tex = (const DDS_Texture*)dds_tex_ptr;

    MetalContext* metal = (MetalContext*)g_ctx->renderer->backend_data;
    if (!metal || !metal->device) return NULL;

    uint32_t arraySize = dds_tex->arraySize;
    if (arraySize == 0) {
        fprintf(stderr, "Metal: Invalid arraySize=0 for texture array\n");
        return NULL;
    }

    // Map DDS/DXGI formats to Metal pixel formats
    MTLPixelFormat pixelFormat;
    switch (format) {
        case 0x47:  // DXGI_FORMAT_BC1_UNORM
            pixelFormat = MTLPixelFormatBC1_RGBA;
            break;
        case 0x62:  // DXGI_FORMAT_BC7_UNORM
            pixelFormat = MTLPixelFormatBC7_RGBAUnorm;
            break;
        default:
            fprintf(stderr, "Metal: Unsupported compressed format for array: 0x%X\n", format);
            return NULL;
    }

    printf("Metal: Creating compressed texture2d_array %dx%d, format=0x%X (MTL=%d), layers=%u\n",
           width, height, format, (int)pixelFormat, arraySize);

    // Create texture descriptor for 2D array
    MTLTextureDescriptor* desc = [MTLTextureDescriptor new];
    desc.textureType = MTLTextureType2DArray;  // CRITICAL: Type2DArray not Type2D
    desc.width = width;
    desc.height = height;
    desc.arrayLength = arraySize;
    desc.pixelFormat = pixelFormat;
    desc.usage = MTLTextureUsageShaderRead;
    desc.storageMode = MTLStorageModeManaged;
    desc.mipmapLevelCount = 1;

    // Create texture
    id<MTLTexture> texture = [metal->device newTextureWithDescriptor:desc];
    if (!texture) {
        fprintf(stderr, "Metal: Failed to create compressed texture2d_array\n");
        return NULL;
    }

    // Calculate bytes per row for compressed formats
    // BC1: 8 bytes per 4x4 block
    // BC7: 16 bytes per 4x4 block
    int bytesPerBlock = (format == 0x47) ? 8 : 16;
    int blocksWide = (width + 3) / 4;
    int blocksHigh = (height + 3) / 4;
    NSUInteger bytesPerRow = blocksWide * bytesPerBlock;
    NSUInteger bytesPerImage = bytesPerRow * blocksHigh;

    printf("Metal: Uploading %u layers, %lu bytes per layer\n", arraySize, (unsigned long)bytesPerImage);

    // Upload each layer
    MTLRegion region = MTLRegionMake2D(0, 0, width, height);
    for (uint32_t layer = 0; layer < arraySize; layer++) {
        const uint8_t* layer_data = dds_get_array_layer(dds_tex, layer);
        if (!layer_data) {
            fprintf(stderr, "Metal: Failed to get layer %u data\n", layer);
            // Release texture and return NULL
            texture = nil;
            return NULL;
        }

        [texture replaceRegion:region
                   mipmapLevel:0
                         slice:layer  // CRITICAL: slice parameter for array layer
                     withBytes:layer_data
                   bytesPerRow:bytesPerRow
                 bytesPerImage:bytesPerImage];
    }

    printf("Metal: Successfully created texture2d_array with %u layers\n", arraySize);

    // Retain the texture to keep it alive
    return (__bridge_retained void*)texture;
}

static void metal_destroy_texture(void* texture) {
    if (!texture) return;

    // Release the retained texture
    id<MTLTexture> mtlTexture = (__bridge_transfer id<MTLTexture>)texture;
    mtlTexture = nil;
}

static void metal_update_texture(void* texture, const void* data) {
    if (!texture || !data) return;

    id<MTLTexture> mtlTexture = (__bridge id<MTLTexture>)texture;

    // Get texture dimensions and format
    NSUInteger width = [mtlTexture width];
    NSUInteger height = [mtlTexture height];
    MTLPixelFormat format = [mtlTexture pixelFormat];

    // Calculate bytesPerRow based on format
    NSUInteger bytesPerRow = width;  // Default for R8
    if (format == MTLPixelFormatRGBA8Unorm) {
        bytesPerRow = width * 4;
    }

    // Calculate bytesPerImage (required for texture2d_array)
    NSUInteger bytesPerImage = bytesPerRow * height;

    // Update entire texture (texture2d_array requires slice and bytesPerImage)
    MTLRegion region = MTLRegionMake2D(0, 0, width, height);
    [mtlTexture replaceRegion:region
                  mipmapLevel:0
                        slice:0
                    withBytes:data
                  bytesPerRow:bytesPerRow
                bytesPerImage:bytesPerImage];
}

static NSUInteger metal_vertex_capacity(const MetalContext* metal) {
    return metal->vertexBufferSize / sizeof(TextVertex);
}

#define METAL_RETURN_IF_FULL(metal, message) \
    if ((metal)->textVertexCount + 6 > metal_vertex_capacity(metal)) { \
        printf(message, (unsigned long)(metal)->textVertexCount, (unsigned long)metal_vertex_capacity(metal)); \
        return; \
    }

static void metal_use_texture(MetalContext* metal, id<MTLTexture> texture) {
    if (metal->currentTexture && metal->currentTexture != texture) {
        metal_flush_batch(metal);
    }
    metal->currentTexture = texture;
}

static float metal_ndc_x(float x) {
    return (x / (float)g_ctx->width) * 2.0f - 1.0f;
}

static float metal_ndc_y(float y) {
    return 1.0f - (y / (float)g_ctx->height) * 2.0f;
}

static void metal_emit_quad(MetalContext* metal, const QuadCorner corners[4],
                            const float color[4], float layerIndex) {
    static const int triangleCorners[6] = { 0, 1, 2, 0, 2, 3 };

    TextVertex* vertices = (TextVertex*)[metal->currentVertexBuffer contents] + metal->textVertexCount;
    for (int i = 0; i < 6; i++) {
        const QuadCorner* corner = &corners[triangleCorners[i]];
        vertices[i].position[0] = corner->x;
        vertices[i].position[1] = corner->y;
        vertices[i].texCoord[0] = corner->s;
        vertices[i].texCoord[1] = corner->t;
        memcpy(vertices[i].color, color, sizeof(vertices[i].color));
        vertices[i].layerIndex = layerIndex;
    }
    metal->textVertexCount += 6;
}

static void metal_draw_glyph(void* texture, int x, int y, int width, int height,
                             float u0, float v0, float u1, float v1,
                             float r, float g, float b, float a) {
    if (!g_ctx || !g_ctx->renderer || !texture) return;

    MetalContext* metal = (MetalContext*)g_ctx->renderer->backend_data;
    if (!metal || !metal->renderEncoder) return;

    METAL_RETURN_IF_FULL(metal, "ERROR: Glyph vertex buffer overflow (%lu / %lu)\n")

    metal_use_texture(metal, (__bridge id<MTLTexture>)texture);

    float x0 = metal_ndc_x((float)x);
    float y0 = metal_ndc_y((float)y);
    float x1 = metal_ndc_x((float)(x + width));
    float y1 = metal_ndc_y((float)(y + height));

    const QuadCorner corners[4] = {
        { x0, y0, u0, v0 },
        { x0, y1, u0, v1 },
        { x1, y1, u1, v1 },
        { x1, y0, u1, v0 },
    };
    const float color[4] = { r, g, b, a };
    metal_emit_quad(metal, corners, color, 0.0f);
}

static void metal_draw_image(struct ImageHandle_s* handle, float left, float top,
                             float width, float height,
                             float tcLeft, float tcTop, float tcRight, float tcBottom) {
    if (!g_ctx || !g_ctx->renderer) return;

    MetalContext* metal = (MetalContext*)g_ctx->renderer->backend_data;
    if (!metal || !metal->renderEncoder) {
        static int warnCount = 0;
        if (warnCount++ < 3) {
            printf("WARNING: metal_draw_image called but renderEncoder is %s\n",
                   !metal ? "NULL (no metal)" : "NULL (no encoder)");
        }
        return;
    }

    id<MTLTexture> texture = metal->dummyWhiteTexture;
    if (handle && handle->texture) {
        texture = (__bridge id<MTLTexture>)handle->texture;
    }

    METAL_RETURN_IF_FULL(metal, "ERROR: Image vertex buffer overflow (%lu / %lu)\n")

    metal_use_texture(metal, texture);

    float useTexCoordLeft = 0.0f;
    float useTexCoordTop = 0.0f;
    float useTexCoordRight = 1.0f;
    float useTexCoordBottom = 1.0f;

    float drawWidth = width;
    float drawHeight = height;

    float tcWidth = tcRight - tcLeft;
    float tcHeight = tcBottom - tcTop;
    if (tcWidth > 1.5f || tcHeight > 1.5f) {
        if (tcWidth > 1.5f) {
            drawWidth = width / tcWidth;
        }
        if (tcHeight > 1.5f) {
            drawHeight = height / tcHeight;
        }
    } else {
        useTexCoordLeft = tcLeft;
        useTexCoordTop = tcTop;
        useTexCoordRight = tcRight;
        useTexCoordBottom = tcBottom;
    }

    float layerIdx = 0.0f;
    if (handle && handle->isArray && handle->arraySize > 1) {
        float tcLeft_floor = floorf(tcLeft);
        bool looksLikeLayerIndex = (fabsf(tcLeft - tcLeft_floor) < 0.01f) &&
                                   (tcTop == 0.0f && tcRight == 0.0f && tcBottom == 0.0f);
        if (looksLikeLayerIndex && tcLeft >= 0.0f && tcLeft < (float)handle->arraySize) {
            layerIdx = floorf(tcLeft);
            if (layerIdx >= (float)handle->arraySize) {
                printf("WARNING: Layer index %d exceeds arraySize %d, clamping to %d\n",
                       (int)layerIdx, handle->arraySize, handle->arraySize - 1);
                layerIdx = (float)(handle->arraySize - 1);
            }

            useTexCoordLeft = 0.0f;
            useTexCoordTop = 0.0f;
            useTexCoordRight = 1.0f;
            useTexCoordBottom = 1.0f;
        }
    }

    float x0 = metal_ndc_x(left);
    float y0 = metal_ndc_y(top);
    float x1 = metal_ndc_x(left + drawWidth);
    float y1 = metal_ndc_y(top + drawHeight);

    const QuadCorner corners[4] = {
        { x0, y0, useTexCoordLeft, useTexCoordTop },
        { x0, y1, useTexCoordLeft, useTexCoordBottom },
        { x1, y1, useTexCoordRight, useTexCoordBottom },
        { x1, y0, useTexCoordRight, useTexCoordTop },
    };
    metal_emit_quad(metal, corners, metal->drawColor, layerIdx);
}

static void metal_draw_quad(struct ImageHandle_s* handle,
                           float x1, float y1, float x2, float y2,
                           float x3, float y3, float x4, float y4,
                           float s1, float t1, float s2, float t2,
                           float s3, float t3, float s4, float t4) {
    if (!g_ctx || !g_ctx->renderer) return;

    MetalContext* metal = (MetalContext*)g_ctx->renderer->backend_data;
    if (!metal || !metal->renderEncoder) return;

    id<MTLTexture> texture = metal->dummyWhiteTexture;
    if (handle && handle->texture) {
        texture = (__bridge id<MTLTexture>)handle->texture;
    }

    METAL_RETURN_IF_FULL(metal, "ERROR: Quad vertex buffer overflow (%lu / %lu)\n")

    metal_use_texture(metal, texture);

    const QuadCorner corners[4] = {
        { metal_ndc_x(x1), metal_ndc_y(y1), s1, t1 },
        { metal_ndc_x(x2), metal_ndc_y(y2), s2, t2 },
        { metal_ndc_x(x3), metal_ndc_y(y3), s3, t3 },
        { metal_ndc_x(x4), metal_ndc_y(y4), s4, t4 },
    };
    metal_emit_quad(metal, corners, metal->drawColor, 0.0f);
}

/* ===== Renderer Creation ===== */

SGRenderer* sg_create_metal_renderer(void) {
    SGRenderer* renderer = (SGRenderer*)calloc(1, sizeof(SGRenderer));
    if (!renderer) return NULL;

    renderer->init = metal_init;
    renderer->shutdown = metal_shutdown;
    renderer->begin_frame = metal_begin_frame;
    renderer->end_frame = metal_end_frame;
    renderer->present = metal_present;
    renderer->set_clear_color = metal_set_clear_color;
    renderer->set_draw_color = metal_set_draw_color;
    renderer->set_viewport = metal_set_viewport;
    /* clip_rect functions exist but SGRenderer vtable has no slots for them.
       SetClipRect/ResetClipRect in sg_state.cpp use set_viewport instead. */
    renderer->create_texture = metal_create_texture;
    renderer->create_compressed_texture = metal_create_compressed_texture;
    renderer->create_compressed_texture_array = metal_create_compressed_texture_array;
    renderer->destroy_texture = metal_destroy_texture;
    renderer->update_texture = metal_update_texture;
    renderer->draw_glyph = metal_draw_glyph;
    renderer->draw_image = metal_draw_image;
    renderer->draw_quad = metal_draw_quad;

    return renderer;
}
