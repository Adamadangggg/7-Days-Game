# Traveler — 2D Character Asset Pack (Godot 4.x)

A production-ready 2D character set built from the uploaded traveler reference
sheet: black messy hair, thick beard, featureless face, long dark coat, scarf,
belt and pouches, dark trousers and boots.

**46 frames · 8 animations · transparent RGBA · uniform 384×432 canvas**

![Traveler](previews/character_preview.png)

---

## Contents

```
characters/traveler/
├─ animations/
│  ├─ idle/idle_00.png … idle_07.png        (8)
│  ├─ walk/walk_00.png … walk_07.png        (8)
│  ├─ run/run_00.png … run_07.png           (8)
│  ├─ jump/jump_00.png … jump_05.png        (6)
│  ├─ fall/fall_00.png … fall_03.png        (4)
│  ├─ land/land_00.png … land_02.png        (3)
│  ├─ hurt/hurt_00.png … hurt_02.png        (3)
│  └─ death/death_00.png … death_05.png     (6)
├─ spritesheets/
│  ├─ traveler_idle.png        (8 × 384 × 432)
│  ├─ traveler_walk.png
│  ├─ traveler_run.png
│  ├─ traveler_jump.png
│  ├─ traveler_fall.png
│  ├─ traveler_land.png
│  ├─ traveler_hurt.png
│  └─ traveler_death.png
├─ previews/
│  ├─ character_preview.png
│  ├─ animation_preview.png
│  ├─ asset_sheet_preview.png
│  └─ gameplay_preview.png
├─ data/
│  └─ traveler_animations.json
├─ scripts/
│  └─ traveler_animation_controller.gd
├─ traveler_frames.tres          ← ready-made SpriteFrames resource
└─ README.md
```

The repository root is also a minimal Godot project (`project.godot`) with a
playable demo at `test/traveler_test.tscn`.

---

## Animation table

| Animation | Frames | FPS | Loop | Used for |
|-----------|-------:|----:|:----:|----------|
| `idle`    | 8 | 5  | yes | standing breathing |
| `walk`    | 8 | 8  | yes | normal movement |
| `run`     | 8 | 12 | yes | sprinting |
| `jump`    | 6 | 10 | no  | take-off / rising |
| `fall`    | 4 | 8  | no  | airborne descent |
| `land`    | 3 | 10 | no  | touch-down squash |
| `hurt`    | 3 | 10 | no  | damage reaction |
| `death`   | 6 | 8  | no  | collapse (holds last frame) |

The FPS values are authored defaults — change `speed` on the animation in the
`SpriteFrames` resource to retime without touching the art.

---

## Technical specification

| Property | Value |
|---|---|
| Frame size | **384 × 432 px** (all frames) |
| Colour | 32-bit RGBA, straight alpha, transparent background |
| Pivot | **(192, 400)** |
| Feet baseline | **y = 400** for grounded animations |
| Sprite sheets | horizontal strips, frames left → right |
| Native authoring scale | ~192 × 216, delivered at 2× |

Every frame shares the same canvas, pivot and scale, so frames never jump or
resize when swapped. Grounded animations keep their feet on y = 400; airborne
frames (`jump`, `fall`) keep the authored body offset above that line.

In Godot, place the `AnimatedSprite2D` so that its **offset is `(0, -184)`**
with `centered = true`: that moves the 384×432 texture so the pivot
(192, 400) sits exactly on the node origin, i.e. the feet.

---

## Using the pack

### Option A — open the included demo

1. Open `project.godot` in **Godot 4.3 or newer**.
2. Press **F5**. The test scene loads with the traveler on a floor.
3. Controls: **A/D or ←/→** move, **Shift** run, **Space** jump,
   **H** hurt, **K** death, **R** respawn.

### Option B — drop it into an existing project

1. Copy `characters/traveler/` into your project (keep the folder name so the
   `res://` paths inside `traveler_frames.tres` and the JSON stay valid).
2. Add an `AnimatedSprite2D` to your character and set
   **Sprite Frames → Load → `traveler_frames.tres`**.
3. Set the texture filter to **Nearest** for crisp pixels
   (Project Settings → Rendering → Textures → Canvas Textures → Default Texture
   Filter = Nearest, id `0`).

### Manual animation control

```gdscript
@onready var anim: TravelerAnimationController = $Animation

anim.play_idle()
anim.play_walk()
anim.play_run()
anim.play_jump()
anim.play_fall()
anim.play_land()
anim.play_hurt()
anim.play_death()
anim.reset()
anim.set_facing(-1)     # flip_h, keeps facing state
```

`play_*` calls are idempotent: asking for the animation that is already playing
does not restart it, so it is safe to call them every frame.

---

## Animation controller

`scripts/traveler_animation_controller.gd` (`class_name TravelerAnimationController`)
is an optional drop-in driver. Add it as a child of your `CharacterBody2D`,
assign `sprite` and `body`, and it will:

