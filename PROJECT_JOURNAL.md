# Balance Tower project journal

This is the mandatory chronological record of key project checkpoints. Each
entry records the agreed goal, implementation method, observed result, user
verdict, and consequence. Read this file before any substantial project work.

## Entry format

- Goal: what was agreed.
- Method: how it was implemented.
- Result: what was actually produced and verified.
- User verdict: accepted, partially accepted, or rejected.
- Consequence: what must happen next and what must not be repeated.

## Checkpoint 1 — Preserve mechanics, replace graphics

- Goal: improve the graphics of the existing Telegram game without changing
  stacking physics, stone behavior, bonuses, advertising, or scene switching.
- Method: inspected the Godot project and separated visual selection from the
  shared `RigidBody2D` mechanics in `game.gd`.
- Result: Zen, Diner, and Airport remained skins over one physics core.
- User verdict: accepted constraint.
- Consequence: visual experiments must remain isolated from gameplay mechanics.

## Checkpoint 2 — Zen composition and stones

- Goal: create a tall Japanese Zen world for a vertically climbing camera, with
  coherent stone scale, contact, perspective, and a base integrated into the
  scene.
- Method: generated and iterated painted and pixel-art backgrounds, stones,
  pedestal variants, spacing, transparency, framing, and parallax.
- Result: background composition and parallax improved; stone transparency and
  spacing issues were corrected through several iterations.
- User verdict: later painted backgrounds were liked; several pedestal and
  stone variants were rejected as stylistically foreign.
- Consequence: preserve the successful visual composition, but do not treat a
  beautiful still image as a completed living scene.

## Checkpoint 3 — Procedural movement in Godot

- Goal: animate trees, water, bamboo, mist, clouds, lanterns, petals, birds, and
  kites so the Zen scene feels alive.
- Method: used tweens, sinusoidal transforms, UV movement, particles, mesh
  deformation, and procedural overlays in Godot.
- Result: objects technically moved, but the motion looked like distortion
  filters applied to a still image.
- User verdict: rejected and reverted.
- Consequence: do not repeat generic transforms or call them production
  animation.

## Checkpoint 4 — Sliced layers and sprite cycles

- Goal: replace procedural distortion with separately drawn animated objects.
- Method: cut foliage, water, waterfalls, mist, and clouds into alpha layers;
  later created rest/sway, rest/flow, and eight-frame sprite cycles.
- Result: overlays were visible as separate stickers, attachment and occlusion
  were unconvincing, and frame changes looked random.
- User verdict: rejected; active overlays were removed in `dc161f2`.
- Consequence: automatic slicing and short replacement cycles are closed paths.

## Checkpoint 5 — Layered prototypes and painted diorama

- Goal: rebuild the scene as authored vertical sections with coherent depth.
- Method: created layered start and gorge prototypes, then a painted diorama,
  four `Parallax2D` planes, mist transitions, and a complete vertical route.
- Result: composition, depth, camera climb, and background coverage improved.
- User verdict: the painted environments and parallax were useful and sometimes
  strongly liked; internal object animation remained unacceptable.
- Consequence: retain this as visual research, not proof of animation quality.

## Checkpoint 6 — Fresh painted world rebuild

- Goal: stop patching rejected artwork and rebuild the whole Zen environment.
- Method: generated a new cohesive valley, connected vertical chapters, added
  soft transitions, and used procedural ripples, clouds, petals, and birds.
- Result: deployed in `ffda097`; the painting was attractive and camera coverage
  worked through the tested climb.
- User verdict: generation quality liked; moving objects still felt dead or
  incorrectly animated.
- Consequence: `ffda097` is a visual baseline only. Its animation system is not
  an approved solution.

## Checkpoint 7 — Incorrect repeated recommendation

- Goal: identify another environment capable of Rayman-like animation.
- Method: recommended Krita/Photoshop, Spine, and Godot after reviewing engine
  features.
- Result: this repeated an already discussed principle without producing a new
  demonstrable production method.
- User verdict: rejected as another trip around the same circle.
- Consequence: "use Spine" is not a sufficient answer. Future recommendations
  must identify a materially different production environment and explain what
  can actually be built and tested there.

