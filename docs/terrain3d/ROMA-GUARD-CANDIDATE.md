# Bounded Roma guard candidate

25 November 2026. `tools/terrain3d-import-roma-guard.gd` produces only the nine
native region locations **[-1,1] x [-1,1]** in the shared Roma geographic frame,
each 256 x 256 samples at 8 m spacing. This is **589,824 resampled heights** over
6,144 x 6,144 m; it does not add detail to the existing source data. It is not the
575-region pilot importer or a live campaign region.

The source world settles at Roma, including reveal completion, then freezes.
Every sample must have delivered non-context regional source data with finite
underlying cells; actual heights come through the shared derived legacy authority.
Source buffers, descriptors, neighbor/reveal state, residency selection order,
code/data hashes and authority frame are pinned in `source.json`.

Each tile saves to its own private staging directory, cold-loads a fresh Terrain3D
owner and compares **256 vertices**. Only a passing immutable directory is renamed
to its final tile name. Resume verifies source signature and existing region
hashes/counters; it does not regenerate completed tiles. Interrupted staging
directories remain diagnostic leftovers and are not accepted as completed tiles.

v2 initial two tiles and subsequent fresh-process resume to nine passed.
**2 completed tiles were reused, 7 generated; 2,304 cold comparisons, 0 m error**.
All source snapshots stayed unchanged. Source signature:
`092832bbf9faac7df2dbaa9ab5a5104d6ea68afe6b80e0f76e7d9e1d94640d1b`.
Outputs `.runtime/terrain3d/region-candidates/roma-guard-v2`; log
`.runtime/terrain3d/roma-guard-v2-resume-nine.log`. v1 two-tile records are retained;
its older tool version had an overly restrictive negative-region filename check.

`tools/terrain3d-assemble-roma-guard.gd` verifies the exact recorded source
signature and current fingerprints, copies byte-identical regions and archives
the generation inputs before atomically finalizing a separate private bundle.
The saved bundle at `roma-guard-v2/bundle-v1` passed **2,304 combined vertex checks**
and **288 height-sampler boundary comparisons** across twelve internal boundaries.
Maximum vertex error **0 m**, surface interpolation error **0.000006179325283 m**.
Final GPU audit exited 0; log `.runtime/terrain3d/roma-guard-bundle-surface.log`.
Initial failures using raw pixel queries are retained separately; see
[NATIVE-SURFACE-SAMPLING.md](NATIVE-SURFACE-SAMPLING.md).

This proves cold combined data and sampled height/normal boundary readiness only.
Visual/LOD seams, production streaming, full pilot coverage, water/harbors, contacts,
feature/save evidence and cutover remain unaccepted. Bundle metadata explicitly
keeps publication eligibility false. Original saved Roma assets and the earlier
single-tile importer output are untouched. Subsequent sampler/control-hook code
changes are newer than this generation snapshot; exact old inputs are archived
inside the bundle instead of rewriting its completed records.
