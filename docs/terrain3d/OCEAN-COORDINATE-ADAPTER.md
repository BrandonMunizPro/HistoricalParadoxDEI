# Ocean coordinate and regional shader preservation

25 November 2026. The actual campaign FFT ocean uses world vertex coordinates
in kilometres. Its patch, texture phases, coastal contact fields, geographic
land/ocean masks, distances and pausable clock retain those existing units.
The private actor material adapter converts incoming native world vertices back
to that domain, runs the original vertex logic, then converts final displaced
positions to native metres. Fragment camera-ray reconstruction uses the same
legacy geographic camera origin. Source shaders and FFT textures are preserved.

The campaign also decorates the ocean shader for Balkan, Anatolian and eastern
geography, including inland exclusions. Those runtime shaders have no resource
path. Their original transformation blocks now live in shared pure
`decorate_water` functions in the three existing modules. The review reproduces
valid ordered variants from the same functions and requires exact source code
and source/config/include fingerprints. It does not certify arbitrary anonymous
shaders. Eastern decoration requires the existing Anatolian helper definitions.

`tools/terrain-ocean-adapter-validate.gd` passed **32 GPU checks**, including six
valid regional shader compilations and eight paired legacy/native images with
deterministic synthetic FFT arrays/masks: background/displaced patch,
natural/political mode and two clock values. Maximum colour channel difference
was **1/255**, maximum mean difference **0.000009327341492**, with no pixels over
0.05 error in the final run. FFT texture identity, geographic uniforms,
anonymous exact-source acceptance and changed-code/dependency rejection passed.
Clock cases exercise uniform propagation; they are not simulation lifecycle proof.

Evidence `godot-prototype/evidence/terrain3d/m0c-ocean-adapter.json`, log
`.runtime/terrain3d/ocean-regional-variants-final.log`. Reviewed-shader viewport
regression passed **84 GPU checks** after the final regional extraction/review.
Final shader worker fixture **23 GPU**, material fixture **132 headless** and
migration gates **48 headless** also passed. Initial campaign attempts rejected
unreviewed derived shaders; final actual campaign run passed **106 GPU checks**
and exited 0 in `.runtime/terrain3d/ocean-guard-campaign-v3.log`, with no script,
shader or renderer errors. Existing source image-export warnings remain.

That actual run stages **399 actors / 33,045 instances** in the verified nine-region
bundle, including both real ocean surfaces with independent converted materials
and the original FFT/history, regional masks and fixed coast baseline bindings.
It retains source clock/patch coordinates, all 35 legacy anchor heights, classified
farm/district preparation and all **1,066** native crop transforms. It discards the
private view and restores the shared origin monotonically. Contact acceptance
remains false; the original campaign renderer stays visible throughout.

Ocean staging remains an explicit diagnostic option in the actual campaign audit.
Production actor groups, region eligibility and normal startup are unchanged.
This does not accept coastline/harbor visuals, hydrology parity, full-world
geographic render ownership or renderer publication. Saves are untouched.