## Current key point — 2026-08-16

- Accepted: high-quality generated painted composition and vertical parallax.
- Rejected: all attempts to animate a flattened painting with transforms,
  particles, extracted overlays, or short sprite replacement.
- Unresolved: production of genuinely articulated environmental objects.
- New direction under analysis: a real 2.5D diorama authored in Blender and
  rendered either inside Godot or directly on the Web. This has not yet been
  implemented, approved, or rejected.
- No new implementation may begin until its smallest complete test, toolchain,
  performance target, and rollback boundary are written here.

## Checkpoint 8 — First Blender 2.5D diorama test

- Goal: test a materially different production environment where environmental
  elements are real scene objects instead of extracted parts of a flat image.
- Method: installed Blender 5.2.0; created an orthographic 3D Zen diorama with
  separate cliffs, shrine, articulated sakura branches, attached blossoms,
  hanging lantern, animated water material, moving cloud groups, petals, and a
  vertically animated camera. Rendered 240 frames at 30 FPS.
- Result: object attachment and continuous movement work as intended. The test
  no longer depends on screen-space warps or randomly switched PNG overlays.
  However, programmatically assembled primitives look like a rough blockout,
  not finished Rayman-quality environment art.
- User verdict: pending review of `art_review/blender_zen/zen_diorama.mp4`.
- Consequence: Blender is technically viable for coherent motion, but procedural
  geometry alone is not an acceptable art pipeline. Do not deploy this test.
  Continuing this direction requires authored models, silhouettes, textures,
  lighting, and composition rather than adding more motion to the blockout.

## Checkpoint 9 — Full-height Blender Zen integration

- Goal: turn the accepted Blender direction into a playable Zen background
  while preserving the existing stacking mechanics and camera behavior.
- Method: extended one continuous 2.5D world through valley, monastery, clouds,
  gates, kites, and night sky; exported it as GLB; rendered it through a Godot
  `SubViewport`; linked the 3D camera to the existing 2D camera climb.
- Result: the Godot scene now renders the Blender world behind live stones.
  Blender exports all environmental motion as one scene timeline, including
  articulated sakura, clouds, lantern, kites, petals, river foam, and waterfall
  streams. Start, five-drop gameplay, multiple climb heights, and motion between
  timed screenshots were checked locally.
- User verdict: pending live Telegram review.

## Checkpoint 18 - Reference garden integrated into the complete game

- The user approved the new vector-reference direction and requested replacement
  of Zen only, not a switch from the full game to the standalone Claude demo.
- Source baseline remains main commit 2cbaa70. Only `_setup_background` and
  `_stone_visual` changed in `game.gd`; physics, ads, leaderboard, boosts and
  scene-switch handlers are unchanged.
- New `zen_reference_world.gd` uses the existing SubViewport integration pattern
  to display the Blender-authored GLB, its separate animation clips and the
  approved palette. Camera2D drives only the visual camera offset.
- Foreground is one green clearing; banks and water stripes are hidden. There
  is no visible pedestal. Contrast-enhanced stones retain their collision size.
- Editable Blender file, vector extraction/build tools and source contours are
  retained in `art_review/claude-reference`; runtime GLB lives in
  `assets/skins/zen/reference`.
- The user's slow-loading report exposed old unused resources in the all-assets
  export. Selected-resource export now explicitly includes the three active
  skins and dynamic resources. PCK is 1,430,460 bytes; the engine WASM remains
  37,700,666 bytes. Source artwork was not deleted.
- Verified: native startup and one placement for each skin; Web startup,
  placement, and switching Zen -> Diner -> Airport -> Zen, with no script errors.
  Production API requests were intercepted during local tests. Real rewarded
  advertising in Telegram and real-phone performance are not yet verified.
- Publication target is the existing root GitHub Pages address used by Telegram.
  Existing publication history and the prior `/zen/` page must not be deleted.

## Checkpoint 19 - Height-driven night and moon

- The user reports no visible day/night change in the new Zen.
- Initial interpretation was a timed cycle. The user clarified before release:
  night must arrive as the camera climbs, and the sun should become the moon.
  The timed change was not published and was replaced with height-driven light.
