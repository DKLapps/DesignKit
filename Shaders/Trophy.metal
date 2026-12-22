//
//  Trophy.metal
//  DesignKit
//
//  The live 3D medal and cup (9.11.3): the meshes of `TrophyModelGeometry` drawn by DesignKit's
//  own small renderer (`TrophyLiveRenderer`), lit exactly as the still pictures are
//  (`TrophyStillRenderer.shade`): the metal reflecting a studio picture blurred for its
//  roughness, Fresnel at grazing angles, the plinth a lacquer under a clear coat, the symbol a
//  decal of darker metal (the platinum cup: a glass orb lit from inside, its symbol glowing),
//  the medal's metal with a fine grain that turns with it,
//  then a filmic tone curve and sRGB. The output is premultiplied, on a
//  clear background.
//
//  Not compiled by the package: CI compiles it into the two .metallib files in
//  Sources/DesignComponents/Resources/Shaders (Shaders/build.sh).
//

#include <metal_stdlib>
using namespace metal;

/// Matches `TrophyLiveUniforms` in TrophyLiveRenderer.swift.
struct TrophyUniforms {
    float4x4 model;
    float4x4 projection;
    float4 metal;
    float4 struck;
    float4 lacquer;
    float exposure;
    int surface;      // 0 metal, 1 struck symbol, 2 lacquer, 3 glowing orb, 4 symbol glowing on it
    int hasSymbol;
    float grain;      // the medal's grain, 0 for polished metal
};

struct TrophyVertexOut {
    float4 position [[position]];
    float3 point;
    float3 normal;
    float2 uv;
    float3 local;     // the point in the model's own frame, for the grain
};

vertex TrophyVertexOut trophyVertex(
    uint id [[vertex_id]],
    const device float3 *positions [[buffer(0)]],
    const device float3 *normals [[buffer(1)]],
    const device float2 *uvs [[buffer(2)]],
    constant TrophyUniforms &u [[buffer(3)]]
) {
    TrophyVertexOut out;
    float4 point = u.model * float4(positions[id], 1.0);
    out.point = point.xyz;
    out.normal = (u.model * float4(normals[id], 0.0)).xyz;
    out.uv = uvs[id];
    out.local = positions[id];
    out.position = u.projection * point;
    return out;
}

/// A studio map (linear light, equirectangular) read along a direction, between its four
/// nearest pixels (a 32-bit float texture is not filtered by every GPU).
static float trophyStudio(texture2d<float, access::read> map, float3 direction) {
    float3 d = normalize(direction);
    float width = float(map.get_width());
    float height = float(map.get_height());
    float u = 0.5 + atan2(d.x, -d.z) / (2.0 * M_PI_F);
    float v = acos(clamp(d.y, -1.0, 1.0)) / M_PI_F;
    float x = u * width - 0.5;
    float y = clamp(v * height - 0.5, 0.0, height - 1.0);
    float x0 = floor(x);
    float y0 = floor(y);
    float fx = x - x0;
    float fy = y - y0;
    int w = int(width);
    int h = int(height);
    int ix0 = ((int(x0) % w) + w) % w;
    int ix1 = (ix0 + 1) % w;
    int iy0 = int(y0);
    int iy1 = min(iy0 + 1, h - 1);
    float a = map.read(uint2(ix0, iy0)).r;
    float b = map.read(uint2(ix1, iy0)).r;
    float c = map.read(uint2(ix0, iy1)).r;
    float e = map.read(uint2(ix1, iy1)).r;
    return mix(mix(a, b, fx), mix(c, e, fx), fy);
}

/// A whole number's hash, 0 up to 1: as `TrophyStillRenderer.hash`.
static float trophyHash(int3 c) {
    uint h = (as_type<uint>(c.x) * 73856093u) ^ (as_type<uint>(c.y) * 19349663u) ^ (as_type<uint>(c.z) * 83492791u);
    h = (h ^ (h >> 13)) * 1274126177u;
    h ^= h >> 16;
    return float(h & 0xFFFFFFu) / 16777216.0;
}

/// Smooth value noise, 0 up to 1, one cell per unit: as `TrophyStillRenderer.noise`.
static float trophyNoise(float3 p) {
    float3 cell = floor(p);
    float3 f = p - cell;
    f = f * f * (3.0 - 2.0 * f);
    int3 c = int3(cell);
    float x00 = mix(trophyHash(c), trophyHash(c + int3(1, 0, 0)), f.x);
    float x10 = mix(trophyHash(c + int3(0, 1, 0)), trophyHash(c + int3(1, 1, 0)), f.x);
    float x01 = mix(trophyHash(c + int3(0, 0, 1)), trophyHash(c + int3(1, 0, 1)), f.x);
    float x11 = mix(trophyHash(c + int3(0, 1, 1)), trophyHash(c + int3(1, 1, 1)), f.x);
    return mix(mix(x00, x10, f.y), mix(x01, x11, f.y), f.z);
}

