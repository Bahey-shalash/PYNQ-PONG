/*
 * sprite_converter.c
 * PNG to VHDL sprite converter backend
 * Compiles as a shared library for Python ctypes
 */

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>
#include <math.h>

#define STB_IMAGE_IMPLEMENTATION
#define STB_IMAGE_RESIZE_IMPLEMENTATION

/* Minimal stb_image implementation inline */
/* For production, use the actual stb_image.h header */

typedef struct {
    uint8_t r, g, b, a;
} RGBA;

typedef struct {
    int width;
    int height;
    RGBA *pixels;
} Image;

typedef struct {
    uint8_t r, g, b;
    int count;
} ColorEntry;

#define MAX_COLORS 256
#define MAX_PALETTE_ENTRIES 256

/* Global buffers for inter-process communication */
static char vhdl_output[1024 * 1024];  /* 1MB buffer for VHDL output */
static uint8_t preview_buffer[1024 * 1024 * 4];  /* RGBA preview buffer */
static int preview_width = 0;
static int preview_height = 0;

/* Color distance calculation (simple Euclidean) */
static int color_distance(uint8_t r1, uint8_t g1, uint8_t b1,
                          uint8_t r2, uint8_t g2, uint8_t b2) {
    int dr = (int)r1 - (int)r2;
    int dg = (int)g1 - (int)g2;
    int db = (int)b1 - (int)b2;
    return dr*dr + dg*dg + db*db;
}

/* Quantize 8-bit color to 4-bit (0-15) */
static uint8_t quantize_4bit(uint8_t val) {
    return (val >> 4) & 0x0F;
}

/* Find or add color to palette, returns index */
static int find_or_add_color(ColorEntry *palette, int *palette_size,
                             uint8_t r, uint8_t g, uint8_t b, int max_colors) {
    /* Quantize to 4-bit */
    uint8_t qr = quantize_4bit(r);
    uint8_t qg = quantize_4bit(g);
    uint8_t qb = quantize_4bit(b);
    
    /* Search existing palette */
    for (int i = 0; i < *palette_size; i++) {
        if (palette[i].r == qr && palette[i].g == qg && palette[i].b == qb) {
            palette[i].count++;
            return i;
        }
    }
    
    /* Add new color if space available */
    if (*palette_size < max_colors) {
        int idx = *palette_size;
        palette[idx].r = qr;
        palette[idx].g = qg;
        palette[idx].b = qb;
        palette[idx].count = 1;
        (*palette_size)++;
        return idx;
    }
    
    /* Find closest color in palette */
    int best_idx = 0;
    int best_dist = color_distance(qr * 17, qg * 17, qb * 17,
                                   palette[0].r * 17, palette[0].g * 17, palette[0].b * 17);
    for (int i = 1; i < *palette_size; i++) {
        int dist = color_distance(qr * 17, qg * 17, qb * 17,
                                  palette[i].r * 17, palette[i].g * 17, palette[i].b * 17);
        if (dist < best_dist) {
            best_dist = dist;
            best_idx = i;
        }
    }
    return best_idx;
}

/* Read PPM file (simple format, easily generated from PNG via Python) */
static Image* read_ppm(const char *filename) {
    FILE *f = fopen(filename, "rb");
    if (!f) return NULL;
    
    char magic[3];
    if (fscanf(f, "%2s", magic) != 1 || strcmp(magic, "P6") != 0) {
        fclose(f);
        return NULL;
    }
    
    int width, height, maxval;
    
    /* Skip comments */
    int c;
    while ((c = fgetc(f)) != EOF) {
        if (c == '#') {
            while ((c = fgetc(f)) != EOF && c != '\n');
        } else if (c > ' ') {
            ungetc(c, f);
            break;
        }
    }
    
    if (fscanf(f, "%d %d %d", &width, &height, &maxval) != 3) {
        fclose(f);
        return NULL;
    }
    fgetc(f);  /* Skip single whitespace */
    
    Image *img = malloc(sizeof(Image));
    img->width = width;
    img->height = height;
    img->pixels = malloc(width * height * sizeof(RGBA));
    
    for (int i = 0; i < width * height; i++) {
        img->pixels[i].r = fgetc(f);
        img->pixels[i].g = fgetc(f);
        img->pixels[i].b = fgetc(f);
        img->pixels[i].a = 255;
    }
    
    fclose(f);
    return img;
}

