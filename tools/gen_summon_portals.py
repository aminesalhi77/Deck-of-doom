#!/usr/bin/env python3
"""Regenerate the archived 3D Summon portal base GLBs.

These legacy models are retained for provenance only; the current game uses
2D rarity-mapped PNG portals and does not load these files. The models share a
camera/viewport-compatible opening but use distinct low-poly leaf, crystal,
arcane-sigil, and celestial-crown ornament.

Run from the repository root:
    python3 tools/gen_summon_portals.py
"""

from __future__ import annotations

import json
import math
from pathlib import Path

from gen_glb_models import GLB, box, euler_xyz, torus

ROOT = Path(__file__).resolve().parents[1]
OUT_DIR = ROOT / "assets/production/models/summon-portals"

PROFILES = {
    "verdant": {
        "stone": (0.18, 0.25, 0.19),
        "trim": (0.37, 0.48, 0.30),
        "ornament": (0.45, 0.56, 0.32),
        "accent": (0.28, 0.39, 0.24),
    },
    "azure": {
        "stone": (0.18, 0.25, 0.31),
        "trim": (0.36, 0.51, 0.62),
        "ornament": (0.55, 0.70, 0.78),
        "accent": (0.30, 0.45, 0.55),
    },
    "violet": {
        "stone": (0.24, 0.19, 0.30),
        "trim": (0.43, 0.32, 0.53),
        "ornament": (0.60, 0.46, 0.68),
        "accent": (0.36, 0.26, 0.46),
    },
    "rainbow": {
        "stone": (0.27, 0.23, 0.18),
        "trim": (0.62, 0.47, 0.25),
        "ornament": (0.78, 0.65, 0.40),
        "accent": (0.48, 0.36, 0.19),
    },
}


def _cross(a: tuple[float, float, float], b: tuple[float, float, float]) -> tuple[float, float, float]:
    return (
        a[1] * b[2] - a[2] * b[1],
        a[2] * b[0] - a[0] * b[2],
        a[0] * b[1] - a[1] * b[0],
    )


def _normalize(vector: tuple[float, float, float]) -> tuple[float, float, float]:
    length = math.sqrt(sum(component * component for component in vector)) or 1.0
    return tuple(component / length for component in vector)


def _triangulated_prism(points: list[tuple[float, float]], depth: float):
    """Extrude a simple 2D polygon along Z with face normals and no textures."""
    area = sum(
        points[index][0] * points[(index + 1) % len(points)][1]
        - points[(index + 1) % len(points)][0] * points[index][1]
        for index in range(len(points))
    )
    if area < 0.0:
        points = list(reversed(points))
    half_depth = depth * 0.5
    positions: list[tuple[float, float, float]] = []
    normals: list[tuple[float, float, float]] = []
    indices: list[int] = []

    def triangle(a, b, c):
        normal = _normalize(_cross(
            (b[0] - a[0], b[1] - a[1], b[2] - a[2]),
            (c[0] - a[0], c[1] - a[1], c[2] - a[2]),
        ))
        base = len(positions)
        positions.extend((a, b, c))
        normals.extend((normal, normal, normal))
        indices.extend((base, base + 1, base + 2))

    center_x = sum(point[0] for point in points) / len(points)
    center_y = sum(point[1] for point in points) / len(points)
    front_center = (center_x, center_y, half_depth)
    back_center = (center_x, center_y, -half_depth)
    for index, point in enumerate(points):
        next_point = points[(index + 1) % len(points)]
        front_a = (point[0], point[1], half_depth)
        front_b = (next_point[0], next_point[1], half_depth)
        back_a = (point[0], point[1], -half_depth)
        back_b = (next_point[0], next_point[1], -half_depth)
        triangle(front_center, front_a, front_b)
        triangle(back_center, back_b, back_a)
        triangle(back_a, back_b, front_b)
        triangle(back_a, front_b, front_a)
    return positions, normals, indices


def _leaf_mesh():
    return _triangulated_prism(
        [(0.0, -0.52), (0.24, -0.12), (0.16, 0.22), (0.0, 0.52), (-0.16, 0.22), (-0.24, -0.12)],
        0.045,
    )


def _crystal_mesh():
    return _triangulated_prism(
        [(0.0, -0.46), (0.16, -0.18), (0.13, 0.12), (0.0, 0.48), (-0.13, 0.12), (-0.16, -0.18)],
        0.12,
    )


