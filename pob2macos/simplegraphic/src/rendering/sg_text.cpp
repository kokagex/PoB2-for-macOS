#include "sg_internal.h"
#include <ft2build.h>
#include FT_FREETYPE_H
#include <stdio.h>
#include <string.h>
#include <stdlib.h>
#include <math.h>

#define ATLAS_WIDTH 1024
#define ATLAS_HEIGHT 4096
#define HASH_TABLE_SIZE 256
#define MAX_GLYPHS_PER_ATLAS 2048
#define MIN_LOAD_SIZE 64
#define DRAW_SCALE_FACTOR 0.85f
#define FT_26_6_TO_PIXELS (1.0f / 64.0f)
#define FONT_NAME "VAR"
#define LATIN_FONT_PATH "runtime/fonts/LiberationSans-Regular.ttf"
#define CJK_FONT_PATH "/System/Library/Fonts/ヒラギノ角ゴシック W3.ttc"

typedef struct SGFontFaceEx {
    SGFontFace font;
    FT_Face fallback;
} SGFontFaceEx;

static uint32_t sg_utf8_decode(const char** text) {
    const unsigned char* s = (const unsigned char*)*text;
    uint32_t codepoint;
    int bytes;

    if (s[0] == 0) {
        return 0;
    } else if ((s[0] & 0x80) == 0) {
        codepoint = s[0];
        bytes = 1;
    } else if ((s[0] & 0xE0) == 0xC0) {
        codepoint = s[0] & 0x1F;
        bytes = 2;
    } else if ((s[0] & 0xF0) == 0xE0) {
        codepoint = s[0] & 0x0F;
        bytes = 3;
    } else if ((s[0] & 0xF8) == 0xF0) {
        codepoint = s[0] & 0x07;
        bytes = 4;
    } else {
        *text += 1;
        return 0xFFFD;
    }

    for (int i = 1; i < bytes; i++) {
        if (s[i] == 0) return 0;
        if ((s[i] & 0xC0) != 0x80) {
            *text += 1;
            return 0xFFFD;
        }
        codepoint = (codepoint << 6) | (s[i] & 0x3F);
    }

    *text += bytes;
    return codepoint;
}

/* ===== Escape Code Parser ===== */

static bool sg_parse_escape_code(const char** text, float* color) {
    const char* s = *text;

    if (*s != '^') return false;

    s++;  // Skip '^'

    if (*s >= '0' && *s <= '9') {
        // Color index (^0 to ^9)
        int idx = *s - '0';

        // Predefined colors (Path of Building standard colors)
        static const float colors[10][3] = {
            {0.0f, 0.0f, 0.0f},  // ^0 Black
            {1.0f, 0.0f, 0.0f},  // ^1 Red
            {0.0f, 1.0f, 0.0f},  // ^2 Green
            {0.0f, 0.0f, 1.0f},  // ^3 Blue
            {1.0f, 1.0f, 0.0f},  // ^4 Yellow
            {1.0f, 0.0f, 1.0f},  // ^5 Magenta
            {0.0f, 1.0f, 1.0f},  // ^6 Cyan
            {1.0f, 1.0f, 1.0f},  // ^7 White (default text)
            {0.75f, 0.75f, 0.75f},  // ^8 Light Gray
            {0.6f, 0.6f, 0.6f},  // ^9 Dark Gray
        };

        color[0] = colors[idx][0];
        color[1] = colors[idx][1];
        color[2] = colors[idx][2];

        *text += 2;
        return true;

    } else if (*s == 'x' && strlen(s) >= 7) {
        // Hex color (^xRRGGBB)
        char hex[7];
        memcpy(hex, s + 1, 6);
        hex[6] = '\0';

        unsigned int rgb = 0;
        if (sscanf(hex, "%06x", &rgb) == 1) {
            color[0] = ((rgb >> 16) & 0xFF) / 255.0f;
            color[1] = ((rgb >> 8) & 0xFF) / 255.0f;
            color[2] = (rgb & 0xFF) / 255.0f;

            *text += 8;
            return true;
        }
    }

    return false;
}

static unsigned char* sg_gray_to_rgba(const unsigned char* gray, size_t pixel_count) {
    unsigned char* rgba = (unsigned char*)calloc(pixel_count, 4);
    if (!rgba) return NULL;
    for (size_t i = 0; i < pixel_count; i++) {
        rgba[i * 4 + 0] = 0xFF;
        rgba[i * 4 + 1] = 0xFF;
        rgba[i * 4 + 2] = 0xFF;
        rgba[i * 4 + 3] = gray[i];
    }
    return rgba;
}

