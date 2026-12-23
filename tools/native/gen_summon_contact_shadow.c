/*
 * Generate the original, text-free Summon Gate contact-shadow mask.
 *
 * This dependency-free C11 tool writes a top-origin RGBA PNG using a small
 * zlib stream of stored DEFLATE blocks. The runtime draws it behind the
 * transparent 3D viewport, then Godot applies a final low-opacity modulation.
 *
 * Build/run from the repository root:
 *   cc -std=c11 -O2 -Wall -Wextra -Werror -pedantic \
 *      tools/native/gen_summon_contact_shadow.c -lm -o /tmp/gen-summon-shadow
 *   /tmp/gen-summon-shadow
 */
#include <math.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define SHADOW_WIDTH 512u
#define SHADOW_HEIGHT 256u
#define DEFAULT_OUTPUT "assets/production/fx/summon-contact-shadow.png"
#define PNG_BLOCK_MAX 65535u

static void write_be32(FILE *file, uint32_t value) {
    const uint8_t bytes[4] = {
        (uint8_t)((value >> 24u) & 0xffu),
        (uint8_t)((value >> 16u) & 0xffu),
        (uint8_t)((value >> 8u) & 0xffu),
        (uint8_t)(value & 0xffu),
    };
    if (fwrite(bytes, sizeof(bytes), 1u, file) != 1u) {
        perror("write PNG integer");
        exit(EXIT_FAILURE);
    }
}

static uint32_t crc32_bytes(const uint8_t *bytes, size_t length) {
    uint32_t crc = 0xffffffffu;
    for (size_t i = 0; i < length; ++i) {
        crc ^= bytes[i];
        for (unsigned int bit = 0; bit < 8u; ++bit) {
            const uint32_t mask = (uint32_t)-(int32_t)(crc & 1u);
            crc = (crc >> 1u) ^ (0xedb88320u & mask);
        }
    }
    return crc ^ 0xffffffffu;
}

static uint32_t adler32_bytes(const uint8_t *bytes, size_t length) {
    uint32_t a = 1u;
    uint32_t b = 0u;
    for (size_t i = 0; i < length; ++i) {
        a = (a + bytes[i]) % 65521u;
        b = (b + a) % 65521u;
    }
    return (b << 16u) | a;
}

static int write_chunk(FILE *file, const char type[4],
                       const uint8_t *payload, uint32_t length) {
    write_be32(file, length);
    if (fwrite(type, 4u, 1u, file) != 1u) {
        perror("write PNG chunk type");
        return EXIT_FAILURE;
    }
    if (length > 0u && fwrite(payload, length, 1u, file) != 1u) {
        perror("write PNG chunk payload");
        return EXIT_FAILURE;
    }

    uint8_t *crc_input = (uint8_t *)malloc((size_t)length + 4u);
    if (crc_input == NULL) {
        fprintf(stderr, "Could not allocate PNG CRC buffer\n");
        return EXIT_FAILURE;
    }
    memcpy(crc_input, type, 4u);
    if (length > 0u) {
        memcpy(crc_input + 4u, payload, length);
    }
    write_be32(file, crc32_bytes(crc_input, (size_t)length + 4u));
    free(crc_input);
    return EXIT_SUCCESS;
}

static void emit_pixel(uint8_t *pixel, float dx, float dy) {
    const float distance_squared = dx * dx + 1.55f * dy * dy;
    const float soft_umbra = 0.205f * expf(-4.4f * distance_squared);
    const float contact_core = 0.105f * expf(-20.0f * distance_squared);
    float alpha = soft_umbra + contact_core;
    if (alpha > 0.31f) {
        alpha = 0.31f;
    }
    pixel[0] = 13u; /* R: cool charcoal, not absolute black. */
    pixel[1] = 17u; /* G. */
    pixel[2] = 19u; /* B. */
    pixel[3] = (uint8_t)lroundf(alpha * 255.0f);
}

static uint8_t *make_scanlines(size_t *output_length) {
    const size_t stride = 1u + (size_t)SHADOW_WIDTH * 4u;
    const size_t length = stride * (size_t)SHADOW_HEIGHT;
    uint8_t *scanlines = (uint8_t *)malloc(length);
    if (scanlines == NULL) {
        fprintf(stderr, "Could not allocate contact-shadow scanlines\n");
        return NULL;
    }

    for (unsigned int y = 0; y < SHADOW_HEIGHT; ++y) {
        uint8_t *row = scanlines + (size_t)y * stride;
        row[0] = 0u; /* PNG filter: None. */
        const float dy = (2.0f * ((float)y + 0.5f) / (float)SHADOW_HEIGHT) - 1.0f;
        for (unsigned int x = 0; x < SHADOW_WIDTH; ++x) {
            const float dx = (2.0f * ((float)x + 0.5f) / (float)SHADOW_WIDTH) - 1.0f;
            emit_pixel(row + 1u + (size_t)x * 4u, dx, dy);
        }
    }
    *output_length = length;
    return scanlines;
}

