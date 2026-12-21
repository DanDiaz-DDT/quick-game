"""Clean up an incoming 3D model for the web game and export it as .glb (see docs/ASSETS.md).

Runs inside Blender (4.2+; tested on 5.3), on a static (not yet rigged) model.

Through the Blender MCP (live Blender, so the result can be looked at):
    g = {"__file__": r"<repo>/tools/blender/prepare_model.py"}
    exec(open(g["__file__"]).read(), g)
    g["prepare"](r"<repo>/art_src/incoming/foo/foo.glb", name="foo", triangles=5000, texture_size=1024)

Headless:
    blender -b --factory-startup -P tools/blender/prepare_model.py -- \
        --input art_src/incoming/foo/foo.glb --name foo --triangles 5000 --texture-size 1024 [--height 1.8]

Steps: import (glTF/GLB, FBX or OBJ) -> keep meshes only, join them -> apply transforms
-> optional rescale to a real height (1 unit = 1 m) -> merge split vertices, delete loose
geometry (and optionally tiny islands) -> decimate to the triangle budget -> origin at the
feet, placed at the world origin -> textures capped and saved next to the .blend
-> single-sided materials unless --double-sided -> export assets/models/<name>/<name>.glb (+Y up, no Draco: Godot cannot read it)
-> save art_src/<name>/<name>.blend as the editable source.
"""

from __future__ import annotations

import argparse
import math
import sys
from pathlib import Path

import bmesh
import bpy
from mathutils import Matrix, Vector

MERGE_DISTANCE = 0.0001  # metres; joins vertices that glTF splits along UV seams
SMOOTH_ANGLE_DEGREES = 40.0


def project_root() -> Path:
    here = globals().get("__file__")
    return Path(here).resolve().parents[2] if here else Path.cwd()


def object_context(obj: bpy.types.Object, selected: list[bpy.types.Object] | None = None):
    """Explicit context so object operators also run from the MCP's timer and headless."""
    chosen = selected if selected is not None else [obj]
    kwargs: dict[str, object] = {
        "object": obj,
        "active_object": obj,
        "selected_objects": chosen,
        "selected_editable_objects": chosen,
    }
    windows = bpy.context.window_manager.windows
    if windows:
        kwargs["window"] = windows[0]
    return bpy.context.temp_override(**kwargs)


def import_model(path: Path) -> None:
    suffix = path.suffix.lower()
    if suffix in (".glb", ".gltf"):
        bpy.ops.import_scene.gltf(filepath=str(path))
    elif suffix == ".fbx":
        bpy.ops.import_scene.fbx(filepath=str(path))
    elif suffix == ".obj":
        bpy.ops.wm.obj_import(filepath=str(path))
    else:
        raise ValueError(f"Unsupported model format: {path.suffix}")


def triangle_count(obj: bpy.types.Object) -> int:
    obj.data.calc_loop_triangles()
    return len(obj.data.loop_triangles)


def join_meshes(name: str) -> bpy.types.Object:
    """Delete everything that is not a mesh, flatten the hierarchy and join the meshes."""
    meshes = [o for o in bpy.context.scene.objects if o.type == "MESH"]
    if not meshes:
        raise RuntimeError("The imported file has no mesh.")
    for obj in meshes:
        world = obj.matrix_world.copy()
        obj.parent = None
        obj.matrix_world = world
    for obj in [o for o in bpy.context.scene.objects if o.type != "MESH"]:
        bpy.data.objects.remove(obj, do_unlink=True)
    obj = meshes[0]
    if len(meshes) > 1:
        with object_context(obj, meshes):
            bpy.ops.object.join()
    obj.name = name
    obj.data.name = name
    with object_context(obj):
        bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    return obj


def rescale_to_height(obj: bpy.types.Object, height: float) -> None:
    current = obj.dimensions.z
    if current <= 0.0:
        raise RuntimeError("Model has no height; cannot rescale.")
    factor = height / current
    obj.data.transform(Matrix.Scale(factor, 4))
    obj.data.update()