- Day/dusk/night follows camera ascent, reaching night after 1800 logical pixels.
  Camera ascent and physics are unchanged. The sun turns cool white; subtle
  craters fade in on its own geometry, retaining the existing celestial motion.
- Trees, ground, mountains and clouds follow the same night phase. Stone faces
  lighten at night to preserve contrast; only their StyleBoxFlat colors change.
- Consequence: this is the first deployable object-animation baseline. It does
  not modify stone physics. Further art passes should replace or refine actual
  Blender objects instead of returning to sliced PNG overlays or distortion.

## Checkpoint 10 — Saturated anime 16-bit Zen rebuild

- Goal: replace the rejected low-poly Blender art with one coherent Japanese
  anime 16-bit visual language shared by the world, foundation, and stones.
- Method: approved one complete art-direction frame, authored five continuous
  vertical chapters at a logical `360 x 640` pixel grid, normalized them to
  exact `2x` nearest-neighbor output, and rebuilt eight stone sprites around
  the unchanged `180 x 56` physics contract.
- Result: the active Zen renderer now presents a dense village, shrine street,
  mountain monastery, cloud sunset, and night zenith. The illustrated shrine
  platform is aligned with the physical foundation at `y = 970`; stone artwork
  uses identical top and bottom contact lines without per-sprite stretch hacks.
  Start, five drops, and climb positions `1200`, `2800`, and `4800` were checked
  in native Godot.
- User verdict: the art-direction target was approved; live build review is
  pending.
- Consequence: this becomes the new visual baseline. Environmental animation
  must be authored against these pixel layers and may not revive the rejected
  low-poly Blender blockout or generic distortion filters.

## Checkpoint 11 — Authored object animation for chapter zero

- Goal: make the approved pixel-art world genuinely alive without deforming a
  flattened background or moving rectangular cutouts.
- Method: regenerated chapter zero as a clean base with the world inpainted
  behind moving elements; separately authored six-frame sakura and banner
  cycles, an eight-frame waterfall cycle, four cloud objects, lantern interiors,
  and individual petal paths. Integrated them as `AnimatedSprite2D` objects and
  attached transforms using integer coordinates and nearest filtering.
- Result: waterfall foam changes internally while its silhouette remains fixed;
  sakura and cloth use coherent drawn poses; clouds travel as whole forms;
  lantern light stays inside its housing. Timed screenshots at one and four
  seconds differ visibly, and a five-stone gameplay stack remains unobstructed.
- User verdict: pending live Telegram review.
- Consequence: chapter zero is the production template for the remaining four
  chapters. They must receive their own clean bases, authored objects, and
  occlusion masks rather than reusing generic overlays.

## Checkpoint 12 — Standalone WebGL prototype without Godot

- Goal: prove that the Telegram game can run without the Godot runtime while
  retaining the stacking rules and using Blender as the scene source.
- Method: created an independent `web-next` Mini App. Three.js renders the
  existing animated Blender GLB, Rapier2D owns stone movement and contacts, and
  plain JavaScript owns the carrier, score, camera climb, boosts, persistence,
  and Telegram lifecycle calls.
- Result: the browser loads without Godot JavaScript or Godot WebAssembly. A
  centred first drop contacts the foundation and increments the score; a miss
  triggers game over; restart and the animated GLB timeline run without console
  errors. The prototype is isolated at `/next/`, so the current live game is
  unaffected.
- Visual status: the included GLB is the previously rejected low-poly technical
  blockout. It validates the new runtime architecture, not the final art target.
  Production work now belongs in the Blender scene rather than Godot overlays.

## Checkpoint 13 — Approved art over the WebGL motion rig

- Goal: retain the accepted Three.js/Rapier motion while removing the rejected
  low-poly visual language.
- Method: preserved Blender animation roots for branches, clouds, kites,
  lanterns, petals, and waterfalls; hid non-animated blockout scenery; placed
  the five approved saturated 16-bit Zen chapters as the continuous world art.
- Alignment: moved only the art by 205 logical pixels so the illustrated
  foundation meets the unchanged Rapier contact line. The separate visual
  pedestal was removed while its fixed physics collider remains.
