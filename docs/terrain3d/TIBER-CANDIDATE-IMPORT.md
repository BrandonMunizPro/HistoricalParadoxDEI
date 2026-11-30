# Bounded Tiber terrain candidate importer

23 November 2026. `tools/terrain3d-import-tiber-candidate.gd` creates diagnostic
outputs only in `.runtime/terrain3d/tiber-candidate`. It does not overwrite the
Roma fixture, planned pilot manifest, source terrain or validation records.
Accepted campaign terrain revision remains null and publication eligibility false.

`--budget` computes a conservative projected rectangle around the proposed pilot
bounds plus one whole native guard region. The exact budget is **575 regions**
of 256 pixels at **8 metre spacing**, **37,683,200 height samples**, **150,732,800
height bytes**, **452,198,400 raw height/control/color bytes** (431.25 MiB), and a
provisional **904,396,800-byte CPU/GPU copy allowance** (862.5 MiB). One temporary
height image is 262,144 bytes. This allowance excludes the existing campaign and
is not a measured native allocation bound. Full-area generation is not enabled.

The only import mode is `--max-regions=1`, selecting Roma's frame-origin native
region `(0,0)`. It requires a desktop GPU and `--building-test-no-save`, settles
the normal Roma campaign source view, then freezes its update loop. Every vertex
must have a delivered non-context regional source descriptor, the expected source
buffer size and finite underlying source cells. Heights are sampled through the
actual shared derived legacy authority, retaining normal surface dispatch and
overlay policy. Context/backdrop readiness cannot satisfy the fine-source check.
Relevant source buffers, descriptors, policy scripts and the frame are recorded.

The importer refuses an existing candidate `regions` directory. It imports one
region, saves it, frees the imported Terrain3D owner and cold-loads a fresh owner;
it never reloads freshly imported active data in place. A 16-vertex-spaced grid
checks 256 saved vertex heights against the captured shared source. Source
authority, resident IDs and reveal state must remain unchanged. The descriptor
records sampling/import/wall time, Godot tracked static CPU memory and saved disk
bytes; GPU memory remains unmeasured.

Land classification is unknown, water and harbor surfaces are unprepared, native
neighbor seams are unvalidated, and the full pilot remains uncovered. A successful
bounded region is not a migrated campaign region. A larger importer needs explicit
source-coverage preparation outside the current Roma resident set, revision-safe
streaming/persistence and seam/contact/land validation before adoption.

```powershell
& C:/Users/brand/tools/godot/4.7.2-stable/Godot_v4.7.2-stable_win64_console.exe --headless --path godot-prototype --script res://tools/terrain3d-import-tiber-candidate.gd -- --budget
& C:/Users/brand/tools/godot/4.7.2-stable/Godot_v4.7.2-stable_win64_console.exe --path godot-prototype --script res://tools/terrain3d-import-tiber-candidate.gd -- --max-regions=1 --building-test-no-save
```

Budget: `.runtime/terrain3d/tiber-candidate/budget.json`. Candidate descriptor:
`.runtime/terrain3d/tiber-candidate/candidate-descriptor.json`. These are transient
diagnostic artifacts; the versioned checkpoint must retain the measured outcome.

## First bounded GPU execution

The Roma-origin region `(0,0)` completed with **65,536 source samples**, backed
throughout by finite `roma-local` height data. The actual shared derived legacy
authority supplied the imported heights, including its ordinary presentation and
dispatch policy. The source authority, residency and reveal-state guards passed.
Exactly one saved native region cold-loaded into a new owner; **256 vertex
comparisons** had **0 metres maximum error** against the captured source image.

Sampling took **6.035481 s**, native import/save **17.713 ms**, and total tool wall
time including campaign startup and cold validation **49.872757 s**. Godot tracked
static CPU memory was **1,874,020,842 bytes before sampling**, **1,877,431,608 bytes
after**, with **1,886,917,050 bytes peak**. These are CPU accounting figures and do
not measure GPU residency. The saved region file is **225,858 bytes**. Imported
heights range from **32.858158 to 87.495358 metres**.

A naive linear sampling estimate for all 575 regions is **3,470.402 seconds
(57.84 minutes)**, excluding additional source loading, native seam validation and
full-area persistence. It is not a full-run benchmark: other regions use different
source coverage/residency and may have different costs. No larger import ran.
Source sampling should be profiled/reduced or exported in controlled resumable
batches before the full area is attempted. The current tool intentionally refuses
reusing its output region directory and has no multi-region execution mode.

Final GPU log has no script/renderer errors. Existing source-image export warnings
remain; Terrain3D also warned that its default unsaved assets cannot free editor
textures. Neither warning changes the height comparison result. Accepted campaign
revision remains null; land/water, neighbor seams, contact parity and publication
remain unvalidated.
