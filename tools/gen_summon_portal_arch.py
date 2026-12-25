#!/usr/bin/env python3
"""Repair and regenerate transforms in the archived Summon portal arch GLB.

This legacy 3D asset is retained for provenance; the current game does not
load it. The original mesh payload is retained, but each arch component receives its
intended node transform. The previous export placed all 17 pieces at the
origin, collapsing the pillars, voussoirs, keystone, and inner ring into one
blocky stack. Run from the repository root:

    python3 tools/gen_summon_portal_arch.py
"""

import json
import math
import struct
from pathlib import Path

ASSET = Path(__file__).resolve().parents[1] / "assets/production/models/summon-portal-arch.glb"


def _z_rotation(degrees: float) -> list[float]:
    half_angle = math.radians(degrees) * 0.5
    return [0.0, 0.0, math.sin(half_angle), math.cos(half_angle)]


def _arch_transforms() -> dict[str, dict[str, list[float]]]:
    transforms: dict[str, dict[str, list[float]]] = {
        "Plinth": {"translation": [0.0, 0.17, 0.0]},
        "PillarBaseL": {"translation": [-1.30, 0.55, 0.0]},
        "PillarShaftL": {
            "translation": [-1.30, 1.25, 0.0],
            "scale": [1.0, 0.58, 1.0],
        },
        "PillarCapL": {"translation": [-1.30, 1.80, 0.0]},
        "PillarBaseR": {"translation": [1.30, 0.55, 0.0]},
        "PillarShaftR": {
            "translation": [1.30, 1.25, 0.0],
            "scale": [1.0, 0.58, 1.0],
        },
        "PillarCapR": {"translation": [1.30, 1.80, 0.0]},
        "Keystone": {"translation": [0.0, 3.05, 0.0]},
        # This torus sits just behind the vortex face, centered on its aperture.
        "InnerRing": {"translation": [0.0, 1.62, 0.34]},
    }

    # Eight stone voussoirs form the upper semicircle. The central ninth piece
    # is the named Keystone mesh. Local X is the long axis of each block, so
    # rotate it to follow the tangent of the arch.
    voussoir_names = [
        "Voussoir00",
        "Voussoir01",
        "Voussoir02",
        "Voussoir03",
        "Voussoir05",
        "Voussoir06",
        "Voussoir07",
        "Voussoir08",
    ]
    angles = [180.0, 157.5, 135.0, 112.5, 67.5, 45.0, 22.5, 0.0]
    center_y = 1.74
    radius = 1.30
    for name, angle_degrees in zip(voussoir_names, angles):
        angle = math.radians(angle_degrees)
        transforms[name] = {
            "translation": [
                radius * math.cos(angle),
                center_y + radius * math.sin(angle),
                0.0,
            ],
            "rotation": _z_rotation(angle_degrees + 90.0),
        }
    return transforms


def _read_glb(data: bytes) -> tuple[dict, bytes]:
    if len(data) < 20:
        raise ValueError("GLB is truncated")
    magic, version, total_length = struct.unpack_from("<4sII", data, 0)
    if magic != b"glTF" or version != 2 or total_length != len(data):
        raise ValueError("Expected a complete GLB 2.0 file")

    offset = 12
    document = None
    binary_chunk = b""
    while offset < len(data):
        chunk_length, chunk_type = struct.unpack_from("<I4s", data, offset)
        offset += 8
        chunk = data[offset : offset + chunk_length]
        offset += chunk_length
        if chunk_type == b"JSON":
            document = json.loads(chunk.decode("utf-8"))
        elif chunk_type == b"BIN\x00":
            binary_chunk = chunk
    if document is None:
        raise ValueError("GLB has no JSON chunk")
    return document, binary_chunk


def _write_glb(document: dict, binary_chunk: bytes) -> bytes:
    json_chunk = json.dumps(document, separators=(",", ":"), ensure_ascii=False).encode("utf-8")
    json_chunk += b" " * ((-len(json_chunk)) % 4)
    binary_chunk += b"\x00" * ((-len(binary_chunk)) % 4)
    total_length = 12 + 8 + len(json_chunk) + 8 + len(binary_chunk)
    return b"".join(
        (
            struct.pack("<4sII", b"glTF", 2, total_length),
            struct.pack("<I4s", len(json_chunk), b"JSON"),
            json_chunk,
            struct.pack("<I4s", len(binary_chunk), b"BIN\x00"),
            binary_chunk,
        )
    )


def main() -> None:
    original = ASSET.read_bytes()
    document, binary_chunk = _read_glb(original)
    transforms = _arch_transforms()
    nodes_by_name = {str(node.get("name", "")): node for node in document.get("nodes", [])}
    missing = sorted(set(transforms) - nodes_by_name.keys())
    if missing:
        raise ValueError(f"Expected arch nodes are missing: {', '.join(missing)}")

    for name, transform in transforms.items():
        node = nodes_by_name[name]
        node.pop("matrix", None)
        for key in ("translation", "rotation", "scale"):
            node.pop(key, None)
        node.update(transform)

    ASSET.write_bytes(_write_glb(document, binary_chunk))
    print(f"Updated {ASSET.relative_to(Path(__file__).resolve().parents[1])}: {len(transforms)} positioned parts")


if __name__ == "__main__":
    main()
