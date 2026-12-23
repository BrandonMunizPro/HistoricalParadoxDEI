# Original POC versus continuous native map: 22 December 2026

23 December follow-up: [Etna's exposed perimeter gap is repaired](ETNA-PERIMETER-REPAIR.md),
with new before/after and GPU evidence. The audit below remains the recorded
pre-repair state; the other visual findings remain open.

**Result: the current native map is not yet a visual match for the original POC.**
The coverage milestones remain implemented, but their passing source/routing
checks did not establish visual equivalence. This audit found visible differences
at the review locations. No production renderer, terrain asset, manifest, settlement
identity or save was changed during the comparison.

Open the [side-by-side gallery](../../godot-prototype/evidence/terrain3d/visual-parity-2026-12-22/matched-v2/comparison.html)
in a browser. It contains all 17 image pairs, full-resolution image links and
camera metadata. [Capture checks and SHA-256 bindings](../../godot-prototype/evidence/terrain3d/visual-parity-2026-12-22/matched-v2/capture-audit.json)
pass; `visualParityCertified` is deliberately false.

## What was actually compared

First ran the user's existing command, with screenshot/no-save/input-lock
arguments only: `./godot-prototype/run.ps1 -View etna`. The resulting
[original Etna screenshot](../../godot-prototype/evidence/terrain3d/visual-parity-2026-12-22/user-command-v1/godot-etna-user-poc.png)
and JSON retain that launcher's Vulkan/RTX 3060/1920x1080 result.

Then captured the same 17 geographic poses in the original `world.tscn` and the
existing continuous `campaign_native_owner.gd`, sequentially on D3D12, RTX 3060,
1600x900. Etna uses the production 22 km / 8 degree / 90 degree preset; the other
poses come from the versioned independent-review catalog. The original pass
prepares the original worldwide shoreline and settlement baselines, waits for
source readiness, and records its absolute camera position. The native pass uses
that position and orientation, rather than deriving a different eye height from
native ground. Both retain the campaign UI and use no-save/input-lock arguments.

Both GPU processes exited **0**. All **34 captures** reached their readiness
condition. All **17 pairs** pass the capture checks: identical GPU and viewport,
zero source-camera position error, zero native position error in metres, zero
FOV error, and maximum native basis error **0.0000000856006536764653**. Original
terrain and camera stayed hidden in every captured native view. Neither completed
log contains engine/script/shader/resource/RID/leak errors. Existing source-image
export warnings remain. These are capture checks, not visual acceptance tests.

An initial diagnostic skipped the reference launcher's worldwide coast baseline.
It was stopped and its partial images discarded. `original-capture.log` is the
aborted run, not acceptance evidence. Only `matched-v2` is the completed paired
audit. The capture tool refuses to overwrite an existing output directory; future
changes require a new evidence revision.

## Findings from inspecting every pair

The table describes the captured starting views, not every point in each region.
Recognizable layouts do not certify exact building contacts, regional boundaries,
complete countries or historical geographic accuracy.

| Review location | What carries over | Visible difference requiring attention |
| --- | --- | --- |
| Etna | Volcano position, dark upper mountain and greener lower ground | Obvious rectangular open seam around the detailed volcano patch; different summit silhouette; stepped coast; distant Akragas label is conspicuous. Source POC has a smoother cone. More native relief is not itself a defect, but the open seam is. |
| Thrace / Byzantium | Main headland, inlet and town position | Native shore is angular and stepped, lacks the POC's graded shore/surf band, and woodland reads as smaller isolated trees. |
| Illyria / Scodra | Town clearing, wooded patches and blue channel lines | Much weaker canopy/shadow mass and different ground texture. Some angular blue water lines already exist in the POC and persist here. |
| Istria / Nesactium | Town clearing, broad forest distribution and inlet at the bottom | Sparse-looking canopy/shadow treatment; inlet becomes a blocky rock cut rather than the smoother POC fringe. |
| Pontus / Heraclea | Town, coastal bend and forested headland | Stepped shore, strong repeated cliff texture, missing shallow-water/beach transition, visibly different ocean response. |
| Western Black Sea / Tomis | Town, open coastal plain and woodland patches | Rounded bays become large angular cuts; sandy fringe/surf is missing; woodland loses its dark mass. |
| Northwestern Black Sea / Olbia | Coastal town and broad wooded/open pattern | Jagged coarse shoreline, much weaker woodland appearance and different water/shore transition. |
| Crimea / Panticapaeum | Town, wooded surroundings and broad bay | POC's rounded coves become coarse angular facets; trees look smaller and less connected; sandy fringe is absent. |
| Caucasus / Dioscurias | Coastal town and surrounding woodland distribution | Broadly recognizable coast is visibly stepped with exposed generic cliff material; canopy/shadow mass and coastal transition differ. |
| Kerch-Pityus coastal join | Wooded slopes and open clearings | Large repeating pale rock rows on the right-hand slopes; forest reads as individual dots rather than the POC's dense, shadowed woodland. No sea visible in this starting view, so it does not validate the join's shoreline. |
| Aeolian / Lipari | Town and main island footprint | Obvious stepped perimeter and uniform cliff walls; woodland and shore treatment differ. POC has its own water/land artifacts. |
| Sardinia / Caralis | Coastal town, plain and northern channel | Coarse angular coast replaces the smoother graded fringe; woodland shading and ground material differ. |
| Corsica / Aleria | Town, river line and wooded/open pattern | Stepped coast, weak canopy/shadows, and a conspicuous rectangular change in ground appearance near the lower edge. |
| Malta / Melite | Town, coastal slope and wooded/open distribution | Large stair-step coast, uniform cliff edge and much weaker woodland/shadow mass. This preserves the original presentation's layout; it does not establish real-world Maltese ecology. |
| Crete / Knossos | Town clearing, wooded surroundings and coast direction | Smaller-looking isolated crowns, weak shadows, coarse shore and different ground/water response. |
| Macedonia / Philippi | Town and wooded hills | Dense POC woodland loses its visual mass; conspicuous repeating pale rock rows on the lower-right slope. |
| Close water / Pellaro, 2 km | Recognizable tree groupings, land edge and sandy shore; native close-water detail renders | Accepted native water is darker and uses a different wave/surf response. POC has a large incorrect-looking offshore land/water overlay. Do not copy that artifact or replace the approved native ocean merely to match pixels. This view is closer in landscape character than the coarse regional views. |

The POC itself contains cyan strips through land/vegetation, angular blue cuts,
and offshore land/water overlays in several images. They are inherited reference
defects, not visual requirements. Water phase and the native ocean's intentionally
flat distant LOD are also not evidence of missing terrain.

## What the source inspection explains, and what remains unproven

Regional parents use a 100 m native grid and inherited native PBR auto-texturing.
Their versioned source manifests describe coverage, not a full transfer of the
POC's coast refinement or environment shading. The original ground shader has
regional surface families and a continuous canopy-shading layer; the native
habitat adapter transfers only part of that material presentation. Thus source
height equality does not imply equal woodland, ground or shore appearance.

Lighting also differs: original sunlight is rotated (-28,-48,0), with a dynamic
shadow range of `clamp(distance*1.6,3,360)` km. The native regional scene uses
(-42,-30,0) and a fixed 6000 m shadow range, plus a different environment. At an
8 km view the source shadow range is 12.8 km. This is a concrete difference to
test when restoring woodland readability; it is not proof that lighting alone
explains every apparent crown-size/density difference.

The Etna screenshot proves an open rectangular seam, but its precise cause is
not yet established. Shared fine ownership already disables the old whole-patch
cutouts. Do not claim that toggling those flags alone fixes it. Inspect actual
published fine-mask coverage, source/parent heights and rendered triangle edges
at the four sides before changing authority or blending heights.

## Next concrete work

1. Reproduce and close Etna's open seam in the existing native owner, with actual
   resident fine/coarse ownership and ground/query agreement at its perimeter.
   Capture the same 22 km camera and closer side views before and after.
2. Restore regional shore shape and graded sandy/rocky transitions from the
   existing source coast data. A colour-only adjustment cannot repair a coarse
   geometric outline. Keep terrain, picking and scenery on the shared authority.
3. Verify metre-space light/shadow and canopy presentation at Istria and the
   coastal join; preserve tree anchors and bound the performance cost. Remove
   obvious repeating rock rows without changing regional height data.
4. Repeat these same poses under a new evidence revision, retain the before
   images, and inspect regional interiors and routes beyond the starting points.

No new geographic expansion should be substituted for these findings. Prior
coverage records remain valid for their stated scope; visual readiness is open.

Published audit/evidence commit: `cc68ef2d4a2a51cdf47023c5c478cb77e85af8ec`, pushed
to `origin/main` and independently confirmed against the remote SHA. Staged
verification passes 81 bound source/image/metadata files with zero failures;
all 17 pairs also match pitch, yaw, distance, FOV and near/far scalars at 0.00001
tolerance. The following publication checkpoint changes documentation only.