def _star_mesh(points_count: int = 8):
    points: list[tuple[float, float]] = []
    for index in range(points_count * 2):
        angle = math.pi * 0.5 + math.pi * float(index) / float(points_count)
        radius = 0.34 if index % 2 == 0 else 0.15
        points.append((math.cos(angle) * radius, math.sin(angle) * radius))
    return _triangulated_prism(points, 0.075)


PORTAL_MARKERS = {
    "PillarShaftL", "PillarShaftR", "Keystone", "InnerRing",
    "LeafCrest", "CrystalCrown", "VioletCrest", "CelestialCrown",
}


def _add_mesh(g: GLB, children: list[int], name: str, geometry, material: int,
              translation=(0.0, 0.0, 0.0), rotation=None, scale=None) -> int:
    # Keep per-part geometry in the source generator, then bake its transform
    # and batch by material into four render meshes. This preserves the carved
    # detail while limiting each portal base to four opaque material draws.
    if not hasattr(g, "portal_parts"):
        g.portal_parts = []
    part_scale = tuple(scale) if scale is not None else (1.0, 1.0, 1.0)
    part_rotation = tuple(rotation) if rotation is not None else None
    part_translation = tuple(translation)
    g.portal_parts.append({
        "name": name,
        "geometry": geometry,
        "material": material,
        "translation": part_translation,
        "rotation": part_rotation,
        "scale": part_scale,
    })
    if name in PORTAL_MARKERS:
        marker_index = g.node(
            name,
            translation=part_translation,
            rotation=part_rotation,
            scale=part_scale,
        )
        children.append(marker_index)
        return marker_index
    return -1


def _rotate_vector(rotation, vector: tuple[float, float, float]) -> tuple[float, float, float]:
    if rotation is None:
        return vector
    qx, qy, qz, qw = rotation
    quaternion_vector = (qx, qy, qz)
    first_cross = _cross(quaternion_vector, vector)
    second_cross = _cross(quaternion_vector, first_cross)
    return tuple(vector[index] + 2.0 * (qw * first_cross[index] + second_cross[index])
                 for index in range(3))


def _add_merged_mesh_groups(g: GLB, children: list[int]) -> None:
    for material_index, material in enumerate(g.json["materials"]):
        positions: list[tuple[float, float, float]] = []
        normals: list[tuple[float, float, float]] = []
        indices: list[int] = []
        for part in g.portal_parts:
            if int(part["material"]) != material_index:
                continue
            local_positions, local_normals, local_indices = part["geometry"]
            sx, sy, sz = part["scale"]
            tx, ty, tz = part["translation"]
            base_index = len(positions)
            for vertex in local_positions:
                scaled = (vertex[0] * sx, vertex[1] * sy, vertex[2] * sz)
                rotated = _rotate_vector(part["rotation"], scaled)
                positions.append((rotated[0] + tx, rotated[1] + ty, rotated[2] + tz))
            for normal in local_normals:
                inverse_scaled = _normalize((normal[0] / sx, normal[1] / sy, normal[2] / sz))
                normals.append(_normalize(_rotate_vector(part["rotation"], inverse_scaled)))
            indices.extend(base_index + int(index) for index in local_indices)
        if not indices:
            continue
        mesh_index = g.mesh(
            "PortalBaseMesh_" + material["name"],
            (positions, normals, indices),
            material_index,
        )
        node_index = g.node("PortalBase_" + material["name"], mesh_index)
        children.append(node_index)


