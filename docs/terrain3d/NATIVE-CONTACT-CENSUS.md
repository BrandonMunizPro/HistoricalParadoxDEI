# Read-only native contact census

23 November 2026. This diagnostic compares actual campaign settlement anchors
with the saved local Roma Terrain3D fixture. It does not prepare production
building/farm/vegetation contacts or authorize a regional cutover.

`godot-prototype/tools/terrain-native-contact-census.gd` loads the normal campaign
with development-save writes disabled, settles the Roma 1.5 km source view and
freezes its update loop. It reads the pilot's required approved, focus and
presentation IDs and includes any additional runtime anchors inside the proposed
pilot bounds. Missing IDs remain explicit failures. Research-only records and
their coordinate uncertainty are outside this anchor diagnostic.

The tool cold-loads `terrain3d_roma.tscn` and creates a private sampling authority
bound to its native provider and geographic frame. It does not replace the live
campaign authority, publish a migration manifest, change source contact plans or
modify terrain files. Land classification remains unknown because this local
fixture does not supply a validated land/water callback. It records native
height/normal availability, legacy height and their difference at each anchor.
Outside-coverage samples remain unavailable; legacy heights never replace them.

The JSON fingerprints the saved region resources, native height/manifest inputs,
pilot planning input and relevant implementation files. It records source
authority snapshots before/after, the native scene's diagnostic authority and
engine version. The saved preview's internal diagnostic revision is distinct
from an accepted campaign terrain revision, which remains null.

Run with the desktop GPU and `-- --building-test-no-save`:

```powershell
& C:/Users/brand/tools/godot/4.7.2-stable/Godot_v4.7.2-stable_win64_console.exe --path godot-prototype --log-file C:/Users/brand/HistoricalGame/.runtime/terrain3d/native-contact-census.log --script res://tools/terrain-native-contact-census.gd -- --building-test-no-save
```

Headless or missing no-save arguments reject before fixture/evidence creation.
Retained evidence: `godot-prototype/evidence/terrain3d/native-contact-census.json`.
`auditCompleted` describes diagnostic completion, not contact parity or migration
eligibility. Full-extent coverage, land classification, contact parity and
publication eligibility are explicitly unvalidated.

Initial actual GPU census completed with all six required IDs found and no
additional runtime anchors inside the pilot work bounds. Saved native coverage
contains Roma's anchor only. Ostia, Aricia, Diana at Nemi, Tusculum and Lanuvium
are outside it. Roma's sampled native height differed from the current campaign
height by approximately 0.000566 metres; this single anchor comparison proves
neither foundation contact nor surrounding coverage. Five missing native anchor
areas are a concrete blocker to treating the current local fixture as the pilot
terrain bundle. The saved fixture contains four active native regions; the
region-resource fingerprint is recorded in the JSON. Accepted campaign terrain
revision remains null. Land/water classification remains unknown.

The final GPU run exited 0 with `auditCompleted=true`, no missing runtime IDs,
one ready anchor and five out-of-coverage anchors. Source authority snapshots
were identical before/after (publication revision 0, no published regions).
The source frame is anchored at 13.5 E / 41.5 N while the saved native frame is
12.491258174555 E / 41.889976986485 N. That difference still requires coherent
campaign-origin staging before viewport integration. The native preview's own
diagnostic authority records revision 1; this is not an accepted campaign revision.
The final log has no script/renderer errors; existing source-image export warnings
remain. The tool's unsupported headless invocation rejected before evidence
creation; the canonical JSON comes from the desktop GPU run.

The next integration needs one private candidate context for building foundation
samples, farm surface/crop/fence regeneration and native foliage owner batches.
Do not temporarily publish a native authority to obtain candidate heights: that
invalidates live consumer caches and asynchronous work. Do not merely offset actor
roots: farm vertices and instance buffers contain baked contact heights. Candidate
resources must retain the source/frame/terrain revision binding and reject before
handoff if any changes. Publication must atomically switch the prepared visual
surface, those resources and the live authority only after the existing manifest
and feature gates pass. A failed preparation must leave the prior campaign intact.