static SGGlyphAtlas* sg_create_glyph_atlas(SGContext* ctx) {
    if (!ctx || !ctx->renderer) return NULL;

    SGGlyphAtlas* atlas = (SGGlyphAtlas*)calloc(1, sizeof(SGGlyphAtlas));
    if (!atlas) return NULL;

    atlas->width = ATLAS_WIDTH;
    atlas->height = ATLAS_HEIGHT;

    atlas->buffer = (unsigned char*)calloc((size_t)ATLAS_WIDTH * ATLAS_HEIGHT, 1);
    if (!atlas->buffer) {
        free(atlas);
        return NULL;
    }

    if (ctx->renderer->create_texture) {
        unsigned char* rgba = sg_gray_to_rgba(atlas->buffer, (size_t)ATLAS_WIDTH * ATLAS_HEIGHT);
        if (!rgba) {
            free(atlas->buffer);
            free(atlas);
            return NULL;
        }
        atlas->texture = ctx->renderer->create_texture(ATLAS_WIDTH, ATLAS_HEIGHT, rgba);
        free(rgba);
        if (!atlas->texture) {
            free(atlas->buffer);
            free(atlas);
            return NULL;
        }
    }

    atlas->hash_size = HASH_TABLE_SIZE;
    atlas->hash_table = (SGGlyphCacheEntry**)calloc(HASH_TABLE_SIZE, sizeof(SGGlyphCacheEntry*));
    if (!atlas->hash_table) {
        if (ctx->renderer->destroy_texture && atlas->texture) {
            ctx->renderer->destroy_texture(atlas->texture);
        }
        free(atlas->buffer);
        free(atlas);
        return NULL;
    }

    return atlas;
}

static void sg_destroy_glyph_atlas(SGContext* ctx, SGGlyphAtlas* atlas) {
    if (!atlas) return;

    // Free all cache entries
    if (atlas->hash_table) {
        for (int i = 0; i < atlas->hash_size; i++) {
            SGGlyphCacheEntry* entry = atlas->hash_table[i];
            while (entry) {
                SGGlyphCacheEntry* next = entry->next;
                free(entry);
                entry = next;
            }
        }
        free(atlas->hash_table);
    }

    // Destroy texture
    if (ctx && ctx->renderer && ctx->renderer->destroy_texture && atlas->texture) {
        ctx->renderer->destroy_texture(atlas->texture);
    }

    free(atlas->buffer);
    free(atlas);
}

static uint32_t sg_hash_codepoint(uint32_t codepoint, int hash_size) {
    return codepoint % hash_size;
}

static SGGlyphCacheEntry* sg_find_glyph(SGGlyphAtlas* atlas, uint32_t codepoint) {
    if (!atlas || !atlas->hash_table) return NULL;

    uint32_t hash = sg_hash_codepoint(codepoint, atlas->hash_size);
    SGGlyphCacheEntry* entry = atlas->hash_table[hash];

    while (entry) {
        if (entry->codepoint == codepoint) {
            return entry;
        }
        entry = entry->next;
    }

    return NULL;
}

static FT_Face sg_select_face(FT_Face face, FT_Face fallback, uint32_t codepoint) {
    if (fallback && FT_Get_Char_Index(face, codepoint) == 0 &&
        FT_Get_Char_Index(fallback, codepoint) != 0) {
        return fallback;
    }
    return face;
}