static uint8_t *make_zlib_stored_stream(const uint8_t *input, size_t input_length,
                                        size_t *output_length) {
    const size_t block_count = (input_length + PNG_BLOCK_MAX - 1u) / PNG_BLOCK_MAX;
    const size_t length = 2u + input_length + block_count * 5u + 4u;
    uint8_t *stream = (uint8_t *)malloc(length);
    if (stream == NULL) {
        fprintf(stderr, "Could not allocate PNG zlib stream\n");
        return NULL;
    }

    size_t offset = 0u;
    stream[offset++] = 0x78u; /* zlib: DEFLATE, 32 KiB window. */
    stream[offset++] = 0x01u; /* Fastest/no-compression profile. */
    size_t input_offset = 0u;
    while (input_offset < input_length) {
        const size_t remaining = input_length - input_offset;
        const uint16_t block_length = (uint16_t)(remaining > PNG_BLOCK_MAX
                ? PNG_BLOCK_MAX : remaining);
        const uint16_t inverse_length = (uint16_t)~block_length;
        const int is_final = input_offset + block_length == input_length;
        stream[offset++] = (uint8_t)(is_final ? 0x01u : 0x00u);
        stream[offset++] = (uint8_t)(block_length & 0xffu);
        stream[offset++] = (uint8_t)((block_length >> 8u) & 0xffu);
        stream[offset++] = (uint8_t)(inverse_length & 0xffu);
        stream[offset++] = (uint8_t)((inverse_length >> 8u) & 0xffu);
        memcpy(stream + offset, input + input_offset, block_length);
        offset += block_length;
        input_offset += block_length;
    }

    const uint32_t adler = adler32_bytes(input, input_length);
    stream[offset++] = (uint8_t)((adler >> 24u) & 0xffu);
    stream[offset++] = (uint8_t)((adler >> 16u) & 0xffu);
    stream[offset++] = (uint8_t)((adler >> 8u) & 0xffu);
    stream[offset++] = (uint8_t)(adler & 0xffu);
    *output_length = offset;
    return stream;
}

static int write_png(const char *path) {
    size_t scanline_length = 0u;
    uint8_t *scanlines = make_scanlines(&scanline_length);
    if (scanlines == NULL) {
        return EXIT_FAILURE;
    }
    size_t zlib_length = 0u;
    uint8_t *zlib_stream = make_zlib_stored_stream(scanlines, scanline_length, &zlib_length);
    free(scanlines);
    if (zlib_stream == NULL) {
        return EXIT_FAILURE;
    }

    FILE *file = fopen(path, "wb");
    if (file == NULL) {
        perror(path);
        free(zlib_stream);
        return EXIT_FAILURE;
    }
    static const uint8_t signature[8] = {137u, 80u, 78u, 71u, 13u, 10u, 26u, 10u};
    if (fwrite(signature, sizeof(signature), 1u, file) != 1u) {
        perror("write PNG signature");
        fclose(file);
        free(zlib_stream);
        return EXIT_FAILURE;
    }

    uint8_t ihdr[13] = {0};
    ihdr[0] = (uint8_t)((SHADOW_WIDTH >> 24u) & 0xffu);
    ihdr[1] = (uint8_t)((SHADOW_WIDTH >> 16u) & 0xffu);
    ihdr[2] = (uint8_t)((SHADOW_WIDTH >> 8u) & 0xffu);
    ihdr[3] = (uint8_t)(SHADOW_WIDTH & 0xffu);
    ihdr[4] = (uint8_t)((SHADOW_HEIGHT >> 24u) & 0xffu);
    ihdr[5] = (uint8_t)((SHADOW_HEIGHT >> 16u) & 0xffu);
    ihdr[6] = (uint8_t)((SHADOW_HEIGHT >> 8u) & 0xffu);
    ihdr[7] = (uint8_t)(SHADOW_HEIGHT & 0xffu);
    ihdr[8] = 8u; /* Bit depth. */
    ihdr[9] = 6u; /* Truecolor with alpha (RGBA). */

    int result = write_chunk(file, "IHDR", ihdr, (uint32_t)sizeof(ihdr));
    if (result == EXIT_SUCCESS) {
        result = write_chunk(file, "IDAT", zlib_stream, (uint32_t)zlib_length);
    }
    if (result == EXIT_SUCCESS) {
        result = write_chunk(file, "IEND", NULL, 0u);
    }
    free(zlib_stream);
    if (fclose(file) != 0) {
        perror("close PNG");
        return EXIT_FAILURE;
    }
    return result;
}

int main(int argc, char **argv) {
    if (argc > 2) {
        fprintf(stderr, "Usage: %s [output.png]\n", argv[0]);
        return EXIT_FAILURE;
    }
    const char *output = argc == 2 ? argv[1] : DEFAULT_OUTPUT;
    if (write_png(output) != EXIT_SUCCESS) {
        return EXIT_FAILURE;
    }
    printf("Wrote %s (%ux%u RGBA, procedural contact shadow)\n",
           output, SHADOW_WIDTH, SHADOW_HEIGHT);
    return EXIT_SUCCESS;
}