- Result: the first dropped stone visibly contacts the illustrated foundation,
  score increments, and the existing WebGL movement and tower physics continue
  without browser errors.

## Checkpoint 14 — Blender-rendered Zen loop replaces the GLB blockout

- Goal: remove the visibly fake WebGL combination of a static painting and
  unrelated animated GLB fragments, while keeping the Rapier stacking rules.
- Method: rejected the Blender primitive blockout after visual inspection. Built
  a `540 x 960`, 120-frame Blender composition from the approved Zen valley and
  its transparent foreground; animated the foreground parallax, camera drift,
  mist banks, and falling petals; rendered every frame through Blender and
  encoded the result as a looped H.264 video texture for `web-next`.
- Result: `/next/` can load one cohesive Blender-rendered frame at startup;
  the browser check confirmed video background loading, intact stone
  drop/game-over mechanics, and no application console errors.
- User verdict: rejected. Although it is rendered in Blender, it remains a
  flattened whole-scene asset with effects applied over it. It therefore repeats
  the closed "one picture plus movement" path rather than building a world from
  independent environmental objects.
- Consequence: do not deploy or iterate on this video background. The next
  implementation must begin with separately authored source objects and a
  clean static base which contains none of the objects intended to move.

## Checkpoint 15 — Independent Zen object source set

- Goal: restart the Zen scene from independently authored objects rather than
  extracting components from a finished background or moving one scene card.
- Method: created a clean static gorge base without lantern, sakura branch, or
  waterfall. Separately generated a hanging lantern, sakura branch, and
  waterfall on controlled chroma mattes; keyed those mattes to alpha; assembled
  them in Blender as separate object cards with their own hierarchy roots.
- Result: the Blender file contains independent `base_gorge`, `sakura_root`,
  `lantern_hook`, and `waterfall_static_source` nodes. The branch and lantern
  have distinct physical attachment points and distinct animation curves. The
  waterfall is intentionally still until an authored water-motion source exists.
- User verdict: pending. This is a structural correction, not an approved final
  visual or a deployable animation.
- Consequence: add only standalone authored objects from this point. Do not
  flatten this scene into one video or image, and do not claim life until water,
  branch, lantern, atmosphere, and vertical chapters have their own finished
  motion sources.

## Checkpoint 16 — Return to one game and one live address

- Goal: remove the parallel WebGL experiment and continue visual production in
  the existing complete game without splitting development or live review.
- Method: retire `web-next`, its `/next/` deployment path, and its dedicated
  deploy script. Keep `main` as the only source branch used for development;
  GitHub Pages remains only the publishing mechanism for the root URL opened by
  Telegram.
- Result: the separate prototype is removed from the source tree. The active
  product remains the existing game with its three scenes, physics, ads,
  leaderboard, boosts, and scene switching.
- User verdict: explicitly required. The task is to improve the Zen graphics,
  not to replace the game architecture.
- Consequence: Blender is an art-production tool for independently authored far,
  mid, near, and animated object layers. Do not create another runtime, alternate
  URL, or parallel game. Every accepted change must be tested and published at
  the root Telegram URL.

## Checkpoint 17 — Layered Blender Zen world

- Goal: replace the rejected flattened background motion with a coherent Zen
  environment assembled from independent Blender objects.
- Method: authored `ZEN_FAR`, `ZEN_MID`, and `ZEN_NEAR` roots. Built a tall
  six-chapter camera route, separate drifting cloud banks, two waterfalls,
  a rigged sakura crown, a hinged lantern, and flying kites. Animation uses a
  600-frame Blender timeline exported to GLB; Godot only plays the timeline and
  maps the unchanged gameplay camera to the three parallax depths.
- Integration: changed only the Zen visual scene and renderer. The shared stone
  physics, drop coordinates, boosts, ads, score, Diner, and Airport remain in
  their existing modules.
- Publication rule: source changes go to `main`; the root GitHub Pages build is
  the only Telegram deployment. The retired `/next/` prototype stays deleted.
- User verdict: pending live Telegram review.

