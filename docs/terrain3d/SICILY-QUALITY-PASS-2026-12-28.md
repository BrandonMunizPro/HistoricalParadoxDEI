> Current status, 29 December: this is a historical donor-build record. The actual original POC Sicily integration is now implemented in commit 8c4b7cab; user approval remains open. See [the current checkpoint](RESUME.md) and [POC review evidence](POC-SICILY-REVIEW.md).

# Sicily quality pass - 28 December 2026

Sicily is the first region in the renewed POC-quality migration. This pass keeps
the accepted native Terrain3D/ocean pipeline and corrects two concrete differences
from the original POC: regional woodland shadows and excessive inland cliff
material. It is not whole-island implementation or user approval.

## References and witnesses

Original reference: `.\godot-prototype\run.ps1 -View etna`.
Native reference and destination: `.\Open-Continuous-Campaign.cmd`.
No new launcher or visible original-renderer fallback is added.

The new diagnostic camera catalog has eight poses: Etna's original 22 km preset,
Taormina rocky shore, Giardini Naxos sandy shore, Catana, Akragas, Lilybaeum,
Panormus and the Sicily interior. All use the same original absolute camera,
1600x900 viewport, D3D12 and RTX 3060. These are samples, not a complete island
perimeter/settlement/contact survey. Original cyan water overlays crossing land
are inherited defects and are not copied into the native map.

Evidence root:
`godot-prototype/evidence/terrain3d/sicily-quality-2026-12-28/v1/`.
The phases are original, native-before, native-after (lighting only) and
native-ground (combined lighting and coarse-material correction). The capture tool
refuses to overwrite an existing phase. Earlier audit images and frozen native
terrain derivatives/manifests are preserved.

## Production changes

`campaign_sicily_lighting.gd` uses the existing source sun direction and shadow
biases on the existing native Sicily sun. Shadow range follows the POC rule
`clamp(distance_km * 1.6, 3, 360) * 1000` metres, replacing the fixed 6000 m range.
At an 8 km regional view the range is 12,800 m; the former range excluded much of
the visible woodland from shadows. Akragas's lighting-only GPU comparison restores
visible tree shadow mass. Accepted native energy/color/environment and the ocean
implementation remain intact. Source sun and all other regions are unmodified.

`campaign_sicily_ground.gd` changes only the active Sicily coarse material's native
automatic grass/cliff blend. The demo's .05 height reduction makes even flat
1000 m ground half cliff and flat 2000 m ground entirely cliff. The paired interior
view shows a conspicuous regular pale rock pattern absent from the POC.
The inland correction disables that height reduction and derives the slope
parameter from the POC's .30 rock-slope endpoint: `1 / (2 * .30)`. It retains the
native PBR textures. When the Etna landmark is active, its parent retains the
original .05 / .45 blend too, protecting both the established volcanic rock
treatment and the patch join. Original Etna and accepted fine-coast materials
always retain their source .05 height reduction and .45 slope setting.

The initial coarse-only revision increased Etna's appearance boundary; a second
attempt applied the inland rule to the landmark and exposed green summit patches.
Both are retained diagnostic images, not visual acceptance. The final guard
preserves Etna's own material rather than treating its volcano like inland forest.

Both adapters run in the existing native owner's camera synchronization, after
shared native source selection. They neither change nor regenerate source height,
control or color maps, asset files, native manifests, geographic identities or
save state. The retirement correction in `campaign_fine_stream.gd` clears native
instance batches before removing their region, fixing the reproduced resource
retirement failure. This is a lighting/material pass; it does not repair the coarse
shoreline's geometric stair steps.

## Completed verification

[Open the final comparison gallery](../../godot-prototype/evidence/terrain3d/sicily-quality-2026-12-28/v1/comparison-v2.html).
Each of eight locations shows original, native-before, lighting-only and final
views. The final Etna view uses protected revision 3; the earlier two material
attempts remain diagnostic files. All 34 captures across the full and targeted
phases reached readiness and all completed processes exited 0. Readiness alone
is not visual parity or lifecycle acceptance.

