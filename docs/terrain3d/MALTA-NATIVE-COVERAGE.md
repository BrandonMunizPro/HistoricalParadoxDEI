# Malta regional coverage

18 December coverage-first continuation after Corsica. Malta, Gozo and Comino now
have a regional terrain route in the existing native campaign. The original map
remains a separate reference; no new launcher or menu entry was added.

The new `malta-v1` parent uses frame [14.35,35.95], a 1024 by 1024 grid at 100 m
spacing, and 16 native 256-square regions. The 102.4 km domain is bounded to the
archipelago rather than the larger 409.6 km parents used for Sardinia/Corsica.
It stores 1,048,576 source grid nodes rather than their 16,777,216. This is a
dataset size fact, not a peak RAM or frame-time claim. Heights and land come from
the existing world/regional sources and original Italy land mask; no source was
modified and no new measured terrain detail is claimed.

Cold reload: **4,096 checks passed**, maximum error **0.00000749538938 m**, exit 0.
The stage, native regions and immutable manifest are retained. Restricted headless
startup emits the existing Windows certificate-store error; assertions pass.

The source frame contains exactly one original settlement record, Melite, retaining
its full ID, coordinates and research status. The inherited original scenery and
seeded neutral layout are presented on the native ground. Independent source
selection confirms zero river and lake records in this window; none were invented.
The original detail/presentation and raw geographic sources remain unchanged.

`detail-malta-v1.json` adds the route after existing catalogs. Its geographic
envelope is 14.05–14.7 E, 35.7–36.2 N. Actual native sample bounds are larger than
this routing rectangle. Original source priorities and region-cache behavior are
retained. No planning files replaced completed runtime manifests.

Actual campaign RTX 3060 / D3D12: **40 checks passed**, exit 0:
`godot-prototype/evidence/terrain3d/malta-coverage/2026-12-18T16-41-03/validation.json`.
Melite, Gozo and Comino are actual resident native land at their recorded probes:
234.5975 m, 103.8800 m and 37.3178 m respectively. Query/render heights agree to
within 1 mm. Native ground contributes visible GPU pixels. Original identity,
empty source hydrology, native renderer suppression of the original, near/far
water policy and static-water freeze/resume pass. Malta -> Sicily -> cached Malta
preserves the same native camera/coarse owner across differing source grid sizes.
Inspected overview and Comino captures show the archipelago and native ocean;
stepped source shores and coarse scenery placement remain visible limitations.
No engine/script or exit resource errors in the final GPU output; existing
source-image export warnings remain.

Routing audit: **1,675 checks passed**, exit 0:
`godot-prototype/evidence/terrain3d/coverage-audit/2026-12-18T16-40-50/validation.json`.
Basic-only presentation records decrease **205 -> 204**, as Melite gains a route.
This is regional route membership, not fine shore or gameplay/contact coverage.

Fresh `godot-prototype/evidence/terrain3d/malta-coverage-v1/receipt.json` binds
**185 inputs and two passing reports**, including native regions, original sources,
runtime/test code, captures and retained cold/GPU/routing logs. Generation and
immediate verification exit 0. Verify with
`node godot-prototype/tools/terrain3d-malta-receipt.mjs --verify`.
Historical receipts remain unchanged after this additive catalog update.

Next geographic gap: Crete, then remaining Greece. No public live-region, fine
coast, seam, building/picking/contact or full migration certification is claimed.
The known South boundary witness and loading/performance blockers remain open.
