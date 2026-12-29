# Sicily vegetation refinement

User request, 29 December 2026: replace the low-quality vegetation on Sicily
with plugin vegetation in the original POC. Launch remains
`.\godot-prototype\run.ps1 -View etna`.

The implemented refinement uses Terrain3D's actual native instancer on the
persistent Sicily parent terrain. The plugin provides the instancing system;
tree models come from the project's existing licensed regional vegetation and
generated tree assets. This checkout does not contain plugin-bundled tree models.

Original ready/visible scenery uploads supply tree species, X/Z, scale and tint.
The shared rendered-surface authority supplies root height. Only owned Sicily
tree instances are hidden after native publication; rocks, other regions and
settlement layouts retain their original source. Source cards are restored when
their native batch is retired or the integration shuts down.

Close trees use full 3D meshes, including the regional olive and pine models.
Olive surfaces are merged from 94 submeshes into five matching material groups.
The middle LOD reads the authored reduced triangle sets. Regional groves use
3D trees within 35 km, retaining their original 24-tree population and offsets.
Grove meshes compact referenced vertices and retain complete sampled leaf cards;
the original woody silhouette remains. Source tangent-plane shear is preserved.
Directional atlas LODs retain canopy density farther away, with original custom
bounds converted to metres. Native buffers live on the persistent
parent, while their heights follow shared fine publications.

The first v22 graphics attempt exposed noncontiguous mesh-slot registration;
Terrain3D rejects sparse mesh IDs. Corrected candidate v23 registers contiguous
native slots and caches species/grove mappings. The v23 run exposed exhaustion
of the shader instance-parameter buffer: native spatial cells inherited an
unneeded original per-node reveal parameter. Candidate v24 replaces it with a
regular material uniform; native batches only promote fully revealed sources.
Candidate v25 extends actual 3D geometry to regional groves at normal campaign
zoom; a purely native transfer of the old regional cards did not improve the
Etna view sufficiently. Its graphics run also checks static-clock and political
presentation controls.
Earlier failed diagnostics are retained and are not acceptance evidence. The
earlier graphics records describe their recorded candidate only.

Candidate v25's six captures have been inspected. Close views show 3D crowns/
trunks and rooted placement alongside the retained original cliff/coast
presentation. Its 184,253 functional assertions passed, but the portable seal
refused 764 scene-tree errors when a retired source still reported visible.
The report is retained as unsealed diagnostic evidence. Candidate v26 explicitly
checks tree membership/deferred deletion and immediately reconciles shared fine
publications. Detached, queued and freed-source regression cases pass headlessly.
The actual-boot v26 rerun passed and its portable receipt seals and re-verifies.

## Verified result

**Implemented; user approval pending.** Candidate v26 passed **184,253/184,253**
functional assertions in the actual original `campaign_boot.tscn`, exited 0 and
has no additional engine/shader/script/scene-tree/cleanup errors beyond the known
certificate/source-image warnings. [Portable receipt: 193 inputs](../../godot-prototype/evidence/terrain3d/poc-sicily-vegetation/2026-12-29T12-39-56/receipt-v2/receipt.json).

| Original camera view | Native original anchors | FPS |
| --- | ---: | ---: |
| Etna, 22 km | 16,598 | 27 |
| Taormina, 1.4 km | 6,875 | 21 |
| Woodland, 0.65 km | 11,731 | 19 |
| Woodland orbit | 11,731 | 19 |
| Regional, 80 km | 4,296 groves | 16 |
| Return to woodland | 9,049 | 18 |

Review the [close woodland](../../godot-prototype/evidence/terrain3d/poc-sicily-vegetation/2026-12-29T12-39-56/woodland-close.png),
[Etna](../../godot-prototype/evidence/terrain3d/poc-sicily-vegetation/2026-12-39-56/etna.png)
and [Taormina](../../godot-prototype/evidence/terrain3d/poc-sicily-vegetation/2026-12-39-56/taormina.png).
Assertions verify actual native region instance groups, hidden source counts,
Sicily ownership, exact source X/Z, shared root heights, LOD levels, live original
camera/world, unchanged state/inventories, Roma/Calabria original providers, four
fine tiles, frozen-clock behavior and political visibility. The focused headless
lifecycle test rejects detached, queued and freed sources before global access.

Measurements are 1600x900 RTX3060/D3D12 with Dummy audio. The cold native vegetation
tick peaked at 360.114 ms; creation/refresh can hitch. FPS parity is not claimed.
Far views retain directional atlas LODs. v26 is a scoped development candidate;
its whole-region implementation/approval/publication flags remain false. The
unchanged v21 terrain/water receipt separately re-verifies all 236 inputs.

Next is user review in `.\godot-prototype\run.ps1 -View etna`. Keep Approved open
until the user explicitly accepts the result.