## Checkpoint 20 - Gameplay audit fixes and reference garden light cycle

- Checkpoints 18 and 19 appear above checkpoint 10. The latter was an
  unpublished draft. This revision supersedes its lighting and stone renderer.
- Coins now persist on award. Level and Perfect rewards are paid once per
  height per run across ad restores. Empty/frozen stabilization and duplicate
  boost purchases are blocked. Switching during play pauses for confirmation;
  reload runs after input dispatch. Top ten names truncate separately from scores.
- Rebuilt the editable Blender reference scene with 19 motion tracks: rooted
  branch, nine flower clusters, three trees, six groups of grass. Hidden water
  and banks omitted. Added separate window geometry. Zen alone gets shaded
  flat stones, a contact shadow instead of a pedestal, drifting petals, high
  clouds, stars and one solar/lunar disc. Camera and physics remain shared.
- Light tracks camera altitude, not elapsed time: gold around 10, sunset 18,
  twilight 25, night 33-60, sunrise to 100. Nominal levels use 56 px per stone.
- Verified with temporary HOME and tools/test_gameplay.gd. Browser 390x844:
  touch, cancel and confirm, wallet on switch, all three locations, ten long
  names, simulated rewarded continue. Also reviewed 1024x690 and ten staged
  camera heights, not a 100-stone playthrough. Actual phone and ads pending.
- Keep the existing root URL and preserve /zen/ when publishing. Wait for
  player feedback before changing the other two locations.

## Checkpoint 21 - Rejected and rolled back

- Player rejected the 100-stone journey (8462b2f, published as 2fd9946)
  and asked to restore the previous version. No specific cause given.
- Restored checkpoint 20 game sources (ec6f3e3) and the original web
  files (733a96e). Keep the garden and altitude-based light cycle.

## Checkpoint 22 - Rounded sakura, original reference

- Player chose portrait study 3, then supplied the original Freepik landscape.
  Keep the third silhouette, angular forks and circular pale mauve sprays from
  the supplied SVG. Four extra sprays extend the tree on wide screens.
- Rebuilt the editable Blender scene and GLB. Godot added one-key rest poses
  to unrelated clips, pinning the branch despite the authored keyframes.
  Exclude these tracks when playing concurrent Zen clips. Regression checks
  both branch and blossom rotation after all playing clips advance together.
- Gameplay regression passed. Inspected staged mobile ascent and web touch
  placement, plus motion on desktop. Telegram device review still pending.

## Checkpoint 23 - Forest continuity and cartoon outlines

- Extended the right forest floor from the fir bases to the near slope,
  above the meadow. Moving just the tree roots skewed the silhouettes and
  exposed orange wedges at dusk; that draft was not published.
- Player likes the original cartoon stone outline. Keep it unchanged and
  use a lighter line in the same hue for the rendered Zen landscape.
- Checked mobile ascent including sunset and night, browser rendering and
  gameplay regression. No gameplay or camera changes. Device review pending.

## Checkpoint 24 - Rooted grass and overlapping silhouettes

- Player reported jittering tufts and outlines disappearing across the sun.
  Replaced six rotating groups with open single and double peaks. The wind
  shader displaces vertices in proportion to height above the soil.
- Cloud, sun and ridge contours now travel with their parent geometry.
  Cloud pairs have separate depths; no reliance on contrast alone.
- Inspected portrait overlaps at 7, 10 and 14 stones and the night palette.
  Sampled one tuft over six seconds at 390x844: the base stayed at x=133
  while the upper stroke moved between x=136 and 142. Web portrait touch
  placement, desktop rendering and gameplay regression passed. Actual
  Telegram device and player feedback pending.

## Checkpoint 25 - Blossom outlines against Fuji

- The previous silhouette fix did not cover the pale sakura over the ridge.
  Added a slightly expanded ink backing behind each blossom group, sharing
  its wind joint. The pink discs cover internal edges within each group.
- Checked all 14 joint pairs in the exported GLB, inspected the portrait
  overlap at heights 10 and 11, and checked motion and wide layout in the
  web build. Gameplay regression passed. Actual Telegram review pending.

