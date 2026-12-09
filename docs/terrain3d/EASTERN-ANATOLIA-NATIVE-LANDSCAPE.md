# Eastern Anatolia native landscape — 9 December 2026

This milestone carries the original eastern Anatolian rendering window into
actual metre-space Terrain3D, with local relief around Mazaka and Erciyes.
The region remains a private visual consumer until campaign/gameplay parity
and publication gates pass. Existing completed regional views remain available.

The original active frame [37,39] contains five complete settlement records:
Amaseia, Mazaka, Tyana, Zeugma and Samosata. Their IDs, canonical coordinates,
statuses and notices are preserved. Original detail loads 213 supported houses
and seventeen source rivers, with bounded native tree promotion. Geographic overlap between private windows
does not add settlements to campaign state. There are no original lake meshes
inside this window; no new lakes or authored lake beds are introduced.

`anatolia-east-parent-v2` has sixteen 100 m native regions, at identity transform.
It audits the original Levant scope, ordered frontier coverage, then original
Anatolian/Balkan scopes. Actual construction selects 16,755,074 Anatolian source
vertices and 22,142 Levant vertices; the original land mask does not change.
Intersecting frontier scopes are inactive over this footprint.

The independent original-function source proof v2 passes 14,763 masks with no
mismatches or Vector2 mask discrepancies. Height comparisons cover 14,743
Anatolian land samples (maximum difference 0.194530 m) and twenty Levant samples
(maximum 0.008244 m), using original Vector2 height functions against native
scalar construction. Parent cold reload passes 4,356 samples with maximum
error 0.000000000000114 m.

The first source proof is retained. It incorrectly required substantial Pontic
and Levant coverage. The original coverage and the native source census show
inactive Pontic coverage and a small Levant transition. The test's census
expectation was corrected without changing terrain, masks or source precedence.

`mazaka-erciyes-v1` uses six 2,048-cell native regions at 8 m spacing. Two original
Copernicus GLO-30 crops provide the relief, at 1.5 presentation scale with a
500 m parent transition. Original closed continental coverage is all land in
this pocket. It adds interpolation of source relief, not measured 8 m detail.
The inland viewer disables ocean geometry and adds no invented coastal grading.
The same private native surface authority supplies every original detail client.

Launch through `Open-Eastern-Anatolia-Terrain3D.cmd`, its fullscreen variant,
or the Eastern Anatolia entry in the campaign map/settings menu. The viewer has
normal native OS window controls, F11 fullscreen and cooperative return/close.

GPU review-1 passed 553 checks: 7,252 fine continental coverage samples with
zero mismatches; 527 original scenery contacts with maximum height error
0.000122070 m; 256 actual native tree instances; and a fine Erciyes bookmark at
5,783.704 rendered metres. That altitude includes the 1.5 presentation scale.
Fine cold reload passed 6,468 samples, maximum error 0.000240911 m, with zero
source fallbacks. Eastern and central-regression OS window checks passed 26 each.
Actual captures include all five settlements, Erciyes, the regional overview and
the original Mazaka renderer at the final native geographic camera pose.
All final GPU/source/cold/window processes exited 0 without script, shader or
renderer errors. Existing raw-image/export warnings remain.

The immutable receipt under
`godot-prototype/evidence/terrain3d/native-anatolia-east/implementation-receipt.json`
binds 323 inputs and twenty evidence files. It verifies every completed regional
runtime binding and all 43 original bookmarked water files. All 344 unique
receipt artifacts are tracked and their input/evidence hashes passed audit
against staged Git blobs. Implementation/data/evidence commit
`488c4552caa10ecd3c073528725ef5b0a7b74886` is pushed to origin/main.

The next work area follows the approved plan: Levant and Cyprus, then Egypt and
Africa. The bounded `levant_cyprus-v1` parent passes 4,356 cold samples, maximum
error 0.000207960 m. It is preparation only, without a
detailed viewer or a live-region claim. Remaining fine shores, bank/river/harbor
contacts, climate/material distinctions, zoom-edge coverage and building-session/
gameplay parity remain campaign cutover gates across the regional migration.