def clean_geometry(obj: bpy.types.Object, min_island_faces: int) -> dict[str, int]:
    """Merge seam-split vertices, drop loose verts/edges and (optionally) tiny islands."""
    bm = bmesh.new()
    bm.from_mesh(obj.data)
    before_verts = len(bm.verts)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=MERGE_DISTANCE)
    merged = before_verts - len(bm.verts)

    loose_edges = [e for e in bm.edges if not e.link_faces]
    bmesh.ops.delete(bm, geom=loose_edges, context="EDGES")
    loose_verts = [v for v in bm.verts if not v.link_faces]
    bmesh.ops.delete(bm, geom=loose_verts, context="VERTS")

    islands = face_islands(bm)
    removed_islands = 0
    if min_island_faces > 0 and len(islands) > 1:
        largest = max(len(i) for i in islands)
        doomed = [f for island in islands if len(island) < min_island_faces and len(island) < largest for f in island]
        removed_islands = sum(1 for island in islands if len(island) < min_island_faces and len(island) < largest)
        bmesh.ops.delete(bm, geom=doomed, context="FACES")
        orphans = [v for v in bm.verts if not v.link_faces]
        bmesh.ops.delete(bm, geom=orphans, context="VERTS")

    boundary = sum(1 for e in bm.edges if e.is_boundary)
    bm.to_mesh(obj.data)
    bm.free()
    obj.data.update()
    return {
        "merged_vertices": merged,
        "loose_edges_removed": len(loose_edges),
        "loose_vertices_removed": len(loose_verts),
        "islands": len(islands),
        "islands_removed": removed_islands,
        "boundary_edges": boundary,
    }


def face_islands(bm: bmesh.types.BMesh) -> list[list[bmesh.types.BMFace]]:
    seen: set[int] = set()
    islands: list[list[bmesh.types.BMFace]] = []
    bm.faces.ensure_lookup_table()
    for start in bm.faces:
        if start.index in seen:
            continue
        stack = [start]
        seen.add(start.index)
        island: list[bmesh.types.BMFace] = []
        while stack:
            face = stack.pop()
            island.append(face)
            for edge in face.edges:
                for other in edge.link_faces:
                    if other.index not in seen:
                        seen.add(other.index)
                        stack.append(other)
        islands.append(island)
    return islands


def decimate(obj: bpy.types.Object, target: int) -> None:
    current = triangle_count(obj)
    if target <= 0 or current <= target:
        return
    modifier = obj.modifiers.new("Decimate", "DECIMATE")
    modifier.decimate_type = "COLLAPSE"
    modifier.ratio = target / current
    modifier.use_collapse_triangulate = True
    depsgraph = bpy.context.evaluated_depsgraph_get()
    decimated = bpy.data.meshes.new_from_object(obj.evaluated_get(depsgraph))
    obj.modifiers.remove(modifier)
    old_mesh = obj.data
    decimated.name = old_mesh.name
    obj.data = decimated
    bpy.data.meshes.remove(old_mesh)


def shade(obj: bpy.types.Object) -> None:
    """Old custom normals no longer match after decimation: recompute, smooth by angle."""
    with object_context(obj):
        if getattr(obj.data, "has_custom_normals", False):
            bpy.ops.mesh.customdata_custom_splitnormals_clear()
        bpy.ops.object.shade_smooth_by_angle(angle=math.radians(SMOOTH_ANGLE_DEGREES))


def origin_to_feet(obj: bpy.types.Object) -> None:
    coords = [v.co for v in obj.data.vertices]
    low = Vector((min(c.x for c in coords), min(c.y for c in coords), min(c.z for c in coords)))
    high = Vector((max(c.x for c in coords), max(c.y for c in coords), max(c.z for c in coords)))
    pivot = Vector(((low.x + high.x) / 2.0, (low.y + high.y) / 2.0, low.z))
    obj.data.transform(Matrix.Translation(-pivot))
    obj.data.update()
    obj.matrix_world = Matrix.Identity(4)


def process_textures(obj: bpy.types.Object, max_size: int, texture_dir: Path) -> list[str]:
    """Cap every texture the model uses at max_size and save it in texture_dir."""
    texture_dir.mkdir(parents=True, exist_ok=True)
    report: list[str] = []
    images: list[bpy.types.Image] = []
    for slot in obj.material_slots:
        material = slot.material
        if material is None or material.node_tree is None:
            continue
        for node in material.node_tree.nodes:
            if node.type == "TEX_IMAGE" and node.image is not None and node.image not in images:
                images.append(node.image)
    for image in images:
        width, height = image.size[0], image.size[1]
        scale = min(1.0, max_size / max(width, height))
        new_size = (max(1, round(width * scale)), max(1, round(height * scale)))
        if new_size != (width, height):
            image.scale(*new_size)
        is_png = image.file_format == "PNG" or Path(image.filepath).suffix.lower() == ".png"
        extension = ".png" if is_png else ".jpg"
        target = texture_dir / f"{bpy.path.clean_name(image.name)}{extension}"
        image.file_format = "PNG" if is_png else "JPEG"
        image.filepath_raw = str(target)
        bpy.context.scene.render.image_settings.quality = 90
        image.save()
        # Importers pack the original file into the .blend, and exporters prefer packed data:
        # swap in a fresh, unpacked image loaded from the capped file.
        capped = bpy.data.images.load(str(target))
        capped.colorspace_settings.name = image.colorspace_settings.name
        capped.alpha_mode = image.alpha_mode
        old_name = image.name
        image.user_remap(capped)
        bpy.data.images.remove(image)
        capped.name = old_name
        report.append(f"{old_name}: {width}x{height} -> {new_size[0]}x{new_size[1]} ({target.name})")
    return report