## Checkpoint 26 - Zen perfect hits, petals and pagoda

- Replaced the three overlapping Perfect labels and random Zen contact
  effects with a single outlined, hand-lettered PERFECT! +5, two pairs of
  sparks and two petals. Ordinary landings only get two short impact marks.
  No changes to physics, payout logic or the other two locations.
- The same notched, inked petal now falls from the animated blossom joints
  at lower density. Rebuilt the Blender scene with a separate dark silhouette
  behind the pagoda roofs, upper storey, columns and base.
- Gameplay regression passed, including one payout per height and clearing
  feedback on restart. Four automated 60 fps native drops gave four perfect
  hits and 24 total coins. Checked web touch placement at 390x844 and the
  wide view at 1024x690. Telegram device review pending.

## Checkpoint 27 - Perfect frame cost on Mac

- Report: the entire Mac game briefly stalls on a perfect placement.
  Replaced repeated glyph outlines, caps and shadows with ten animated
  regions of one imported SVG. Kept the per-letter wave and award timer.
- A fixed-step Mac Metal sample measured 230 calls without the effect;
  median calls during the effect went from 730 to 255. This is not a
  Telegram WebView benchmark. Gameplay regression and four perfect throws
  passed. The web build displayed the lettering and awarded six coins
  for the first centred drop. Mac Telegram confirmation still needed.

## Checkpoint 28 - Shared Telegram coins

- Decision: add the phone and Mac balances once, then use one wallet
  per verified Telegram ID across all locations. No change to scores.
- Worker /api/wallet uses D1 event receipts, batched writes and server
  boost prices. Apply server/wallet.sql before deploying this Worker.
  The legacy balance is client-reported, not independently verifiable;
  at most two positive imports per user. This is not an anti-cheat system.
- coin_wallet.gd keeps per-account unsent operations locally, retries
  the same IDs, polls every six seconds and on focus, and compensates
  a purchase when the boost can no longer be applied. Outside Telegram
  the game retains its local coins.dat behavior. Never clear game data
  before importing each device. Do not copy server balances into coins.dat.
- Passed gameplay regression, 9 Worker tests, local D1 emulation, two
  isolated browser saves (50+70, lost reply, purchase to 85), and replay
  of a 67-coin save after clearing test localStorage. D1 schema and Worker
  deployed. Live leaderboard 200; unsigned wallet request 401. Live signed
  migration must be confirmed by opening Telegram on both devices.

## Checkpoint 29 - Wallet lifecycle and Godot loading diagnosis

- Player confirmed equal balances. Removed six-second idle reads. Fetch on
  entry, return and reconnection; submit purchases and rewards during play.
  On hide send outstanding rewards via beacon, retain IDs until confirmed.
  Old data on a second idle screen updates on return, not in real time.
- Gameplay regression and 9 server tests passed. Two browser contexts with
  simulated Telegram: no calls over 13 seconds idle, resume read 120, spend
  35 on one and refocus the other to see 85. Hide during a placement sent
  the receipt, resume replayed it, total stayed 86.
- Diagnosis only, no loader changes: two Mac Chromium runs against the
  previous live release finished downloading index.wasm at 20.52 / 13.24 s;
  progress reached 100% at 20.55 / 13.28 s. Repeated launch reused the
  pack, but transferred the 9.58 MB engine again. Not a phone network trace.

## Checkpoint 30 - Reuse the web engine between launches

- The normal HTTP cache repeatedly downloaded the unchanged engine. Added
  tools/cache_web.mjs to the Web export process. It only changes the Godot
  preloader and its script URL, not gameplay, the wallet or external SDKs.
- Cache Storage keys are separate content hashes for the engine and pack.
  Hits are checked before use. Misses stream into Godot while the browser
  saves a copy. Denied storage falls back to fetching. Closing before the
  browser finishes its write may require another download.
- Local Chromium with HTTP caching disabled, separate windows: both files
  on first load, neither on reopen, pack only on game update, engine only
  after corrupting the saved engine, neither on subsequent reopen. Loading
  with storage denied worked. Checked canvas and touches at 390x844 and
  1024x690. Actual Telegram storage lifetime on iPhone still needs testing.