/// ACES filmic curve (Narkowicz's fit), then sRGB: as `TrophyStillRenderer.display`.
static float3 trophyDisplay(float3 linear) {
    float3 x = max(linear, 0.0);
    float3 mapped = clamp((x * (2.51 * x + 0.03)) / (x * (2.43 * x + 0.59) + 0.14), 0.0, 1.0);
    float3 low = mapped * 12.92;
    float3 high = 1.055 * pow(mapped, 1.0 / 2.4) - 0.055;
    return select(high, low, mapped <= 0.0031308);
}

fragment float4 trophyFragment(
    TrophyVertexOut in [[stage_in]],
    constant TrophyUniforms &u [[buffer(0)]],
    texture2d<float, access::read> sharp [[texture(0)]],
    texture2d<float, access::read> glossy [[texture(1)]],
    texture2d<float, access::read> rough [[texture(2)]],
    texture2d<float, access::read> diffuse [[texture(3)]],
    texture2d<float> symbol [[texture(4)]]
) {
    float coverage = 1.0;
    if (u.surface == 1 || u.surface == 4) {
        if (u.hasSymbol == 0) {
            discard_fragment();
        }
        constexpr sampler linear(filter::linear, address::clamp_to_edge);
        coverage = symbol.sample(linear, float2(in.uv.x, 1.0 - in.uv.y)).r;
        if (coverage < 0.004) {
            discard_fragment();
        }
    }

    float3 view = normalize(-in.point);
    float3 n = normalize(in.normal);
    if (dot(n, view) < 0.0) {
        n = -n;
    }
    float cosine = max(dot(n, view), 0.0);
    float3 reflected = 2.0 * cosine * n - view;
    float fresnel = pow(1.0 - cosine, 5.0);

    float3 light;
    if (u.surface == 3) {
        // As `TrophyStillRenderer.shade(.glass)`: lit from inside, deep blue at the edge, bright
        // cyan in the middle, stars, a white rim, a faint gloss of the studio.
        float3 deep = float3(0.004, 0.03, 0.22);
        float3 core = float3(0.3, 0.72, 1.0);
        float nebula = 0.5 + 0.5 * sin(n.x * 7.0 + sin(n.y * 5.0) * 2.0) * sin(n.y * 6.0 + n.z * 4.0);
        float3 inner = (deep + (core - deep) * pow(cosine, 2.2)) * (0.75 + 0.5 * nebula);
        float3 cell = n * 26.0;
        float3 floored = floor(cell);
        float hash = fract(sin(dot(floored, float3(12.9898, 78.233, 37.719))) * 43758.5453);
        float3 offset = cell - floored - 0.5;
        float star = hash > 0.965 ? max(0.0, 1.0 - length(offset) * 4.0) : 0.0;
        float3 rim = float3(0.55, 0.85, 1.0) * (pow(1.0 - cosine, 4.0) * 3.0);
        float gloss = (0.04 + 0.96 * fresnel) * trophyStudio(sharp, reflected) * u.exposure * 0.35;
        light = inner * 0.85 + float3(star * 3.0 + gloss) + rim;
    } else if (u.surface == 4) {
        light = float3(0.85, 0.95, 1.0) * 3.0;
    } else if (u.surface == 2) {
        float3 base = u.lacquer.xyz * trophyStudio(diffuse, n) * u.exposure;
        float coat = (0.04 + 0.96 * fresnel) * trophyStudio(sharp, reflected) * u.exposure;
        light = base + coat;
    } else {
        float3 tint = u.surface == 0 ? u.metal.xyz : u.struck.xyz;
        float3 f = tint + (1.0 - tint) * fresnel;
        float level = u.surface == 0 ? trophyStudio(glossy, reflected) : trophyStudio(rough, reflected);
        if (u.surface == 0 && u.grain > 0.0) {
            // The medal's grain: 240 grains across it (TrophyStillRenderer.grainScale).
            level *= 1.0 + u.grain * (trophyNoise(in.local * 240.0) - 0.5) * 2.0;
        }
        light = f * level * u.exposure;
    }
    return float4(trophyDisplay(light) * coverage, coverage);
}