static SGGlyphCacheEntry* sg_rasterize_glyph(SGContext* ctx, FT_Face face, uint32_t codepoint,
                                             SGGlyphAtlas* atlas, FT_Face fallback) {
    if (!ctx || !face || !atlas) return NULL;

    if (atlas->glyph_count >= MAX_GLYPHS_PER_ATLAS) {
        fputs("Glyph atlas full, cannot rasterize more glyphs\n", stderr);
        return NULL;
    }

    FT_Face source_face = sg_select_face(face, fallback, codepoint);
    if (FT_Load_Char(source_face, codepoint, FT_LOAD_RENDER)) {
        fprintf(stderr, "Failed to load glyph for codepoint U+%04X\n", codepoint);
        return NULL;
    }

    FT_GlyphSlot slot = source_face->glyph;
    FT_Bitmap* bitmap = &slot->bitmap;
    unsigned int glyph_width = bitmap->width;
    unsigned int glyph_rows = bitmap->rows;

    if (glyph_width > (unsigned int)atlas->width || glyph_rows > (unsigned int)atlas->height) {
        fprintf(stderr, "Glyph U+%04X is larger than the atlas\n", codepoint);
        return NULL;
    }

    if (atlas->current_x + glyph_width > (unsigned int)atlas->width) {
        atlas->current_x = 0;
        atlas->current_y += atlas->row_height;
        atlas->row_height = 0;
    }

    if (atlas->current_y + glyph_rows > (unsigned int)atlas->height) {
        fputs("Glyph atlas out of vertical space\n", stderr);
        return NULL;
    }

    for (unsigned int y = 0; y < glyph_rows; y++) {
        for (unsigned int x = 0; x < glyph_width; x++) {
            size_t atlas_x = atlas->current_x + x;
            size_t atlas_y = atlas->current_y + y;
            atlas->buffer[atlas_y * atlas->width + atlas_x] = bitmap->buffer[y * glyph_width + x];
        }
    }

    printf("RASTERIZE: codepoint=%c (U+%04X) size=%dx%d at atlas(%d,%d)\n",
           (codepoint >= 0x20 && codepoint < 0x7F) ? (int)codepoint : '?', codepoint,
           (int)glyph_width, (int)glyph_rows, atlas->current_x, atlas->current_y);

    if (ctx->renderer && ctx->renderer->update_texture && atlas->texture) {
        static int update_count = 0;
        unsigned char* rgba = sg_gray_to_rgba(atlas->buffer, (size_t)atlas->width * atlas->height);
        if (!rgba) return NULL;
        update_count++;
        printf("ATLAS-UPDATE: #%d frame=%u glyphs=%u codepoint=U+%04X size=%ux%u atlas(%d,%d)\n",
               update_count, (unsigned int)ctx->frame_number, (unsigned int)(atlas->glyph_count + 1),
               codepoint, glyph_width, glyph_rows, atlas->current_x, atlas->current_y);
        ctx->renderer->update_texture(atlas->texture, rgba);
        free(rgba);
    }

    SGGlyphCacheEntry* entry = (SGGlyphCacheEntry*)calloc(1, sizeof(SGGlyphCacheEntry));
    if (!entry) return NULL;

    entry->codepoint = codepoint;
    entry->advance_x = (int)(slot->advance.x >> 6);
    entry->bitmap_left = slot->bitmap_left;
    entry->bitmap_top = slot->bitmap_top;
    entry->width = (int)glyph_width;
    entry->height = (int)glyph_rows;

    entry->atlas_u0 = (float)atlas->current_x / atlas->width;
    entry->atlas_v0 = (float)atlas->current_y / atlas->height;
    entry->atlas_u1 = (float)(atlas->current_x + glyph_width) / atlas->width;
    entry->atlas_v1 = (float)(atlas->current_y + glyph_rows) / atlas->height;

    entry->last_used_frame = ctx->frame_number;

    uint32_t hash = sg_hash_codepoint(codepoint, atlas->hash_size);
    entry->next = atlas->hash_table[hash];
    atlas->hash_table[hash] = entry;

    atlas->current_x += glyph_width;
    if ((int)glyph_rows > atlas->row_height) {
        atlas->row_height = (int)glyph_rows;
    }
    atlas->glyph_count++;

    return entry;
}

static SGGlyphCacheEntry* sg_get_glyph(SGContext* ctx, FT_Face face, uint32_t codepoint,
                                       SGGlyphAtlas* atlas, FT_Face fallback) {
    SGGlyphCacheEntry* entry = sg_find_glyph(atlas, codepoint);
    if (entry) {
        entry->last_used_frame = ctx->frame_number;
        return entry;
    }

    return sg_rasterize_glyph(ctx, face, codepoint, atlas, fallback);
}

