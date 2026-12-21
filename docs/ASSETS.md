# Asset pipeline (3D models)

How a 3D model gets from an idea into the web build. This is only needed if the game ends up
3D. Every rule here exists because the game is downloaded by a browser before anyone can
play it.

```
reference image ─► image-to-3D tool ─► art_src/incoming/<name>/        (raw download, not in git)
                                            │  tools/blender/prepare_model.py  (Blender MCP)
                                            ▼
                                   art_src/<name>/<name>.blend + textures/   (editable source, in git)
                                            │  export
                                            ▼
                                   assets/models/<name>/<name>.glb           (what Godot imports, in git)
                                            │  python tools/dev.py assets --fix
                                            ▼
                                   web build (.pck): compressed mesh + GPU-compressed textures
```

| Folder | What | In git |
|---|---|---|
| `art_src/incoming/<name>/` | Raw downloads from AI tools or asset sites | No (ignored) |
| `art_src/<name>/` | Cleaned `.blend` + its capped textures + `SOURCE.txt` (origin, license) | Yes |
| `assets/models/<name>/` | `.glb`, the textures Godot extracts from it, their `.import` settings | Yes |
| `scenes/dev/model_preview.tscn` | Turntable preview with FPS / triangles / draw calls | Yes, not in the web build |

## 1. Reference image → raw model (Daniel, for now)

Generate the model on one of these sites and download it as **GLB with PBR textures**:

