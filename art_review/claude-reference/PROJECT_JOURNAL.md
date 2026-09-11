# Zen reference study

## 2026-09-11: local visual direction preview

User request: preserve the accepted Claude mechanics and camera/parallax;
try a calmer visual direction using the supplied vector reference's actual
sakura, trees, pagoda and mountain shapes. Show a working scene for review.

### Baseline

- Runtime source: `/Users/marcopolo/bt_work/web/index.html`.
- Baseline asset: `/Users/marcopolo/bt_work/web/assets/zen_scene.glb`.
- Published page and publication checkout HTML matched the baseline when inspected.
- Historical Godot experiments were not used as the runtime baseline.
- Reference: `/Users/marcopolo/Downloads/Примеры/380584-PBZM6E-459.svg`.
- Source artwork attribution is retained as Freepik; license for a public game
  release has not been established by this local visual study.

### Changed

- Created this isolated local preview; no publication checkout edits or deployment.
- Parsed 353 paths from the reference's wide composition with fontTools.
- Built layered vector meshes in Blender, not raster image cutouts.
- Saved editable `zen_reference.blend` and exported `web/assets/zen_scene.glb`.
- Authored looped transforms for flower clusters, rooted trees and water ribbons.
- Preserved existing cloud movement and mountain/sun lift formulas.
- Changed the palette and stone colors, leaving collision geometry unchanged.
- Adjusted the visible base slab to a shallow ledge with its top at BASE_TOP.
- Draw stones above background geometry so the water cannot hide their contact.

### Review and corrections

- Removed an experimental upper bank because it looked suspended in the sky.
- Moved the pagoda inward after checking the mobile crop.
- Extended mountain edges for wide displays.
- Reverted a ground depth-write experiment that exposed the distant sun below water.
- The new animation is simple looped object motion, not a finished character,
  fluid or cloth simulation. This is a visual-direction prototype.

### Verification

- Read-only independent comparison found original gameplay functions, camera,
  climb curves and cloud motion expressions unchanged before the final visual
  depth-order/slab changes. Those final changes affect meshes/materials only.
- Browser test: mobile 390x844 and desktop 1280x800; screenshot captures at
  manual heights 0, 100 and 200. See `tools/verify.mjs` and `verification.json`.
- Checked nonblank WebGL pixels, background pixel movement and one successful
  drop. GLB animation targets are all added `ref_` objects, not original layers.
- This does not prove long-session tower stability or performance on a real phone.

### Continue

Open the local preview and collect the user's visual feedback before expanding
this direction or replacing the published game. Keep the baseline files intact.
The source SVG, extraction script, shape JSON, Blender builder and blend file
make this iteration reproducible without relying on chat history.

## Feedback: clear the foreground

The user finds this direction more interesting, but rejects the mixed water,
banks and oversized foundation in the lower frame. Preserve the upper scene.
The screenshot showed the earlier thick-slab preview; the thin slab was already
implemented locally. Hide bank/ripple objects in this iteration and recolor the
horizontal ground as a quiet green clearing. Match the thin foundation to the
clearing. Collision geometry, contact height and camera remain unchanged.
Follow-up: the user approves the house and asks to preserve the upper scene.
Stones lose contrast against the background; their two colors now use darker
teal and plum tones, with tone mapping disabled for predictable contrast.
The user then requested removal of the visible pedestal entirely. The slab
mesh is hidden; the fixed collider and BASE_TOP contact height are unchanged.