- pick `idle` / `walk` / `run` from horizontal velocity,
- pick `jump` while rising and `fall` while descending,
- play `land` once on touch-down, then resume locomotion,
- expose `play_hurt()` and `play_death()` (death holds its final frame and locks
  all further state changes until `reset()`),
- flip the sprite from movement direction,
- never restart an animation that is already playing.

Exports:

| Export | Default | Meaning |
|---|---|---|
| `sprite` | auto | `AnimatedSprite2D` to drive |
| `body` | parent | `CharacterBody2D` to read motion from |
| `auto_process` | `true` | disable for a custom state machine |
| `walk_threshold` | `10.0` | min horizontal speed for `walk` |
| `run_threshold` | `140.0` | min horizontal speed for `run` |

Signals: `animation_finished(animation)`, `state_changed(state)`.

If you use your own state machine, disable `auto_process` and call the `play_*`
methods directly — the controller still handles the one-shot → idle transition
on `animation_finished`.

---

## Data file

`data/traveler_animations.json` mirrors the SpriteFrames resource:

```json
{
  "character": "traveler",
  "godot_version": "4.x",
  "frame_size": [384, 432],
  "pivot": [192, 400],
  "baseline": 400,
  "scale": 2,
  "animations": {
    "idle": {
      "frames": 8,
      "fps": 5,
      "loop": true,
      "files": ["res://characters/traveler/animations/idle/idle_00.png", "…"],
      "sheet": "res://characters/traveler/spritesheets/traveler_idle.png"
    }
  }
}
```

It is handy for tooling: generating import settings, building atlas data, or
loading animations at runtime from a custom resource.

---

## Sprite sheet slicing

Each sheet is a plain horizontal strip with no padding:

- frame width = 384, frame height = 432
- `hframes = frame_count`, `vframes = 1`

Example importer config: AtlasTexture region `(i * 384, 0, 384, 432)` for frame
`i`. The individual PNGs under `animations/` are the same pixels, so either
workflow produces identical results.

---

## How the frames were produced

The uploaded reference sheet (1536 × 1024) contains 7 poses for each of idle,
run, walk and jump, plus crouch / attack / hurt poses. The pack was built from
that sheet, **not** re-generated by an image model, to preserve the character's
identity exactly:

- Every pose was cut out from the sheet, decontaminated against the light
  background, cleaned of label boxes and bright fringe, then aligned on a
  common canvas and feet baseline.
- `idle` and `walk` use the 7 authored keys plus one 50 % cross-dissolve
  in-between placed at the lowest-motion gap (the source has 7 frames per
  cycle; this reaches the requested 8 without duplicated art).
- `run` uses the 7 authored keys plus one subtly leaned in-between frame at the
  lowest-motion seam.
- `jump`, `land` and `hurt` use the authored poses directly.
- `fall` extends the authored airborne poses with a small drift rotation.
- `death` is staged from the authored hurt / crouch poses, with the final two
  frames progressively tipped forward to a collapsed, head-down pose.

`idle` frame 1 of the source sheet has a genuine defect — the checkerboard shows
through the shins. That area was reconstructed from a per-pixel median plate of
the aligned idle cycle, so the recovered trousers/boots match the surrounding
design instead of being painted by hand.

Because the reference is only ~210 px tall per figure, the delivered 384 × 432
frames are a 2× upscale (premultiplied, cubic, chroma-denoised). This keeps the
original silhouette and palette while meeting the requested uniform frame size.

---

## Quality control performed

- All 46 frames verified as RGBA PNGs at exactly 384 × 432.
- Feet baseline verified at y = 400 for every grounded frame.
- Frame counts verified against the spec (8/8/8/6/4/3/3/6).
- Loop cycles inspected end-to-start; in-between frames placed at the
  lowest-motion seam to avoid visible pops.
- One-shot animations checked for correct first/last poses.
- Bright background fringe, label remnants and isolated alpha islands removed.
- JSON frame lists checked against the files on disk.

### Known limitations

- The source art is AI-generated and low-resolution; fine details (belt
  hardware, boot laces) soften at 2×. The pack keeps the original look rather
  than inventing new detail.
- The reference sheet has no dedicated death pose, so `death` is a staged
  collapse rather than a fully authored animation.
- The included demo was imported and run in **Godot 4.3** (headless state test
  plus a rendered frame): the SpriteFrames resource loads all eight animations,
  the player idles, jumps, lands, takes damage and dies correctly. Open the
  project once with your own Godot version to regenerate the import cache if
  needed.

---

## License / usage

The character design originates from the reference image supplied by the
project owner. You are responsible for holding the rights to that artwork.
The scripts, scene, JSON and preview layouts in this pack may be used and
modified freely within your project.