| Tool | API? | Notes |
|---|---|---|
| [Meshy](https://www.meshy.ai) | Yes: `POST /openapi/v2/image-to-3d` ([docs](https://docs.meshy.ai/en/api/v2/image-to-3d)) | Has `target_polycount`; also rigging + animation API |
| [Tripo](https://www.tripo3d.ai) | Yes: `openapi.tripo3d.com/v3`, `/generation/image-to-model` ([docs](https://developers.tripo3d.com/en/docs/generation-image-to-model/standard)) | Also auto-rig API (GLB/FBX, Mixamo bone names) |
| [Rodin (Hyper3D)](https://hyper3d.ai) | Yes ([developer.hyper3d.ai](https://developer.hyper3d.ai)) | Also via fal.ai / WaveSpeed |
| [Hunyuan3D (Tencent)](https://3d.hunyuan.tencent.com) | Yes, via Tencent Cloud ([docs](https://www.tencentcloud.com/document/product/1300/86390)) | Rapid (1K textures) and Pro (up to 4K) tiers |

All four APIs are paid per generation (credits). The Blender MCP can also call all four
directly (`generate_3d`) once a key is set in its Blender addon settings. To let Claude do
this step, give it an API key as an **environment variable or in that addon's settings, never
in a file in this repo**.

What makes a good input:
- One object, centred, on a plain background, no cast shadows; front or 3/4 view.
- Characters that will be animated: **A-pose or T-pose**, arms away from the body, mouth closed.
- On the site: GLB, PBR on, 2K textures (we downscale), and a polycount target if offered
  (10k–30k is plenty; we decimate anyway).

Then drop the download in `art_src/incoming/<name>/` and tell Claude the name, **what it is
and its real height** (a door is 2 m, a person 1.7–1.8 m), and whether it will be animated.

## 2. Clean-up in Blender (Claude, through the Blender MCP)

One script does the mechanical part, the same way every time:

```powershell
# Through the Blender MCP (live Blender, so the result can be looked at), or headless:
& 'C:\Program Files\Blender Foundation\Blender 5.3\blender.exe' -b --factory-startup -P tools/blender/prepare_model.py -- --input art_src/incoming/<name>/<file>.glb --name <name> --triangles 5000 --texture-size 1024 --height 1.8
```

What it does, in order:
1. Imports GLB/glTF, FBX or OBJ; deletes everything that isn't a mesh; joins the meshes into
   one object (one object with one material = one draw call).
2. Applies all transforms (rotation 0, scale 1).
3. `--height`: rescales to the real height. **1 Blender unit = 1 m = 1 Godot unit.**
4. Merges the vertices that glTF splits along UV seams (otherwise decimation tears cracks),
   deletes loose vertices and edges. `--min-island-faces N` also deletes floating bits smaller
   than N faces (AI models often have them; look first).
5. Decimates (collapse) to the `--triangles` budget, recomputes normals, smooth by angle (40°).
6. Puts the origin at the **feet** (bottom centre) and the model at the world origin.
7. Caps every texture at `--texture-size`, saves it next to the `.blend`.
8. Makes materials single-sided (the GPU skips back faces). `--double-sided` for leaves,
   cloth, paper, open shells.
9. Exports `assets/models/<name>/<name>.glb` (+Y up, no Draco: Godot can't read it) and saves
   `art_src/<name>/<name>.blend`.

What Claude still checks by looking (Blender MCP `look`):
- **Facing:** the model's front must face Blender's **Front view (−Y)**. That becomes +Z in
  glTF, which is Godot's model front (`Vector3.MODEL_FRONT`). Rotate before exporting if not.
- Decimation didn't break the silhouette, faces or hands; floating bits gone.
- More than one material: merge them (atlas) if the model will appear often.
- Collision: name a simple box/hull object `<name>-col` / `<name>-convcol` in Blender and
  Godot builds the collision shape on import; otherwise add shapes in Godot.

### Budgets per model

| Kind | Triangles | Textures (max side) |
|---|---|---|
| Player / hero character, seen close | 10k–20k | 1024 (2048 only if the camera gets very close) |
| NPC, enemy | 5k–10k | 1024 |
| Medium prop (crate, chair, the test gnome) | 1k–5k | 1024 |
| Small prop, pickup | 300–1.5k | 512–1024, normal map optional |
| Repeated scatter (grass, rocks, trees) | 50–500 | one shared texture / atlas |

**2048 px is the hard limit** (`dev.py check` fails above it). One full 1024 PBR set
(color + AO/roughness/metal + normal) costs **~2.7 MiB** in the `.pck`; a 2048 set costs
~10.7 MiB. Textures, not triangles, decide the download size.

## 3. Rigging and animation

Static models skip this. For characters, rig the **cleaned, static** model:

**Humanoids: Mixamo (free, Adobe ID). This is the one manual step: Mixamo has no
official API.** Claude exports `art_src/<name>/<name>_for_mixamo.fbx`, then Daniel:
1. Opens <https://www.mixamo.com>, signs in, **Upload Character** → that FBX.
2. Places the markers (chin, wrists, elbows, knees, groin), skeleton LOD **Standard**, Next.
3. For each animation needed (idle, walk, run, jump…): pick it, tick **In Place** for
   movement, then **Download**: FBX Binary, 30 fps, **With Skin** for the first one, **Without
   Skin** for the rest.
4. Drops the files in `art_src/incoming/<name>/anims/`.

Claude then imports them in Blender, puts all actions on one armature, exports one `.glb`
with all animations, and in Godot sets loop modes and a `BoneMap` (SkeletonProfileHumanoid)
so animations can be shared between characters.

**With an API key** (Meshy or Tripo), rigging + stock animations can be done by Claude
without Mixamo (humanoids only, textured models).

**Non-humanoids** (animals, machines, doors): simple rigs (a few bones, automatic weights)
Claude can build in Blender; anything complex needs a human rigger.

## 4. Into Godot

1. The `.glb` lands in `assets/models/<name>/`; Godot imports it and **extracts its textures**
   next to it (needed so each texture gets its own import settings).
2. Run:

   ```powershell
   python tools/dev.py assets --fix
   ```

   This sets every model texture to **VRAM Compressed + mipmaps**, flags normal maps as normal
   maps, re-imports, and prints triangles, draw calls and texture formats. Why: Godot only
   switches a texture to GPU compression when it *sees it used in 3D inside the editor*.
   Headless imports (CI) never do, and would ship raw textures: 2–6× bigger download, 4–8×
   the GPU memory. `python tools/dev.py check` (also run in CI) fails if a model texture is
   not compressed, has no mipmaps, is a normal map not flagged as one, or is over 2048 px.
3. Import settings are left at Godot's defaults, which are right for this: tangents on
   (needed by normal maps), automatic LODs on, shadow meshes on, mesh compression on.
   Animations: loop modes per clip in the Advanced Import Settings (double-click the `.glb`).
4. Look at it: open `scenes/dev/model_preview.tscn`, set **Model** in the Inspector, press F6.
   The overlay shows FPS, triangles and draw calls (shadows count double).

`scenes/dev/` and the sample `assets/models/garden_gnome/` are excluded from the web build
(`exclude_filter` in `export_presets.cfg`). Delete the gnome and its filter entry once real
models exist.

## Test run: garden gnome (2026-12-21)

CC0 model from Poly Haven ("Garden Gnome" by Bhargav Kubal), 2K glTF download, run through
every step above with `--triangles 5000 --texture-size 1024`:

| | Raw download | After pipeline |
|---|---|---|
| Triangles | 28,858 | 5,000 (1 draw call, 1 material) |
| Textures | 3 × 2048² JPEG (6.2 MB with mesh) | 3 × 1024²: color DXT1, AO/rough/metal DXT1, normal BC5 (RGTC) |
| Size | 0.26 × 0.21 × 0.60 m | same, origin at feet, faces +Z |
| `.glb` | (glTF + 5 files) | 0.79 MiB |
| Added to `.pck` | | **2.83 MiB (1.94 MiB gzip)**: normal map 1.33 MiB, each DXT1 map 0.67 MiB, mesh + LODs 0.15 MiB |

It rendered correctly on desktop (Compatibility, OpenGL 3.3) and in the browser (WebGL 2,
throwaway build). The look at game distance is hard to tell from the 29k original.

## Web budgets

The engine (`index.wasm`) is a fixed ~9.2 MB download. Everything below is on top of it.

| | Target | Hard limit | Why |
|---|---|---|---|
| `.pck` (game data, gzip as served) | ≤ 10 MB | 25 MB | ~20 MB total loads in ~3–4 s on 50 Mbit/s, ~30 s on a 5 Mbit/s phone |
| Triangles on screen (incl. shadow pass) | ≤ 100k | 300k | Integrated laptop GPUs and phones over WebGL 2 |
| Draw calls per frame | ≤ 100 | 200 | WebGL call overhead is the usual bottleneck, not triangles |
| Shadow-casting lights | 1 `DirectionalLight3D` | | Every shadow caster is drawn again per shadow pass |
| Other lights | unshadowed, ≤ 8 omni + 8 spot touching any object | Compatibility limit | Bake static lights with `LightmapGI` |
| Unique 1024 PBR texture sets | ~3 | | 2.7 MiB each; share textures and atlases beyond that |

How to stay inside them:
- **One material per model**, merged meshes; `MultiMeshInstance3D` for anything repeated
  (grass, rocks, crowds): one draw call for hundreds of copies.
- **Share textures.** A stylized look with one palette/atlas texture for many props costs a
  fraction of per-model PBR sets. Worth deciding with the art direction (`DESIGN.md`).
- Drop normal maps (the biggest map) on small props; 512 px for things that stay small on screen.
- Measure, don't guess: `python tools/dev.py export` prints the `.pck` size;
  `model_preview` (or a `Performance` monitor in game) shows triangles and draw calls.
- If the game outgrows 25 MB: load extra levels as separate packs after the menu
  (`ProjectSettings.load_resource_pack`), so the first screen stays fast.

**Open decision, phones:** the web preset ships desktop GPU formats only (S3TC/BPTC). Most
phone browsers can't use them, so Godot decompresses textures on load there: it works, but
loads slower and uses 4–8× the memory. If phones matter, enable
`vram_texture_compression/for_mobile` (adds an ETC2/ASTC copy of every texture to the
`.pck`) or switch model textures to Basis Universal (one copy, lower quality). Decide
together with 2D vs 3D.
