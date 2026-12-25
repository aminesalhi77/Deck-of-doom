#!/usr/bin/env python3
"""Pass-7 binary glTF generator for the results chest and archived portal core.

The summon-core GLB is historical and is not loaded by the current 2D Summon
presentation. The results chest remains a separate live 3D asset. All geometry
is original and uses no reference assets. Run from repo root:

    python3 tools/gen_glb_models.py

Outputs:
  assets/production/models/summon-core.glb  — archived emissive portal orb + ring
  assets/production/models/doom-chest.glb   — navy chest with glowing gold bands
"""
import json
import math
import os
import struct

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def _cross(a, b):
    return (a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0])


def _norm(a):
    l = math.sqrt(a[0] ** 2 + a[1] ** 2 + a[2] ** 2) or 1.0
    return (a[0] / l, a[1] / l, a[2] / l)


def uv_sphere(radius=0.5, segments=24, rings=16):
    pos, nrm, idx = [], [], []
    for r in range(rings + 1):
        phi = math.pi * r / rings
        for s in range(segments + 1):
            theta = 2.0 * math.pi * s / segments
            x = math.sin(phi) * math.cos(theta)
            y = math.cos(phi)
            z = math.sin(phi) * math.sin(theta)
            pos.append((x * radius, y * radius, z * radius))
            nrm.append((x, y, z))
    for r in range(rings):
        for s in range(segments):
            a = r * (segments + 1) + s
            b = a + segments + 1
            idx.extend((a, b, a + 1, a + 1, b, b + 1))
    return pos, nrm, idx


def box(sx, sy, sz):
    """Axis-aligned box centred at origin with per-face normals."""
    hx, hy, hz = sx / 2.0, sy / 2.0, sz / 2.0
    faces = [
        ((0, 0, 1), [(-hx, -hy, hz), (hx, -hy, hz), (hx, hy, hz), (-hx, hy, hz)]),
        ((0, 0, -1), [(hx, -hy, -hz), (-hx, -hy, -hz), (-hx, hy, -hz), (hx, hy, -hz)]),
        ((1, 0, 0), [(hx, -hy, hz), (hx, -hy, -hz), (hx, hy, -hz), (hx, hy, hz)]),
        ((-1, 0, 0), [(-hx, -hy, -hz), (-hx, -hy, hz), (-hx, hy, hz), (-hx, hy, -hz)]),
        ((0, 1, 0), [(-hx, hy, hz), (hx, hy, hz), (hx, hy, -hz), (-hx, hy, -hz)]),
        ((0, -1, 0), [(-hx, -hy, -hz), (hx, -hy, -hz), (hx, -hy, hz), (-hx, -hy, hz)]),
    ]
    pos, nrm, idx = [], [], []
    for normal, verts in faces:
        base = len(pos)
        for v in verts:
            pos.append(v)
            nrm.append(normal)
        idx.extend((base, base + 1, base + 2, base, base + 2, base + 3))
    return pos, nrm, idx


def torus(major=0.7, minor=0.07, segments=32, tube=12):
    pos, nrm, idx = [], [], []
    for i in range(segments):
        u = 2.0 * math.pi * i / segments
        cu, su = math.cos(u), math.sin(u)
        for j in range(tube):
            v = 2.0 * math.pi * j / tube
            cv, sv = math.cos(v), math.sin(v)
            x = (major + minor * cv) * cu
            y = minor * sv
            z = (major + minor * cv) * su
            pos.append((x, y, z))
            nrm.append((cv * cu, sv, cv * su))
    for i in range(segments):
        for j in range(tube):
            a = i * tube + j
            b = ((i + 1) % segments) * tube + j
            c = ((i + 1) % segments) * tube + (j + 1) % tube
            d = i * tube + (j + 1) % tube
            idx.extend((a, b, c, a, c, d))
    return pos, nrm, idx


def euler_xyz(rx, ry, rz):
    cx, sx = math.cos(rx / 2), math.sin(rx / 2)
    cy, sy = math.cos(ry / 2), math.sin(ry / 2)
    cz, sz = math.cos(rz / 2), math.sin(rz / 2)
    # XYZ order.
    qw = cx * cy * cz + sx * sy * sz
    qx = sx * cy * cz - cx * sy * sz
    qy = cx * sy * cz + sx * cy * sz
    qz = cx * cy * sz - sx * sy * cz
    return [qx, qy, qz, qw]


