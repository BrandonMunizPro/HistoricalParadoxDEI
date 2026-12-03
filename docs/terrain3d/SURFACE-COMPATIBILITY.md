# Private native surface and lighting compatibility

30 November 2026. These are private staging bridges for the Tiber pilot, not
regional publication or final visual acceptance.

`terrain_native_surface_skin.gd` preserves generated Terrain3D PBR and copies
the reviewed source masks and political helpers into its fragment shader. Its
source shader, dependencies, native shader and coordinate frame are validated;
the compositor restricts this opt-in to Tiber ownership corners. Water rasters,
signed refined-coast distance, lake beds and near authored-ground exclusions
remain active. The native terrain retains the complementary ground ownership
mask through manual and scheduled actor replacement.

The native-surface GPU fixture previously passed **33 checks** in
`.runtime/terrain3d/native-surface-controller-borders.log`. In addition to masks,
natural/political restoration and live faction colors, it checks nonuniform
territory IDs: adjacent territories with the same controller have no border;
different controllers receive a border even with identical palette colors;
disabled borders remain hidden; live controller transfer removes the border
without rebuilding terrain. It does not prove source relief shading parity.

The full-startup Roma audit before lighting integration passed **159 GPU checks**,
exit 0, `.runtime/terrain3d/roma-native-surface-resume.log`. It preserves 14 ground
roots, four hydrology surfaces / 133,070 source vertices, all 1,253 coast chunks /
2,757,887 instances / 220,630,960 verified bytes without duplicate native instance
uploads, 1,066 native crop transforms and every approved anchor height. Earlier
`roma-native-surface-campaign.log` failed its final origin-restoration settling
bound. That timeout has not reproduced and is not diagnosed; timeout diagnostics
now report process state, producer revisions and pending queues. The readiness
bound remains 90 seconds. Captured images still show a rectangular material seam.