def _add_shared_arch(g: GLB, children: list[int], materials: dict[str, int]) -> None:
    stone = materials["stone"]
    trim = materials["trim"]
    ornament = materials["ornament"]
    _add_mesh(g, children, "PortalPlinth", box(3.60, 0.18, 0.60), stone, (0.0, 0.09, 0.0))
    for side, label in ((-1.0, "L"), (1.0, "R")):
        x = side * 1.28
        _add_mesh(g, children, "PillarBase" + label, box(0.72, 0.48, 0.62), trim, (x, 0.42, 0.0))
        _add_mesh(g, children, "PillarShaft" + label, box(0.46, 1.66, 0.50), stone, (x, 1.49, 0.0))
        _add_mesh(g, children, "PillarBand" + label, box(0.56, 0.14, 0.58), ornament, (x, 1.08, 0.0))
        _add_mesh(g, children, "PillarCap" + label, box(0.70, 0.30, 0.62), trim, (x, 2.47, 0.0))
        _add_mesh(g, children, "PillarFoot" + label, box(0.62, 0.12, 0.60), ornament, (x, 0.68, 0.0))

    center_y = 1.84
    radius = 1.29
    for index in range(9):
        angle = math.pi * float(index) / 8.0
        x = radius * math.cos(angle)
        y = center_y + radius * math.sin(angle)
        # The top blocks turn with the arch; the lower ends overlap the capitals.
        rotation = euler_xyz(0.0, 0.0, angle + math.pi * 0.5)
        _add_mesh(
            g,
            children,
            "Voussoir%02d" % index,
            box(0.44, 0.48, 0.56),
            trim if index % 2 == 0 else stone,
            (x, y, 0.0),
            rotation,
        )
    _add_mesh(g, children, "Keystone", box(0.66, 0.58, 0.60), ornament, (0.0, 3.31, 0.0))
    # A matte sculpted ring is part of the model. Animated/emissive rings live
    # in the separate runtime VFX layer, never in these four GLBs.
    _add_mesh(
        g,
        children,
        "InnerRing",
        torus(1.16, 0.042, 40, 8),
        trim,
        (0.0, 1.73, 0.31),
        euler_xyz(math.pi * 0.5, 0.0, 0.0),
    )


def _add_verdant(g: GLB, children: list[int], materials: dict[str, int]) -> None:
    _add_mesh(
        g, children, "LeafCrest", _leaf_mesh(), materials["ornament"],
        (0.0, 3.25, 0.335), scale=(0.72, 0.64, 1.0),
    )
    twig = materials["accent"]
    for side, label in ((-1.0, "L"), (1.0, "R")):
        for index, y in enumerate((0.86, 1.42, 2.0)):
            angle = side * (-0.40 if index % 2 == 0 else 0.40)
            _add_mesh(
                g,
                children,
                "BranchInlay%s%d" % (label, index),
                box(0.10, 0.44, 0.055),
                twig,
                (side * 1.28, y, 0.287),
                euler_xyz(0.0, 0.0, angle),
            )
        for index, y in enumerate((1.08, 1.78, 2.42)):
            _add_mesh(
                g,
                children,
                "LeafRelief%s%d" % (label, index),
                _leaf_mesh(),
                materials["ornament"],
                (side * (1.45 if index != 2 else 1.40), y, 0.32),
                euler_xyz(0.0, 0.0, -side * 0.38),
                (0.34, 0.34, 1.0),
            )


def _add_azure(g: GLB, children: list[int], materials: dict[str, int]) -> None:
    crystal_mesh = _crystal_mesh()
    for index, (x, y, scale) in enumerate((
        (-1.68, 0.72, 0.72), (1.68, 0.72, 0.72),
        (-1.68, 1.38, 0.82), (1.68, 1.38, 0.82),
        (-1.66, 2.08, 0.78), (1.66, 2.08, 0.78),
    )):
        _add_mesh(
            g,
            children,
            "CrystalSpire%02d" % index,
            crystal_mesh,
            materials["ornament" if index % 2 == 0 else "accent"],
            (x, y, 0.315),
            euler_xyz(0.0, 0.0, -0.22 if x < 0.0 else 0.22),
            (scale, scale, 1.0),
        )
    _add_mesh(
        g,
        children,
        "CrystalCrown",
        crystal_mesh,
        materials["ornament"],
        (0.0, 3.20, 0.33),
        euler_xyz(0.0, 0.0, math.pi),
        (0.78, 0.72, 1.0),
    )


def _add_violet(g: GLB, children: list[int], materials: dict[str, int]) -> None:
    rune = materials["ornament"]
    for side, label in ((-1.0, "L"), (1.0, "R")):
        for index, y in enumerate((1.00, 1.63, 2.25)):
            _add_mesh(
                g,
                children,
                "RunePanel%s%d" % (label, index),
                box(0.24, 0.40, 0.055),
                materials["accent"],
                (side * 1.28, y, 0.286),
            )
            _add_mesh(
                g,
                children,
                "RuneGlyph%s%d" % (label, index),
                box(0.045, 0.24, 0.035),
                rune,
                (side * 1.28, y, 0.326),
                euler_xyz(0.0, 0.0, math.pi * 0.25 if index % 2 == 0 else -math.pi * 0.25),
            )
    _add_mesh(
        g,
        children,
        "VioletCrest",
        _star_mesh(6),
        materials["ornament"],
        (0.0, 3.25, 0.34),
        scale=(0.72, 0.68, 1.0),
    )


