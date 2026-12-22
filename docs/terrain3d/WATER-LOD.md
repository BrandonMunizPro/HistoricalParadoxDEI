# Native campaign water distance cutoff

18 December user steering: prioritize latency; use detailed water close up and a
flat sea when zoomed out, following the original campaign's detail cutoff.

`campaign_water_lod.gd`, bound by `campaign_native_features.gd`, retains each
accepted detailed ocean shader and builds a separate opaque flat shader. It keeps
the plugin clipmap's vertex positioning/geomorph code, nominal sea datum, native
depth occlusion and political water palette. At camera distance >=10 km it swaps
to flat water; at <=8 km it restores the original shader. The middle range retains
the previous selection. This is a discrete quality switch, not a blended fade.

The flat shader has no wave height evaluations, foam, depth/screen textures,
refraction, transparency or light scattering. Merely stopping animation would
still execute those calculations. Original uniforms are saved/restored, retaining
updated plugin target/spacing uniforms when returning to detailed water. Materials
are weakly referenced so cached region disposal remains possible. The existing
animated-water toggle continues to control the detailed shader's clock.

No original map code, accepted regional source shader files, terrain rasters,
manifests, settlement identities, launchers or height authority were changed.
This applies to the new continuous native campaign, not standalone diagnostics.

GPU campaign A/B: `tools/campaign-water-lod-validate.gd`, D3D12 RTX 3060 Laptop,
1280x800, vsync disabled, 20 warm frames then 60 sample frames for each variant.
Each comparison keeps its camera pose fixed; shader quality is the variable.
Evidence: `godot-prototype/evidence/terrain3d/water-lod/2026-12-18T14-41-59/`.
**37 checks passed**, exit 0; inspected 2 km and 80 km captures. Close detailed
water restored after regional/strategic transitions. No engine/script or exit
resource errors in process output; existing source-image export warnings remain.

| Distance | Detailed GPU median | Automatic GPU median | Automatic frame median |
| --- | --- | --- | --- |
| 2 km | 27.017 ms | 26.737 ms | 28.936 ms |
| 12 km | 11.239 ms | 7.875 ms | 8.544 ms |
| 80 km | 12.416 ms | 8.746 ms | 19.767 ms |
| 600 km | 6.922 ms | 4.267 ms | 21.348 ms |
| 2 km revisit | 25.143 ms | 25.361 ms | 26.116 ms |

GPU values measure the native viewport. Frame values include reference/state,
scenery and other work. This single sequential A/B run establishes reduced GPU
cost at these poses, not a sustained whole-game FPS guarantee. At 600 km the
automatic frame median was slower than the detailed sample (19.650 ms), despite
the lower GPU time. CPU/loading/publication stalls and the existing fine/coarse
seam/contact blockers remain. No all-region performance or migration completion.

Native owner orbit/modes/travel regression: **118 checks passed**, exit 0;
`native-visual-owner/2026-12-18T14-43-29/validation.json` under the same evidence
root. Covers 24 pitch/yaw views, menu, research, political/static water,
regional/strategic travel and persistent camera/world without renderer switches.
No engine/script or exit resource errors; existing source-image warnings remain.