class GLB:
    def __init__(self):
        self.json = {
            "asset": {"version": "2.0", "generator": "deck-of-doom gen_glb_models"},
            "scene": 0,
            "scenes": [{"nodes": []}],
            "nodes": [],
            "meshes": [],
            "materials": [],
            "accessors": [],
            "bufferViews": [],
            "buffers": [{"byteLength": 0}],
        }
        self.blob = bytearray()

    def material(self, name, base, metallic=0.1, roughness=0.7, emissive=None):
        mat = {
            "name": name,
            "pbrMetallicRoughness": {
                "baseColorFactor": list(base) + [1.0],
                "metallicFactor": metallic,
                "roughnessFactor": roughness,
            },
        }
        if emissive is not None:
            mat["emissiveFactor"] = list(emissive)
        self.json["materials"].append(mat)
        return len(self.json["materials"]) - 1

    def _pad4(self, n):
        return (4 - n % 4) % 4

    def mesh(self, name, geom, mat_index):
        pos, nrm, idx = geom
        # Pack positions, normals, indices into the shared blob.
        def append_view(data, fmt):
            raw = b"".join(struct.pack(fmt, *v) if isinstance(v, tuple) else struct.pack(fmt, v)
                           for v in data)
            pad = self._pad4(len(self.blob))
            self.blob.extend(b"\x00" * pad)
            offset = len(self.blob)
            self.blob.extend(raw)
            return offset, len(raw)

        pos_off, pos_len = append_view(pos, "<3f")
        nrm_off, nrm_len = append_view(nrm, "<3f")
        idx_off, idx_len = append_view(idx, "<H")
        base = len(self.json["bufferViews"])
        for off, length, target in ((pos_off, pos_len, 34962), (nrm_off, nrm_len, 34962),
                                    (idx_off, idx_len, 34963)):
            self.json["bufferViews"].append({"buffer": 0, "byteOffset": off,
                                             "byteLength": length, "target": target})
        xs = [p[0] for p in pos]
        ys = [p[1] for p in pos]
        zs = [p[2] for p in pos]
        acc_base = len(self.json["accessors"])
        self.json["accessors"].append({
            "bufferView": base, "componentType": 5126, "count": len(pos),
            "type": "VEC3", "min": [min(xs), min(ys), min(zs)],
            "max": [max(xs), max(ys), max(zs)],
        })
        self.json["accessors"].append({
            "bufferView": base + 1, "componentType": 5126, "count": len(nrm),
            "type": "VEC3",
        })
        self.json["accessors"].append({
            "bufferView": base + 2, "componentType": 5123, "count": len(idx),
            "type": "SCALAR",
        })
        self.json["meshes"].append({
            "name": name,
            "primitives": [{
                "attributes": {"POSITION": acc_base, "NORMAL": acc_base + 1},
                "indices": acc_base + 2,
                "material": mat_index,
            }],
        })
        return len(self.json["meshes"]) - 1

    def node(self, name, mesh_index=None, translation=None, rotation=None, scale=None,
             children=None):
        n = {"name": name}
        if mesh_index is not None:
            n["mesh"] = mesh_index
        if translation:
            n["translation"] = list(translation)
        if rotation:
            n["rotation"] = rotation
        if scale:
            n["scale"] = list(scale)
        if children:
            n["children"] = children
        self.json["nodes"].append(n)
        return len(self.json["nodes"]) - 1

    def write(self, path):
        pad = self._pad4(len(self.blob))
        self.blob.extend(b"\x00" * pad)
        self.json["buffers"][0]["byteLength"] = len(self.blob)
        json_bytes = json.dumps(self.json, separators=(",", ":")).encode("utf-8")
        json_pad = self._pad4(len(json_bytes))
        json_bytes += b" " * json_pad
        bin_bytes = bytes(self.blob)
        total = 12 + 8 + len(json_bytes) + 8 + len(bin_bytes)
        with open(path, "wb") as f:
            f.write(struct.pack("<III", 0x46546C67, 2, total))
            f.write(struct.pack("<II", len(json_bytes), 0x4E4F534A))
            f.write(json_bytes)
            f.write(struct.pack("<II", len(bin_bytes), 0x004E4942))
            f.write(bin_bytes)
        return total