`terrain_campaign_lighting.gd` creates a private environment and directional sun.
The source environment and sun remain untouched. Shared sky/texture resources
are read only. `stage_lighting` disables reference-scene lighting only inside the
staged native view; live source settings synchronize each compositor tick. Fog,
AO and directional shadow lengths convert to metres. Exponential fog density and
height density convert inversely; depth-fog density retains its dimensionless
maximum opacity. This mode distinction follows the
[Godot Environment contract](https://docs.godotengine.org/en/latest/classes/class_environment.html#class-environment-property-fog-density).
Changed frames, replaced private environments and disposed nodes invalidate the
bridge. This does not certify arbitrary external writes or production coverage.

Lighting fixture **18 checks passed**, including a paired GPU scene under depth
and exponential fog. Both pairs have zero measured pixel error. Log
`.runtime/terrain3d/campaign-lighting-paired-fog-final.log`, evidence
`godot-prototype/evidence/terrain3d/m0c-campaign-lighting.json`. This scoped scene
uses matched plane/camera geometry and no shadow/AO acceptance. Ground staging
regression **25 GPU checks passed**, `lighting-ground-stage-regression.log`.

Final full-startup campaign lighting run **165 GPU checks passed**, exit 0,
`.runtime/terrain3d/roma-native-lighting-final.log`. This includes actual sun,
fog-depth/opacity, exposure and AO conversion plus the complete coast/ground/
hydrology/crop census above, shared frame and original-origin restoration.
Earlier 164-check lighting run predates the corrected depth-opacity conversion
and is superseded for that property. Both final images were inspected in
`.runtime/terrain3d/campaign-audits/run-1796055441-2236-198813247`. The native
patch retains an obvious material rectangle and lacks source road/ground
markings visible inside Roma. Source includes UI and differs in viewport size;
the pair is not a pixel-exact campaign comparison. Preserve that terrain paint
contribution next, then political relief shading and material/height/contact
seams. Full pilot coverage, water/harbor relationships, feature/save/streaming
and performance acceptance remain open. Normal startup remains legacy and no
region is live.

## Roma terrain paint follow-up

The missing roads were part of the existing `roma_landscape_mask` surface-color
block. Native skin now extracts that exact reviewed shader block and its source
mask, kilometre rectangle and photograph uniforms. It applies the original crop,
tilled, road and path response over native PBR before political tint. It does not
change vertex geometry, terrain queries or the source shader. This preserves
existing markings without introducing road actors or new geographic routes.

Updated fixture **41 GPU checks passed**, exit 0,
`.runtime/terrain3d/native-surface-roma-paint-v2.log`. Added coverage checks a
geographically aligned road stripe, untouched unpainted pixels, photograph
modulation, bounds moved outside the view, crop/tilled/path channels and in-place
texture clearing. Ground-stage regression **25 GPU checks passed**,
`paint-ground-stage-regression.log`.

Actual full-startup combined run **169 GPU checks passed**, exit 0,
`.runtime/terrain3d/roma-native-paint-campaign.log`. Initialized original paint
texture/bounds are retained. A frozen native capture with private paint bounds
cleared, then restored from source, measures **161,731 changed pixels** and mean
maximum-channel contribution **0.0035547065**; sampled native height is unchanged.
Inspected `native.png` and `native-without-paint.png` in
`.runtime/terrain3d/campaign-audits/run-1796056252-19660-207851671`: Roma road/path
markings are restored. This supersedes the missing-markings finding above; the
rectangular base-material boundary remains conspicuous. The full coastline,
hydrology, lighting, crops, source renderer, anchor heights and original-origin
restoration still pass. Final log has no script/shader/renderer errors; existing
image-export warnings remain. Contact, complete visual parity, streaming,
performance and publication are not accepted by these checks.

## Geographic material transition

`terrain_native_material_transition.gd` extracts reviewed source material
declarations and natural/political response, reconstructs geographic UVs, and
evaluates that response on native geometry in an explicit ownership-edge band.
Color, roughness, specular, normal response and AO blend toward native PBR inward.
The measured interior remains unchanged. No second ground mesh, transparency,
vertex displacement or ownership blending is added. Current opt-in accepts only
solid rectangular ownership and a positive width at most half its shorter side;
irregular masks reject rather than silently leaving hole edges untreated.

The source must be the actual resident tile material. The base material is a
template: in the verified Roma view its camera-distance uniform is 1000 km,
whereas `legacy-ground/roma-local` carries the live 1.5 km value. The actual audit
checks source coverage at all four ownership corners and its live distance
before expensive native/coast staging. Initial template-bound run passed 173
checks but retained a bright edge band and is not accepted boundary evidence.
The first source-selection rerun hit an audit dictionary-access error; that
failed diagnostic was stopped, bounds lookup corrected and preflight moved earlier.

Final full-startup live-source run **179 GPU checks passed**, exit 0,
`.runtime/terrain3d/roma-native-material-live-source-v2.log`, with a **128 m**
transition. Inspected both frozen native images in
`.runtime/terrain3d/campaign-audits/run-1796068158-96096-454321094`. The transition
softens the sharp rectangular color boundary; disabling it restores that edge.
Road markings remain present. Sampled height and ownership are unchanged, and
full coast/hydrology/lighting/crop staging, anchor heights and origin restoration
still pass. This is qualitative material improvement, not complete pixel parity,
accepted height/normal seams or regional publication.

Dedicated fixture **15 GPU checks passed**,
`native-material-transition-map-modes.log`, evidence
`godot-prototype/evidence/terrain3d/m0c-native-material-transition.json`. Measured
interior pixel error is **0**; edge mean color change **0.0917260254** is a
contribution measurement, not an error relative to original campaign rendering.
Live source texture and political-color changes, natural-mode return,
disable/restore, invalid widths, hole rejection and origin invalidation pass.
Lifecycle regression **29 GPU checks passed**,
`material-ground-stage-regression.log`, retaining the transition through callback,
manual/scheduled actor replacement, rollback and independent preview teardown.

The final capture waited while its audit window was minimized; restoring that
window without requesting focus resumed it. Current capture harness waits for
`frame_post_draw`, so keep the diagnostic window restored. Its minimized elapsed
time is not a performance benchmark. Added source-material shader cost, irregular
ownership, live rendered height/normal boundary agreement, native-interior
political relief shading and full pilot gates remain open.

## Physical boundary follow-up

The material transition does not close the physical seam. The calibrated
[rendered-boundary measurements](RENDERED-BOUNDARY.md) found up to **1.148503 m**
of native/source height disagreement at default mesh size 48. Private mesh sizes
128/256 reduced it to **0.405227 m / 0.256545 m**; size 48 was restored. Exact
imported vertices match original source heights within 4 micrometres, but
between-vertex interpolation still differs. The latest full-startup audit passed
**184 instrumentation/preservation checks**, not seam acceptance. No larger
production mesh size, contact approval or regional publication was adopted.