static SGFontFaceEx* sg_load_font(SGContext* ctx, int size) {
    if (!ctx || !ctx->freetype_library) return NULL;

    FT_Library ft_lib = (FT_Library)ctx->freetype_library;

    int cache_count = 0;
    for (SGFontFace* font = ctx->font_cache; font; font = font->next) {
        if (strcmp(font->name, FONT_NAME) == 0 && font->size == size) {
            return reinterpret_cast<SGFontFaceEx*>(font);
        }
        cache_count++;
    }

    printf("FONT-CACHE-MISS: name=%s size=%d frame=%u cache_count=%d\n",
           FONT_NAME, size, (unsigned int)ctx->frame_number, cache_count);

    FILE* test_file = fopen(LATIN_FONT_PATH, "r");
    if (!test_file) {
        fprintf(stderr, "Error: Font file not found: %s\n", LATIN_FONT_PATH);
        return NULL;
    }
    fclose(test_file);

    FT_Face ft_face;
    if (FT_New_Face(ft_lib, LATIN_FONT_PATH, 0, &ft_face)) {
        fprintf(stderr, "Error: FreeType failed to load font: %s\n", LATIN_FONT_PATH);
        return NULL;
    }

    printf("Successfully loaded font: %s (size: %d)\n", LATIN_FONT_PATH, size);

    if (FT_Set_Pixel_Sizes(ft_face, 0, size)) {
        fprintf(stderr, "Failed to set font size: %d\n", size);
        FT_Done_Face(ft_face);
        return NULL;
    }

    SGFontFaceEx* new_font = (SGFontFaceEx*)calloc(1, sizeof(SGFontFaceEx));
    if (!new_font) {
        FT_Done_Face(ft_face);
        return NULL;
    }

    new_font->font.ft_face = ft_face;
    new_font->font.size = size;
    strncpy(new_font->font.name, FONT_NAME, sizeof(new_font->font.name) - 1);

    if (FT_New_Face(ft_lib, CJK_FONT_PATH, 0, &new_font->fallback)) {
        new_font->fallback = NULL;
        fprintf(stderr, "Warning: CJK fallback font not found: %s\n", CJK_FONT_PATH);
    } else if (FT_Set_Pixel_Sizes(new_font->fallback, 0, size)) {
        FT_Done_Face(new_font->fallback);
        new_font->fallback = NULL;
        fputs("Warning: Failed to set CJK fallback font size\n", stderr);
    } else {
        printf("Loaded CJK fallback font: Hiragino Sans W3 (size: %d)\n", size);
    }

    new_font->font.atlas = sg_create_glyph_atlas(ctx);
    if (!new_font->font.atlas) {
        if (new_font->fallback) FT_Done_Face(new_font->fallback);
        FT_Done_Face(ft_face);
        free(new_font);
        return NULL;
    }

    new_font->font.next = ctx->font_cache;
    ctx->font_cache = &new_font->font;

    printf("Loaded font: %s at size %d\n", FONT_NAME, size);

    return new_font;
}

bool sg_text_init(SGContext* ctx) {
    if (!ctx) return false;

    FT_Library ft_lib;
    if (FT_Init_FreeType(&ft_lib)) {
        fprintf(stderr, "Failed to initialize FreeType\n");
        return false;
    }

    ctx->freetype_library = ft_lib;
    ctx->font_cache = NULL;
    ctx->frame_number = 0;

    printf("Text rendering initialized with FreeType\n");
    return true;
}

void sg_text_shutdown(SGContext* ctx) {
    if (!ctx) return;

    // Free all fonts and atlases
    SGFontFace* font = ctx->font_cache;
    while (font) {
        SGFontFace* next = font->next;

        if (font->atlas) {
            sg_destroy_glyph_atlas(ctx, font->atlas);
        }

        FT_Face fallback = reinterpret_cast<SGFontFaceEx*>(font)->fallback;
        if (fallback) {
            FT_Done_Face(fallback);
        }

        if (font->ft_face) {
            FT_Done_Face((FT_Face)font->ft_face);
        }

        free(font);
        font = next;
    }
    ctx->font_cache = NULL;

    // Shutdown FreeType
    if (ctx->freetype_library) {
        FT_Done_FreeType((FT_Library)ctx->freetype_library);
        ctx->freetype_library = NULL;
    }

    printf("Text rendering shutdown\n");
}

static bool sg_next_codepoint(const char** s, float* color, uint32_t* codepoint) {
    while (**s) {
        if (**s == '^' && sg_parse_escape_code(s, color)) continue;
        *codepoint = sg_utf8_decode(s);
        return *codepoint != 0;
    }
    return false;
}

static int sg_scaled(int value, float scale) {
    return (int)lroundf((float)value * scale);
}

static int sg_scaled_extent(int value, float scale) {
    int scaled = sg_scaled(value, scale);
    return (scaled == 0 && value > 0) ? 1 : scaled;
}

static int sg_load_size(int height) {
    return height > MIN_LOAD_SIZE ? height : MIN_LOAD_SIZE;
}

static SGGlyphCacheEntry* sg_glyph_for(SGFontFaceEx* font, uint32_t codepoint) {
    return sg_get_glyph(g_ctx, (FT_Face)font->font.ft_face, codepoint, font->font.atlas, font->fallback);
}

static float sg_measure_scale(FT_Face face, int size, int height) {
    float line_height = (float)(face->ascender - face->descender) * (float)size / (float)face->units_per_EM;
    return (float)height / line_height;
}