/* Read raw RGBA data from file */
static Image* read_raw_rgba(const char *filename, int width, int height) {
    FILE *f = fopen(filename, "rb");
    if (!f) return NULL;
    
    Image *img = malloc(sizeof(Image));
    img->width = width;
    img->height = height;
    img->pixels = malloc(width * height * sizeof(RGBA));
    
    fread(img->pixels, sizeof(RGBA), width * height, f);
    fclose(f);
    return img;
}

static void free_image(Image *img) {
    if (img) {
        free(img->pixels);
        free(img);
    }
}

/* Resize image using nearest neighbor (simple) */
static Image* resize_image(Image *src, int new_width, int new_height) {
    Image *dst = malloc(sizeof(Image));
    dst->width = new_width;
    dst->height = new_height;
    dst->pixels = malloc(new_width * new_height * sizeof(RGBA));
    
    for (int y = 0; y < new_height; y++) {
        for (int x = 0; x < new_width; x++) {
            int src_x = x * src->width / new_width;
            int src_y = y * src->height / new_height;
            dst->pixels[y * new_width + x] = src->pixels[src_y * src->width + src_x];
        }
    }
    return dst;
}

/* Generate VHDL sprite code */
__attribute__((visibility("default")))
const char* generate_vhdl_sprite(const char *raw_file, int img_width, int img_height,
                                  int sprite_width, int sprite_height,
                                  const char *entity_name, int max_colors,
                                  int transparency_threshold) {
    Image *img = read_raw_rgba(raw_file, img_width, img_height);
    if (!img) {
        strcpy(vhdl_output, "-- Error: Could not read image file\n");
        return vhdl_output;
    }
    
    /* Resize if needed */
    Image *sprite = img;
    if (img->width != sprite_width || img->height != sprite_height) {
        sprite = resize_image(img, sprite_width, sprite_height);
        free_image(img);
    }
    
    /* Build palette */
    ColorEntry palette[MAX_COLORS];
    int palette_size = 0;
    
    /* Index 0 is always transparent */
    palette[0].r = 0;
    palette[0].g = 0;
    palette[0].b = 0;
    palette[0].count = 0;
    palette_size = 1;
    
    /* First pass: collect colors */
    int *indices = malloc(sprite_width * sprite_height * sizeof(int));
    
    for (int y = 0; y < sprite_height; y++) {
        for (int x = 0; x < sprite_width; x++) {
            int idx = y * sprite_width + x;
            RGBA p = sprite->pixels[idx];
            
            if (p.a < transparency_threshold) {
                indices[idx] = 0;  /* Transparent */
            } else {
                indices[idx] = find_or_add_color(palette, &palette_size,
                                                  p.r, p.g, p.b, max_colors);
            }
        }
    }
    
    /* Generate VHDL */
    char *out = vhdl_output;
    int remaining = sizeof(vhdl_output);
    int written;
    
    written = snprintf(out, remaining,
        "--=============================================================================\n"
        "-- @file %s.vhdl\n"
        "--=============================================================================\n"
        "-- Auto-generated sprite: %dx%d pixels, %d colors\n"
        "--=============================================================================\n\n"
        "LIBRARY ieee;\n"
        "USE ieee.std_logic_1164.ALL;\n"
        "USE ieee.numeric_std.ALL;\n\n"
        "ENTITY %s IS\n"
        "    GENERIC (\n"
        "        COORD_BW : NATURAL := 10;\n"
        "        COLOR_BW : NATURAL := 4\n"
        "    );\n"
        "    PORT (\n"
        "        XCoordxDI  : IN unsigned(COORD_BW - 1 DOWNTO 0);\n"
        "        YCoordxDI  : IN unsigned(COORD_BW - 1 DOWNTO 0);\n"
        "        SpriteXxDI : IN unsigned(COORD_BW - 1 DOWNTO 0);\n"
        "        SpriteYxDI : IN unsigned(COORD_BW - 1 DOWNTO 0);\n"
        "        BGRedxSI   : IN STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);\n"
        "        BGGreenxSI : IN STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);\n"
        "        BGBluexSI  : IN STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);\n"
        "        RedxSO     : OUT STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);\n"
        "        GreenxSO   : OUT STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0);\n"
        "        BluexSO    : OUT STD_LOGIC_VECTOR(COLOR_BW - 1 DOWNTO 0)\n"
        "    );\n"
        "END ENTITY %s;\n\n"
        "ARCHITECTURE rtl OF %s IS\n\n",
        entity_name, sprite_width, sprite_height, palette_size,
        entity_name, entity_name, entity_name);
    out += written; remaining -= written;
    
    /* ROM type definitions */
    written = snprintf(out, remaining,
        "    ---------------------------------------------------------------------------\n"
        "    -- %dx%d sprite ROM\n"
        "    -- 0 = transparent, 1-%d = palette colors\n"
        "    ---------------------------------------------------------------------------\n"
        "    TYPE sprite_row_t IS ARRAY (0 TO %d) OF INTEGER RANGE 0 TO %d;\n"
        "    TYPE sprite_rom_t IS ARRAY (0 TO %d) OF sprite_row_t;\n\n"
        "    CONSTANT SPRITE_ROM : sprite_rom_t := (\n",
        sprite_width, sprite_height, palette_size - 1,
        sprite_width - 1, palette_size - 1, sprite_height - 1);
    out += written; remaining -= written;
    
    /* ROM data */
    for (int y = 0; y < sprite_height; y++) {
        written = snprintf(out, remaining, "        (");
        out += written; remaining -= written;
        
        for (int x = 0; x < sprite_width; x++) {
            written = snprintf(out, remaining, "%d%s",
                              indices[y * sprite_width + x],
                              (x < sprite_width - 1) ? ", " : "");
            out += written; remaining -= written;
        }
        
        written = snprintf(out, remaining, ")%s\n",
                          (y < sprite_height - 1) ? "," : "");
        out += written; remaining -= written;
    }
    
    written = snprintf(out, remaining,
        "    );\n\n"
        "    CONSTANT SPRITE_SIZE : NATURAL := %d;\n\n",
        (sprite_width > sprite_height) ? sprite_width : sprite_height);
    out += written; remaining -= written;
    
    /* Signals */
    written = snprintf(out, remaining,
        "    SIGNAL SprXxD : unsigned(COORD_BW - 1 DOWNTO 0);\n"
        "    SIGNAL SprYxD : unsigned(COORD_BW - 1 DOWNTO 0);\n"
        "    SIGNAL PixelValuexD : INTEGER RANGE 0 TO %d;\n\n"
        "BEGIN\n\n"
        "    SprXxD <= XCoordxDI - SpriteXxDI;\n"
        "    SprYxD <= YCoordxDI - SpriteYxDI;\n\n"
        "    PixelValuexD <= SPRITE_ROM(to_integer(SprYxD))(to_integer(SprXxD));\n\n"
        "    p_sprite : PROCESS (ALL)\n"
        "    BEGIN\n"
        "        RedxSO <= BGRedxSI;\n"
        "        GreenxSO <= BGGreenxSI;\n"
        "        BluexSO <= BGBluexSI;\n\n"
        "        IF (XCoordxDI >= SpriteXxDI AND\n"
        "            XCoordxDI < SpriteXxDI + to_unsigned(%d, COORD_BW) AND\n"
        "            YCoordxDI >= SpriteYxDI AND\n"
        "            YCoordxDI < SpriteYxDI + to_unsigned(%d, COORD_BW)) THEN\n\n"
        "            CASE PixelValuexD IS\n",
        palette_size - 1, sprite_width, sprite_height);
    out += written; remaining -= written;
    
    /* Palette cases */
    for (int i = 1; i < palette_size; i++) {
        written = snprintf(out, remaining,
            "                WHEN %d =>\n"
            "                    RedxSO   <= \"%d%d%d%d\";\n"
            "                    GreenxSO <= \"%d%d%d%d\";\n"
            "                    BluexSO  <= \"%d%d%d%d\";\n\n",
            i,
            (palette[i].r >> 3) & 1, (palette[i].r >> 2) & 1,
            (palette[i].r >> 1) & 1, palette[i].r & 1,
            (palette[i].g >> 3) & 1, (palette[i].g >> 2) & 1,
            (palette[i].g >> 1) & 1, palette[i].g & 1,
            (palette[i].b >> 3) & 1, (palette[i].b >> 2) & 1,
            (palette[i].b >> 1) & 1, palette[i].b & 1);
        out += written; remaining -= written;
    }
    
    written = snprintf(out, remaining,
        "                WHEN OTHERS =>\n"
        "                    NULL;\n"
        "            END CASE;\n"
        "        END IF;\n"
        "    END PROCESS;\n\n"
        "END ARCHITECTURE rtl;\n");
    out += written; remaining -= written;
    
    free(indices);
    free_image(sprite);
    
    return vhdl_output;
}