| Check | Result | Evidence under Terrain3D evidence root |
| --- | --- | --- |
| Lighting conversion/isolation | 38 checks pass | `sicily-lighting/2026-12-28T11-08-33/validation.json` |
| Fine coast -> coarse interior retirement | 20 GPU checks pass; zero sampled source error | `sicily-fine-retirement/2026-12-28T11-21-27/validation.json` |
| Final shared-fine travel | 58 GPU checks pass; zero source error/switches, >=7,156 visible instances, four-tile maximum, six publications, persistent owner | `shared-fine-stream/2026-12-28T11-31-52/validation.json` |
| Final matched capture audit | 373 checks pass; eight matched locations; zero position/FOV error; max basis error 1.7763568394002505e-15; equal before/after native ground/query samples | `sicily-quality-2026-12-28/v1/capture-audit-v2.json` |
| Frozen data/ocean preservation | 45 initial native/source/ocean hashes unchanged | `sicily-quality-2026-12-28/v1/frozen-inputs.json` and final audit |
| Identity census | 15 source/native presentation records match ID/name/coordinates/status, including two approved anchors | `sicily-quality-2026-12-28/v1/settlement-census.json` |
| Final immutable receipt | 149 SHA-256 bindings, four passing reports (38 / 20 / 373 / 58), zero failures | `sicily-quality-2026-12-28/v1/receipt-v2.json` |

Verify the final bindings from repository root:

`node godot-prototype/tools/terrain3d-sicily-quality-receipt.mjs --verify`

The earlier shared-fine run at 11:25:47 precedes the final Etna guard; the 11:31:52
report above is the rerun against the final production code. All evidence remains
in the local workspace; this pass did not commit or push source/evidence.

Before/lighting/first-ground runs contain 98 shutdown-time null-mesh errors after
the final capture; consoles also reported leaked instance dependencies and 49
storage buffers. Complete scene retirement alone did not fix them. Clearing
native instance batches before region removal closes the reproduced retirement
route: the targeted retirement, final Etna and final travel logs show no such
errors/leaks. The final travel console tail is retained as well as its engine log.
Known sandbox certificate-store startup errors and source-image export warnings
remain, separately from passing functional checks. Broader lifecycle certification
is still open. Earlier failed/visually rejected records are not overwritten or
counted as visual acceptance.

## Image inspection findings

| Witness | Result and remaining difference |
| --- | --- |
| Etna | Original volcanic material retained with POC sun/shadows; repaired geometric perimeter retained. Coarse coast and prominent distant label remain. |
| Taormina rocky shore | Native PBR cliffs, beaches, detailed tree models and ocean retained; source sun restores longer shadows. This is the accepted fine pipeline, not proof of all Sicily cliffs. |
| Giardini sandy shore | Native sandy/rocky grading and fine terrain retained; woodland shadows read more clearly. Water animation/specular phases differ across captures. |
| Catana | Original city layout remains recognizable; source identity intact. Coarse angular shore and exact building/port contacts still require work. |
| Akragas | Woodland shadow mass restored. Coarse island outline and missing regional beach/surf grading remain. |
| Lilybaeum | Woodland shadow mass restored. Peninsula edge remains coarse; regional water has wave facets. Do not copy POC cyan inland overlays. |
| Panormus | Darker connected canopy/shadow mass is closer to POC; angular regional shore remains. |
| Interior | Conspicuous repeated pale cliff rows removed from the sampled wooded slope; original tree anchors remain. Native ground/lighting color still differs from POC. |

These are inspected starting poses, not an all-angle performance/contact or
whole-island visual certificate. No region approval is inferred from technical
checks or these findings.

## Remaining Sicily work

Inspect final combined images before accepting either visual correction. Then
refine the coarse island coastline from source geometry under a new terrain
derivative revision, preserve source-aligned sandy/rocky transitions and test all
neighbor/fine seams. Complete the settlement/reference census, building and port
contacts, picking, arbitrary orbit/travel and measured performance. Regional
8 km water also shows coarse wave facets in the west/south; preserve the accepted
close ocean while reviewing that LOD separately. Broader lifecycle certification
remains separate from the tested retirement route. Sicily's whole-region
Implemented and Approved columns remain open in the regional tracker.
