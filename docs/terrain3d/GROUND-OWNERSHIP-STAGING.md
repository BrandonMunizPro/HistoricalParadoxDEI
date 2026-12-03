# Private campaign ground ownership staging

30 November 2026. `terrain_campaign_viewport.gd.stage_ground_ownership` configures
an already staged inactive view using explicit source group names, a metre
rectangle and a copied binary image. `terrain_campaign_ground_stage.gd` applies
the same complementary ownership to native terrain and reviewed legacy ground.
Legacy ground remains outside native ownership and inside explicit mask holes.
Native material and asset managers are isolated before scene initialization,
including stock diagnostic scenes and cold candidate bundles.

The complete ground source census and the original global-kilometre mesh frame
must remain valid. Callback publication fixtures, manual actor replacements and
scheduled actor replacements reapply clipping before adoption. Missing or moved
ground rejects an update while retaining the previous renderer. Source shaders
are preserved. An authority/origin mismatch invalidates readiness; mask integrity
is checked at publication handoff rather than through per-frame GPU readback.

Dedicated fixture **22 GPU checks passed**, including callback/manual/scheduled
replacement, uniform updates, missing/moved-source rejection, rollback and
concurrent stock-preview isolation. Log
`.runtime/terrain3d/ground-stage-preview-isolation.log`, evidence
`godot-prototype/evidence/terrain3d/m0c-ground-stage.json`. Earlier independent
coverage fixture checked all 65,536 pixels in native-only, legacy-only and
combined renders, including holes and exterior.

Actual Roma guard/ground/ocean run **127 GPU checks passed** with **413 actors /
33,045 instances**, **14 ground roots**, original ocean/history/coastal bindings
and **1,066** exact native crop transforms. Original source renderer, 35 anchor
heights and monotonic origin restoration were retained; no publication or saves.
Log `.runtime/terrain3d/ground-ocean-guard-campaign-v4.log`. This run precedes later
ImmediateMesh/inland-water support, which has its own fixtures and pending actual
hydrology integration run recorded in `RESUME.md`.

The captured actual Roma rectangle has an obvious material edge. Physical/visual
seam parity is unaccepted. The explicit private rectangle is not an accepted
regional coverage manifest. Full pilot terrain, far overlays, coasts/rivers/
harbors, terrain contact, feature/save/streaming/performance and live cutover
still require acceptance. Production native owner coverage remains false.
