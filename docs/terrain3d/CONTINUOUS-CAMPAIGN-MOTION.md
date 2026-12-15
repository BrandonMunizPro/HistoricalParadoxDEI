# Continuous campaign camera motion — 14 December

The first coverage sweep did not exercise sustained camera movement. A focused
live campaign route now reproduces the user's vegetation loss: 176 of 240 frames
switch to a vegetation-free substrate merely because new scenery/river jobs are
pending. Already loaded vegetation remains resident underneath that replacement.

The controller now retains detailed presentation whenever its terrain and actual
coverage are valid. Loading new scenery does not hide ready forests. A scoped
render lease hides original 3D geometry behind the native viewport and stops only
new original scenery jobs. Camera/UI/simulation and existing producer completion
continue. Original visibility and scheduling restore on menus, feature fallback
and shutdown. Native viewport and original UI visibility are exercised directly.

Native trees previously used full 14k–45k triangle models even for small crowns
at campaign distance. The campaign-only adapter keeps all source placements and
proxies, selects full models by projected size with hysteresis, and limits them
to 96. Close native uploads are checked. Source art/viewer scripts remain sealed.
Normal transforms reuse one inverse-transpose basis per mesh. App close also
drains original producers; intermediate thread-cleanup warnings are retained,
and final accepted logs are clear of script/shader errors and that warning.

| Same 240-frame route | Baseline | Final |
|---|---:|---:|
| Bare-base frames despite valid regional coverage | 176 | 0 |
| Detailed frames | 64 | 240 |
| Minimum ready vegetation count | 5,981 | 5,981 |
| Mean frame time | 64.664 ms | 48.209 ms |
| p95 frame time | 116.428 ms | 65.110 ms |
| Original viewport GPU mean | 19.567 ms | 0.971 ms |

Final worst frame remains 396.628 ms; native GPU mean remains 31.294 ms. These
are short desktop recordings on RTX 3060 / Direct3D 12, without a global frame
budget guarantee. The patch improves this regression; migration performance is
still unfinished. Base-only geography has no general vegetation streamer yet.

Evidence: motion baseline `continuous-motion/2026-12-14T18-02-37/`, accepted motion
`continuous-motion/2026-12-14T18-31-46/` (21 checks), full startup/settings/window
`continuous-boot/2026-12-14T18-34-30/` (19), live core route
`continuous-campaign/2026-12-14T18-47-34/` (70). Paths are relative to
`godot-prototype/evidence/terrain3d/`. Catalog/ownership 46 and focused coast cache
ownership 6 pass. The earlier core candidate 69/70 incorrectly required a
positive cache-detach counter; the replacement asserts actual retained array
completeness and independent ownership, with the focused mutation test retained.

Receipt: `continuous-motion-v1/receipt.json`. It checks the original coverage
snapshot's other inputs, allows the declared controller/test/ledger changes,
retains the exact baseline controller, and binds new code, reports and captures.
No completed validation record or original regional manifest is overwritten.

Next: bounded native cell adaptation/upload and cold-region initialization,
shared fine ground/scenery ownership, then native picking/live contacts and
remaining lifecycle/publication gates. No campaign-live or full seamless map claim.