## Checkpoint 31 - Beyond Fuji, the bay and rice terraces

- Request: preserve the opening but let Fuji recede after 15-20 placements.
  This is a continuous coast, not a restoration of the rejected checkpoint 21.
- Kept the Blender garden and altitude lighting. Camera displacement reveals
  the water behind the ridge, then hills, a lit pagoda, mill and rice paddies.
  Custom Godot vector drawings in zen_coast.gd, zen_junk.gd and zen_pagoda.gd
  keep moving independently of the climb. No changes to physics or other skins.
- Checked simulated camera heights 0-120 and return to 0 at 390x844 and
  1024x690, plus a 24-second accelerated portrait capture from 13 to 100.
  Gameplay regression passed. Local release tested for browser startup and
  touch with external SDKs mocked. Engine unchanged, cache_web applied.
  Not a manual 100-stone run. Player verdict and Telegram device performance pending.

## Checkpoint 32 - Temple slope and surf

- Player marked the pine bases at height 80 and stacked glints at height 59.
  Bury each pine behind the downhill edge of the same sampled hill. Spread
  moonlight evenly on the open sea and fade it as land blocks the reflection.
  Ordinary ripples also keep clear of the surf.
- Simulated heights including 59 and 80 at 428x800 and 1024x690, tested
  gameplay and Web startup. Farmer redesigns are for review, not for release.

## Checkpoint 33 - First farmer design, three coats

- Player settled on design 01 only: conical hat, shaded face, pale scarf.
  zen_planter.gd draws that silhouette in vermilion, indigo and golden yellow.
  The three planting cycles are staggered. Use terraces 1-3 instead of 1, 3,
  4 so the nearest worker is above the boost buttons.
- Reviewed simulated climb at 428x800 and 1024x690, including 80 and 100,
  plus a 6 s capture at height 88. Gameplay regression and Web startup passed.
  Phone performance and user verdict pending.

## Checkpoint 34 - Beyond the terraces, Zen 100-300

- Preserve the original climb through 100. Move the terraces down through
  117 while the bamboo valley arrives behind them. The crafts village at 130
  becomes the lantern festival at 160. Autumn falls and the monastery at
  190 lead into winter springs at 220 and the sky gates at 250. The dragon
  appears above 270. After 300 the animated sunrise stays; no gameplay cap.
- zen_ascent.gd switches artwork by camera height. The shared sky controls
  dusk, moonlight and dawn; hidden landscapes skip painting. No physics edits.
- Gameplay regression and tools/test_zen_ascent.gd passed. Checked simulated
  camera positions through 310 and reset on portrait and desktop; recorded
  a 50-second accelerated 428x800 capture. Not a manual 300-stone run.
  Local Web launch and tap checked with external SDKs mocked, cache_web
  applied, engine unchanged. Telegram device performance and verdict pending.

## Checkpoint 35 - Continuous motion across the village and sky

- Player spotted a self-driving cart, pop-in of the festival and sky objects,
  and maples switching colour during zoom. Keep objects present or bring them
  into frame by motion and occlusion rather than fading or growing in place.
- Hitched an animated donkey to the cart. Keep the garland and walkers with
  the village during daylight, light the lamps at dusk, launch paper lanterns
  behind the ridge. Maples alternate by row index, not camera position.
  Full-size kites lift from behind the clouds; dragon starts offscreen on
  each climb and reverses only after the tail passes the far edge.
- Gameplay and Zen transition tests passed. Reviewed simulated climb on
  portrait and wide layouts, recorded a 31 s selection at 428x800. Web
  startup and tap checked with SDK mocks. Telegram device verdict pending.

## Checkpoint 36 - Autumn canopy at the screen edge

- On a 428x800 camera pass near 212 stones, the next maple was culled
  while its outer leaves still overlapped the visible tree. Increased
  zen_autumn.gd's draw margin from 100 to 180 for branch reach and wind.
- Matched before/after frames on a simulated 202-220 climb. The abrupt
  loss of foliage no longer occurs. Gameplay, transitions and local Web
  startup/tap passed. Not tested on a physical Telegram device.