def _add_rainbow(g: GLB, children: list[int], materials: dict[str, int]) -> None:
    # A carved solar compass, not an emissive bulb: the separate shader supplies
    # the animated celestial flare during a pull.
    _add_mesh(
        g,
        children,
        "CelestialCrown",
        _star_mesh(8),
        materials["ornament"],
        (0.0, 3.25, 0.34),
        scale=(0.78, 0.70, 1.0),
    )
    for index, angle in enumerate((0.0, math.pi * 0.5, math.pi, math.pi * 1.5)):
        _add_mesh(
            g,
            children,
            "CompassDiamond%d" % index,
            _star_mesh(4),
            materials["accent" if index % 2 == 0 else "trim"],
            (math.cos(angle) * 1.46, 1.73 + math.sin(angle) * 1.46, 0.325),
            euler_xyz(0.0, 0.0, angle),
            (0.42, 0.42, 1.0),
        )
    _add_mesh(
        g,
        children,
        "CelestialInnerRing",
        torus(0.84, 0.025, 32, 6),
        materials["trim"],
        (0.0, 1.73, 0.335),
        euler_xyz(math.pi * 0.5, 0.0, 0.0),
    )


BUILDERS = {
    "verdant": _add_verdant,
    "azure": _add_azure,
    "violet": _add_violet,
    "rainbow": _add_rainbow,
}


def build_portal(banner_id: str, out_path: Path) -> None:
    g = GLB()
    profile = PROFILES[banner_id]
    materials = {
        "stone": g.material(banner_id.title() + "Stone", profile["stone"], metallic=0.06, roughness=0.88),
        "trim": g.material(banner_id.title() + "CarvedTrim", profile["trim"], metallic=0.34, roughness=0.58),
        "ornament": g.material(banner_id.title() + "Relief", profile["ornament"], metallic=0.22, roughness=0.62),
        "accent": g.material(banner_id.title() + "Inset", profile["accent"], metallic=0.18, roughness=0.72),
    }
    children: list[int] = []
    _add_shared_arch(g, children, materials)
    BUILDERS[banner_id](g, children, materials)
    _add_merged_mesh_groups(g, children)
    root = g.node("PortalArch_" + banner_id.title(), children=children)
    g.json["scenes"][0]["nodes"] = [root]
    size = g.write(out_path)
    validate_portal(out_path, banner_id)
    print("wrote %s (%d bytes; non-emissive)" % (out_path.relative_to(ROOT), size))


def validate_portal(path: Path, banner_id: str) -> None:
    data = path.read_bytes()
    if data[:4] != b"glTF":
        raise ValueError(f"{path.name}: invalid GLB magic")
    json_length = int.from_bytes(data[12:16], "little")
    document = json.loads(data[20:20 + json_length].decode("utf-8"))
    if document["asset"].get("version") != "2.0":
        raise ValueError(f"{path.name}: expected glTF 2.0")
    material_names = {material["name"] for material in document.get("materials", [])}
    if any("emissiveFactor" in material for material in document.get("materials", [])):
        raise ValueError(f"{path.name}: base portal must contain no emissive material")
    node_names = {node.get("name", "") for node in document.get("nodes", [])}
    required = {"PillarShaftL", "PillarShaftR", "Keystone", "InnerRing"}
    motif_node = {
        "verdant": "LeafCrest",
        "azure": "CrystalCrown",
        "violet": "VioletCrest",
        "rainbow": "CelestialCrown",
    }[banner_id]
    if not required.issubset(node_names) or motif_node not in node_names:
        raise ValueError(f"{path.name}: missing named arch/motif nodes")
    if len(material_names) != 4 or len(document.get("meshes", [])) != 4:
        raise ValueError(f"{path.name}: expected four material-batched opaque portal meshes")


def main() -> None:
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    for banner_id in PROFILES:
        build_portal(banner_id, OUT_DIR / ("summon-portal-" + banner_id + ".glb"))
    print("SUMMON_PORTALS_OK")


if __name__ == "__main__":
    main()