/* Parse VHDL sprite and generate preview */
__attribute__((visibility("default")))
int parse_vhdl_preview(const char *vhdl_code, uint8_t *rgba_out,
                       int *out_width, int *out_height, int max_size) {
    /* Simple parser for VHDL sprite ROM */
    const char *p = vhdl_code;
    
    /* Find sprite dimensions from CONSTANT declarations */
    int width = 0, height = 0;
    
    /* Look for sprite_row_t array size */
    const char *row_decl = strstr(p, "sprite_row_t IS ARRAY (0 TO ");
    if (row_decl) {
        row_decl += strlen("sprite_row_t IS ARRAY (0 TO ");
        width = atoi(row_decl) + 1;
    }
    
    const char *rom_decl = strstr(p, "sprite_rom_t IS ARRAY (0 TO ");
    if (rom_decl) {
        rom_decl += strlen("sprite_rom_t IS ARRAY (0 TO ");
        height = atoi(rom_decl) + 1;
    }
    
    /* Fallback: try to find dimensions from potato_row_t */
    if (width == 0) {
        const char *potato_row = strstr(p, "potato_row_t IS ARRAY (0 TO ");
        if (potato_row) {
            potato_row += strlen("potato_row_t IS ARRAY (0 TO ");
            width = atoi(potato_row) + 1;
        }
    }
    if (height == 0) {
        const char *potato_rom = strstr(p, "potato_rom_t IS ARRAY (0 TO ");
        if (potato_rom) {
            potato_rom += strlen("potato_rom_t IS ARRAY (0 TO ");
            height = atoi(potato_rom) + 1;
        }
    }
    
    if (width == 0 || height == 0 || width > max_size || height > max_size) {
        *out_width = 0;
        *out_height = 0;
        return -1;
    }
    
    *out_width = width;
    *out_height = height;
    
    /* Parse palette from WHEN clauses */
    uint8_t palette[MAX_COLORS][3];
    int palette_count = 1;  /* 0 = transparent */
    palette[0][0] = 0; palette[0][1] = 0; palette[0][2] = 0;
    
    const char *when_ptr = p;
    while ((when_ptr = strstr(when_ptr, "WHEN ")) != NULL) {
        when_ptr += 5;
        if (*when_ptr >= '0' && *when_ptr <= '9') {
            int idx = atoi(when_ptr);
            if (idx > 0 && idx < MAX_COLORS) {
                /* Find RedxSO line */
                const char *red = strstr(when_ptr, "RedxSO");
                if (red) {
                    const char *quote = strchr(red, '"');
                    if (quote) {
                        quote++;
                        int val = 0;
                        for (int i = 0; i < 4 && quote[i]; i++) {
                            val = (val << 1) | (quote[i] == '1' ? 1 : 0);
                        }
                        palette[idx][0] = val * 17;  /* Scale 4-bit to 8-bit */
                    }
                }
                const char *green = strstr(when_ptr, "GreenxSO");
                if (green) {
                    const char *quote = strchr(green, '"');
                    if (quote) {
                        quote++;
                        int val = 0;
                        for (int i = 0; i < 4 && quote[i]; i++) {
                            val = (val << 1) | (quote[i] == '1' ? 1 : 0);
                        }
                        palette[idx][1] = val * 17;
                    }
                }
                const char *blue = strstr(when_ptr, "BluexSO");
                if (blue) {
                    const char *quote = strchr(blue, '"');
                    if (quote) {
                        quote++;
                        int val = 0;
                        for (int i = 0; i < 4 && quote[i]; i++) {
                            val = (val << 1) | (quote[i] == '1' ? 1 : 0);
                        }
                        palette[idx][2] = val * 17;
                    }
                }
                if (idx >= palette_count) palette_count = idx + 1;
            }
        }
    }
    
    /* Parse ROM data */
    const char *rom_start = strstr(p, "CONSTANT SPRITE_ROM");
    if (!rom_start) rom_start = strstr(p, "CONSTANT POTATO_ROM");
    if (!rom_start) {
        return -2;
    }
    
    rom_start = strchr(rom_start, '(');
    if (!rom_start) return -3;
    
    int y = 0;
    while (y < height && rom_start) {
        rom_start = strchr(rom_start, '(');
        if (!rom_start) break;
        rom_start++;
        
        for (int x = 0; x < width && *rom_start; x++) {
            /* Skip whitespace */
            while (*rom_start == ' ' || *rom_start == '\n' || *rom_start == '\r' || *rom_start == '\t')
                rom_start++;
            
            int idx = 0;
            while (*rom_start >= '0' && *rom_start <= '9') {
                idx = idx * 10 + (*rom_start - '0');
                rom_start++;
            }
            
            /* Skip comma/whitespace */
            while (*rom_start == ',' || *rom_start == ' ' || *rom_start == '\n' || 
                   *rom_start == '\r' || *rom_start == '\t')
                rom_start++;
            
            /* Write pixel */
            int pixel_idx = (y * width + x) * 4;
            if (idx == 0) {
                rgba_out[pixel_idx + 0] = 0;
                rgba_out[pixel_idx + 1] = 0;
                rgba_out[pixel_idx + 2] = 0;
                rgba_out[pixel_idx + 3] = 0;  /* Transparent */
            } else if (idx < palette_count) {
                rgba_out[pixel_idx + 0] = palette[idx][0];
                rgba_out[pixel_idx + 1] = palette[idx][1];
                rgba_out[pixel_idx + 2] = palette[idx][2];
                rgba_out[pixel_idx + 3] = 255;
            } else {
                rgba_out[pixel_idx + 0] = 255;
                rgba_out[pixel_idx + 1] = 0;
                rgba_out[pixel_idx + 2] = 255;
                rgba_out[pixel_idx + 3] = 255;
            }
        }
        
        /* Find closing paren, then next row */
        rom_start = strchr(rom_start, ')');
        if (rom_start) rom_start++;
        y++;
    }
    
    return 0;
}

/* Get VHDL output buffer */
__attribute__((visibility("default")))
const char* get_vhdl_buffer(void) {
    return vhdl_output;
}

/* Get preview buffer */
__attribute__((visibility("default")))
uint8_t* get_preview_buffer(void) {
    return preview_buffer;
}

/* Main for testing */
#ifdef TEST_MAIN
int main(int argc, char **argv) {
    if (argc < 2) {
        printf("Usage: %s <raw_rgba_file> <width> <height> [sprite_w] [sprite_h]\n", argv[0]);
        return 1;
    }
    
    int w = atoi(argv[2]);
    int h = atoi(argv[3]);
    int sw = (argc > 4) ? atoi(argv[4]) : 32;
    int sh = (argc > 5) ? atoi(argv[5]) : 32;
    
    const char *vhdl = generate_vhdl_sprite(argv[1], w, h, sw, sh, "test_sprite", 16, 128);
    printf("%s", vhdl);
    
    return 0;
}
#endif