void DrawString(int left, int top, int align, int height,
                const char* font, const char* text) {
    (void)font;
    if (height <= 0 || !text || !g_ctx) return;

    g_ctx->frame_number++;

    int size = sg_load_size(height);
    SGFontFaceEx* font_face = sg_load_font(g_ctx, size);
    if (!font_face) {
        fputs("DrawString: Failed to load font\n", stderr);
        return;
    }

    FT_Face ft_face = (FT_Face)font_face->font.ft_face;
    float scale = ((float)height / (float)size) * DRAW_SCALE_FACTOR;
    int ascender = (int)lroundf((float)ft_face->size->metrics.ascender * FT_26_6_TO_PIXELS * scale);

    float color[4] = {g_ctx->draw_color[0], g_ctx->draw_color[1], g_ctx->draw_color[2], g_ctx->draw_color[3]};
    float scratch[4];
    uint32_t codepoint;

    int text_width = 0;
    const char* s = text;
    while (sg_next_codepoint(&s, scratch, &codepoint)) {
        SGGlyphCacheEntry* glyph = sg_glyph_for(font_face, codepoint);
        if (glyph) {
            text_width += sg_scaled(glyph->advance_x, scale);
        }
    }

    int x = left;
    if (align == 1) {
        x = left - text_width / 2;
    } else if (align == 2) {
        x = left - text_width;
    }

    int baseline = top + ascender;

    s = text;
    while (sg_next_codepoint(&s, color, &codepoint)) {
        SGGlyphCacheEntry* glyph = sg_glyph_for(font_face, codepoint);
        if (!glyph) continue;

        int draw_width = sg_scaled_extent(glyph->width, scale);
        int draw_height = sg_scaled_extent(glyph->height, scale);

        if (g_ctx->renderer && g_ctx->renderer->draw_glyph && draw_width > 0 && draw_height > 0) {
            g_ctx->renderer->draw_glyph(font_face->font.atlas->texture,
                                        x + sg_scaled(glyph->bitmap_left, scale),
                                        baseline - sg_scaled(glyph->bitmap_top, scale),
                                        draw_width, draw_height,
                                        glyph->atlas_u0, glyph->atlas_v0,
                                        glyph->atlas_u1, glyph->atlas_v1,
                                        color[0], color[1], color[2], color[3]);
        }

        x += sg_scaled(glyph->advance_x, scale);
    }
}

int DrawStringWidth(int height, const char* font, const char* text) {
    (void)font;
    if (height <= 0 || !text || !g_ctx) return 0;

    int size = sg_load_size(height);
    SGFontFaceEx* font_face = sg_load_font(g_ctx, size);
    if (!font_face) {
        return (int)strlen(text) * (height / 2);
    }

    float scale = sg_measure_scale((FT_Face)font_face->font.ft_face, size, height);
    float scratch[4];
    uint32_t codepoint;
    int width = 0;
    const char* s = text;

    while (sg_next_codepoint(&s, scratch, &codepoint)) {
        SGGlyphCacheEntry* glyph = sg_glyph_for(font_face, codepoint);
        if (glyph) {
            width += sg_scaled(glyph->advance_x, scale);
        }
    }

    return width;
}

int DrawStringCursorIndex(int height, const char* font, const char* text,
                          int cursorX, int cursorY) {
    (void)font;
    (void)cursorY;
    if (height <= 0 || !text || !g_ctx) return 0;

    int size = sg_load_size(height);
    SGFontFaceEx* font_face = sg_load_font(g_ctx, size);
    if (!font_face) {
        int char_width = height / 2;
        if (char_width < 1) char_width = 1;
        int index = cursorX / char_width;
        int text_len = (int)strlen(text);
        if (index < 0) index = 0;
        if (index > text_len) index = text_len;
        return index;
    }

    float scale = sg_measure_scale((FT_Face)font_face->font.ft_face, size, height);
    float scratch[4];
    uint32_t codepoint;
    int x = 0;
    int char_index = 0;
    const char* s = text;

    while (sg_next_codepoint(&s, scratch, &codepoint)) {
        SGGlyphCacheEntry* glyph = sg_glyph_for(font_face, codepoint);
        if (glyph) {
            int advance = sg_scaled(glyph->advance_x, scale);
            if (cursorX < x + advance / 2) {
                return char_index;
            }
            x += advance;
        }

        char_index++;
    }

    return char_index;
}

const char* StripEscapes(const char* text) {
    return text;
}