def set_single_sided(obj: bpy.types.Object) -> None:
    """Back-face culling on: exported as doubleSided=false, so the GPU skips hidden faces."""
    for slot in obj.material_slots:
        if slot.material is not None:
            slot.material.use_backface_culling = True


def save_blend(blend_path: Path) -> None:
    blend_path.parent.mkdir(parents=True, exist_ok=True)
    bpy.ops.wm.save_as_mainfile(filepath=str(blend_path), compress=True)
    for image in bpy.data.images:
        if image.source == "FILE" and image.filepath and not image.packed_file:
            image.filepath = "//" + Path(bpy.path.relpath(image.filepath)[2:]).as_posix()
    bpy.ops.wm.save_mainfile(compress=True)
    for leftover in blend_path.parent.glob("*.blend1"):
        leftover.unlink()


def export_glb(obj: bpy.types.Object, output: Path) -> None:
    output.parent.mkdir(parents=True, exist_ok=True)
    for other in bpy.context.scene.objects:
        other.select_set(other == obj)
    bpy.context.view_layer.objects.active = obj
    with object_context(obj):
        export_with_context(output)


def export_with_context(output: Path) -> None:
    bpy.ops.export_scene.gltf(
        filepath=str(output),
        export_format="GLB",
        use_selection=True,
        export_apply=True,
        export_yup=True,
        export_texcoords=True,
        export_normals=True,
        export_tangents=False,
        export_materials="EXPORT",
        export_image_format="AUTO",
        export_jpeg_quality=90,
        export_draco_mesh_compression_enable=False,
        export_animations=True,
        export_cameras=False,
        export_lights=False,
        export_extras=False,
    )


def prepare(
    input_path: str,
    name: str,
    triangles: int,
    texture_size: int,
    height: float | None = None,
    min_island_faces: int = 0,
    double_sided: bool = False,
    output: str | None = None,
    blend: str | None = None,
) -> dict[str, object]:
    root = project_root()
    source = Path(input_path)
    if not source.is_absolute():
        source = root / source
    glb_path = Path(output) if output else root / "assets" / "models" / name / f"{name}.glb"
    blend_path = Path(blend) if blend else root / "art_src" / name / f"{name}.blend"

    bpy.ops.wm.read_homefile(use_empty=True)
    import_model(source)
    obj = join_meshes(name)
    raw_triangles = triangle_count(obj)
    if height:
        rescale_to_height(obj, height)
    cleanup = clean_geometry(obj, min_island_faces)
    decimate(obj, triangles)
    shade(obj)
    origin_to_feet(obj)
    textures = process_textures(obj, texture_size, blend_path.parent / "textures")
    if not double_sided:
        set_single_sided(obj)
    export_glb(obj, glb_path)
    save_blend(blend_path)

    result: dict[str, object] = {
        "name": name,
        "source": str(source),
        "triangles_raw": raw_triangles,
        "triangles": triangle_count(obj),
        "vertices": len(obj.data.vertices),
        "materials": [s.material.name for s in obj.material_slots if s.material],
        "size_m": tuple(round(d, 3) for d in obj.dimensions),
        "textures": textures,
        "glb": str(glb_path),
        "glb_bytes": glb_path.stat().st_size,
        "blend": str(blend_path),
        **cleanup,
    }
    for key, value in result.items():
        print(f"{key}: {value}")
    return result


def main(argv: list[str]) -> None:
    parser = argparse.ArgumentParser(description="Prepare a model for the web game.")
    parser.add_argument("--input", required=True)
    parser.add_argument("--name", required=True)
    parser.add_argument("--triangles", type=int, required=True)
    parser.add_argument("--texture-size", type=int, default=1024)
    parser.add_argument("--height", type=float, default=None)
    parser.add_argument("--min-island-faces", type=int, default=0)
    parser.add_argument("--double-sided", action="store_true", help="keep back faces (foliage, cloth, open shells)")
    parser.add_argument("--output", default=None, help="default: assets/models/<name>/<name>.glb")
    parser.add_argument("--blend", default=None, help="default: art_src/<name>/<name>.blend")
    args = parser.parse_args(argv)
    prepare(
        args.input,
        args.name,
        args.triangles,
        args.texture_size,
        args.height,
        args.min_island_faces,
        args.double_sided,
        args.output,
        args.blend,
    )


if __name__ == "__main__" and "--" in sys.argv:
    main(sys.argv[sys.argv.index("--") + 1 :])