def build_summon_core(out):
    g = GLB()
    core_mat = g.material("CoreGlow", (0.16, 0.55, 0.62), metallic=0.0, roughness=0.25,
                          emissive=(0.25, 0.85, 0.95))
    ring_mat = g.material("RingGold", (0.85, 0.72, 0.47), metallic=0.85, roughness=0.3,
                          emissive=(0.45, 0.32, 0.10))
    inner_mat = g.material("InnerSpark", (0.95, 0.9, 0.75), metallic=0.0, roughness=0.4,
                           emissive=(1.0, 0.85, 0.5))
    sphere = g.mesh("CoreSphere", uv_sphere(0.5, 28, 18), core_mat)
    ring = g.mesh("HaloRing", torus(0.72, 0.055, 40, 10), ring_mat)
    spark = g.mesh("InnerSparkMesh", uv_sphere(0.18, 16, 10), inner_mat)
    ring2 = g.mesh("HaloRing2", torus(0.60, 0.04, 36, 8), ring_mat)
    n_ring = g.node("HaloRing", ring, rotation=euler_xyz(math.pi / 2, 0, 0.4))
    n_ring2 = g.node("HaloRing2", ring2, rotation=euler_xyz(math.pi / 2.4, 0.5, 0))
    n_spark = g.node("InnerSpark", spark, translation=(0, 0, 0))
    n_core = g.node("Core", sphere, children=[n_spark])
    root = g.node("SummonCore", children=[n_core, n_ring, n_ring2])
    g.json["scenes"][0]["nodes"] = [root]
    size = g.write(out)
    print("wrote %s (%d bytes)" % (out, size))


def build_doom_chest(out):
    g = GLB()
    wood = g.material("ChestWood", (0.13, 0.20, 0.24), metallic=0.05, roughness=0.85)
    gold = g.material("ChestGold", (0.85, 0.72, 0.47), metallic=0.9, roughness=0.28,
                      emissive=(0.38, 0.27, 0.09))
    inner = g.material("ChestInner", (0.98, 0.85, 0.55), metallic=0.0, roughness=0.5,
                       emissive=(1.0, 0.8, 0.4))
    body = g.mesh("Body", box(1.2, 0.6, 0.7), wood)
    lid = g.mesh("Lid", box(1.2, 0.34, 0.7), wood)
    band_v = g.mesh("BandV", box(0.16, 0.98, 0.74), gold)
    band_top = g.mesh("BandTop", box(1.26, 0.1, 0.76), gold)
    lock = g.mesh("Lock", box(0.2, 0.22, 0.08), gold)
    glow = g.mesh("InnerGlow", box(1.0, 0.06, 0.5), inner)
    n_body = g.node("Body", body, translation=(0, 0.3, 0))
    n_lid = g.node("Lid", lid, translation=(0, 0.78, -0.28),
                   rotation=euler_xyz(-0.5, 0, 0))
    n_band = g.node("Band", band_v, translation=(0, 0.45, 0))
    n_top = g.node("TopTrim", band_top, translation=(0, 0.62, 0))
    n_lock = g.node("Lock", lock, translation=(0, 0.5, 0.37))
    n_glow = g.node("InnerGlow", glow, translation=(0, 0.6, 0))
    root = g.node("DoomChest", children=[n_body, n_lid, n_band, n_top, n_lock, n_glow])
    g.json["scenes"][0]["nodes"] = [root]
    size = g.write(out)
    print("wrote %s (%d bytes)" % (out, size))


def validate(path):
    with open(path, "rb") as f:
        data = f.read()
    magic, version, length = struct.unpack("<III", data[:12])
    assert magic == 0x46546C67 and version == 2 and length == len(data), "GLB header mismatch"
    json_len, json_type = struct.unpack("<II", data[12:20])
    assert json_type == 0x4E4F534A, "JSON chunk missing"
    doc = json.loads(data[20:20 + json_len].decode("utf-8"))
    assert doc["asset"]["version"] == "2.0"
    assert len(doc["meshes"]) >= 1 and len(doc["nodes"]) >= 1
    print("validated %s: %d meshes, %d nodes, %d materials"
          % (os.path.basename(path), len(doc["meshes"]), len(doc["nodes"]),
             len(doc["materials"])))


def main():
    models = os.path.join(ROOT, "assets", "production", "models")
    os.makedirs(models, exist_ok=True)
    core = os.path.join(models, "summon-core.glb")
    chest = os.path.join(models, "doom-chest.glb")
    build_summon_core(core)
    build_doom_chest(chest)
    validate(core)
    validate(chest)
    print("GLB_MODELS_OK")


if __name__ == "__main__":
    main()
