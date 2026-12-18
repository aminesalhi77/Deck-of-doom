// fx_noise_gen.cpp — deterministic multi-octave value-noise PNG writer.
//
// Generates shaders/fx-dissolve-noise.png, the threshold texture used by the
// card-dissolve canvas shader (GAME_RULES section 37). Pure C++17 with a
// minimal stored-deflate PNG encoder: no external libraries, byte-stable
// output across runs (FNV-1a seeded lattice, fixed octaves).
//
// Build & run (see tools/native/Makefile):
//   make -C tools/native && ./tools/native/fx_noise_gen shaders/fx-dissolve-noise.png

#include <cstdint>
#include <cstdio>
#include <cstring>
#include <string>
#include <vector>

namespace {

constexpr int kSize = 256;
constexpr int kOctaves = 4;

// --- FNV-1a hash -----------------------------------------------------------
uint32_t Hash(uint32_t x, uint32_t y, uint32_t seed) {
    uint32_t h = 2166136261u ^ seed;
    auto mix = [&h](uint32_t v) {
        h ^= v & 0xFFu;
        h *= 16777619u;
        h ^= (v >> 8) & 0xFFu;
        h *= 16777619u;
        h ^= (v >> 16) & 0xFFu;
        h *= 16777619u;
        h ^= (v >> 24) & 0xFFu;
        h *= 16777619u;
    };
    mix(x);
    mix(y);
    mix(0x9E3779B9u);
    return h;
}

float Lattice(uint32_t x, uint32_t y, uint32_t seed) {
    return static_cast<float>(Hash(x, y, seed) & 0xFFFFFFu) / 16777215.0f;
}

float Smooth(float t) { return t * t * (3.0f - 2.0f * t); }

float ValueNoise(float fx, float fy, uint32_t seed) {
    const uint32_t x0 = static_cast<uint32_t>(static_cast<int>(fx));
    const uint32_t y0 = static_cast<uint32_t>(static_cast<int>(fy));
    const float tx = Smooth(fx - static_cast<float>(x0));
    const float ty = Smooth(fy - static_cast<float>(y0));
    const float v00 = Lattice(x0, y0, seed);
    const float v10 = Lattice(x0 + 1, y0, seed);
    const float v01 = Lattice(x0, y0 + 1, seed);
    const float v11 = Lattice(x0 + 1, y0 + 1, seed);
    const float top = v00 + (v10 - v00) * tx;
    const float bot = v01 + (v11 - v01) * tx;
    return top + (bot - top) * ty;
}

float Fbm(float x, float y, uint32_t seed) {
    float sum = 0.0f;
    float amp = 0.55f;
    float freq = 1.0f;
    float norm = 0.0f;
    for (int o = 0; o < kOctaves; ++o) {
        sum += amp * ValueNoise(x * freq, y * freq, seed + static_cast<uint32_t>(o) * 1013u);
        norm += amp;
        amp *= 0.52f;
        freq *= 2.13f;
    }
    return sum / norm;
}

// --- CRC32 (PNG polynomial) ------------------------------------------------
uint32_t Crc32(const uint8_t* data, size_t len) {
    static uint32_t table[256];
    static bool ready = false;
    if (!ready) {
        for (uint32_t i = 0; i < 256; ++i) {
            uint32_t c = i;
            for (int k = 0; k < 8; ++k) {
                c = (c & 1u) ? (0xEDB88320u ^ (c >> 1)) : (c >> 1);
            }
            table[i] = c;
        }
        ready = true;
    }
    uint32_t crc = 0xFFFFFFFFu;
    for (size_t i = 0; i < len; ++i) {
        crc = table[(crc ^ data[i]) & 0xFFu] ^ (crc >> 8);
    }
    return crc ^ 0xFFFFFFFFu;
}

void PutU32BE(std::vector<uint8_t>& out, uint32_t v) {
    out.push_back(static_cast<uint8_t>(v >> 24));
    out.push_back(static_cast<uint8_t>(v >> 16));
    out.push_back(static_cast<uint8_t>(v >> 8));
    out.push_back(static_cast<uint8_t>(v));
}

void AppendChunk(std::vector<uint8_t>& png, const char type[5],
                 const std::vector<uint8_t>& payload) {
    PutU32BE(png, static_cast<uint32_t>(payload.size()));
    const size_t type_pos = png.size();
    png.insert(png.end(), type, type + 4);
    png.insert(png.end(), payload.begin(), payload.end());
    const uint32_t crc = Crc32(png.data() + type_pos, 4 + payload.size());
    PutU32BE(png, crc);
}

uint32_t Adler32(const std::vector<uint8_t>& data) {
    uint32_t a = 1, b = 0;
    for (uint8_t byte : data) {
        a = (a + byte) % 65521u;
        b = (b + a) % 65521u;
    }
    return (b << 16) | a;
}

// zlib stream built from stored (uncompressed) deflate blocks — simple,
// deterministic, and fine for a 256x256 texture.
std::vector<uint8_t> ZlibStore(const std::vector<uint8_t>& raw) {
    std::vector<uint8_t> out;
    out.push_back(0x78);
    out.push_back(0x01);
    size_t pos = 0;
    while (pos < raw.size()) {
        const size_t take = raw.size() - pos > 65535 ? 65535 : raw.size() - pos;
        const bool final_block = pos + take >= raw.size();
        out.push_back(final_block ? 0x01 : 0x00);
        out.push_back(static_cast<uint8_t>(take & 0xFFu));
        out.push_back(static_cast<uint8_t>((take >> 8) & 0xFFu));
        const uint16_t nlen = static_cast<uint16_t>(~static_cast<uint16_t>(take));
        out.push_back(static_cast<uint8_t>(nlen & 0xFFu));
        out.push_back(static_cast<uint8_t>((nlen >> 8) & 0xFFu));
        out.insert(out.end(), raw.begin() + static_cast<long>(pos),
                   raw.begin() + static_cast<long>(pos + take));
        pos += take;
    }
    PutU32BE(out, Adler32(raw));
    return out;
}

bool WriteNoisePng(const std::string& path) {
    // Raw scanlines: filter byte 0 + one luminance byte per pixel.
    std::vector<uint8_t> raw;
    raw.reserve(static_cast<size_t>(kSize) * (kSize + 1));
    for (int y = 0; y < kSize; ++y) {
        raw.push_back(0);
        for (int x = 0; x < kSize; ++x) {
            // Wrap the lattice so the texture tiles seamlessly in the shader.
            const float nx = static_cast<float>(x) * (6.0f / kSize);
            const float ny = static_cast<float>(y) * (6.0f / kSize);
            const float v = Fbm(nx, ny, 0xD00Du);
            // Two-tap wrap blend for seam continuity along x and y.
            const float vx = Fbm(nx - 6.0f, ny, 0xD00Du);
            const float vy = Fbm(nx, ny - 6.0f, 0xD00Du);
            const float vxy = Fbm(nx - 6.0f, ny - 6.0f, 0xD00Du);
            const float wx = static_cast<float>(x) / kSize;
            const float wy = static_cast<float>(y) / kSize;
            const float top = v * (1 - wx) + vx * wx;
            const float bot = vy * (1 - wx) + vxy * wx;
            const float blended = top * (1 - wy) + bot * wy;
            const int q = static_cast<int>(blended * 255.0f + 0.5f);
            raw.push_back(static_cast<uint8_t>(q < 0 ? 0 : (q > 255 ? 255 : q)));
        }
    }

    std::vector<uint8_t> png;
    const uint8_t signature[8] = {0x89, 'P', 'N', 'G', '\r', '\n', 0x1A, '\n'};
    png.insert(png.end(), signature, signature + 8);

    std::vector<uint8_t> ihdr;
    PutU32BE(ihdr, static_cast<uint32_t>(kSize));
    PutU32BE(ihdr, static_cast<uint32_t>(kSize));
    ihdr.push_back(8);  // bit depth
    ihdr.push_back(0);  // colour type: greyscale
    ihdr.push_back(0);  // compression
    ihdr.push_back(0);  // filter
    ihdr.push_back(0);  // interlace
    AppendChunk(png, "IHDR", ihdr);
    AppendChunk(png, "IDAT", ZlibStore(raw));
    AppendChunk(png, "IEND", {});

    FILE* f = std::fopen(path.c_str(), "wb");
    if (f == nullptr) {
        std::fprintf(stderr, "fx_noise_gen: cannot open %s\n", path.c_str());
        return false;
    }
    const size_t written = std::fwrite(png.data(), 1, png.size(), f);
    std::fclose(f);
    if (written != png.size()) {
        std::fprintf(stderr, "fx_noise_gen: short write\n");
        return false;
    }
    std::printf("fx_noise_gen: wrote %s (%zu bytes, %dx%d greyscale)\n",
                path.c_str(), png.size(), kSize, kSize);
    return true;
}

}  // namespace

int main(int argc, char** argv) {
    const std::string path = argc > 1 ? argv[1] : "shaders/fx-dissolve-noise.png";
    return WriteNoisePng(path) ? 0 : 1;
}
