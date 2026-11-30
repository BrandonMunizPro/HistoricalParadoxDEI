# Regional migration validation and publication

M0B implementation, 16 November 2026. This gate is available to the campaign
adapter; no campaign region has been switched. The pilot is valid planning data
and remains ineligible, with its missing work listed in the preflight evidence.

## Native modules

- `terrain_manifest_schema.gd` evaluates the keywords in the checked-in manifest
  schema. Unsupported assertions fail closed; this is not a general JSON Schema
  implementation.
- `terrain_migration_validator.gd` checks structure, hashes, anchor-based census,
  required feature IDs, dependencies, terrain bundles and retained proof.
- `terrain_migration_registry.gd` stages a proven manifest and matching provider,
  rechecks all recorded files, origin and provider binding immediately before
  publication, then commits through the shared authority. Failed commits retain
  the old registry and surface. Notifications see both states updated together.
  Rollback retains a manifest revision high-water mark to prevent replay.

Paths in the manifest inventory/checklist/contract fields resolve relative to the
manifest directory. Terrain assets, reports, report inputs and rollback paths are
repository-relative. Absolute paths, repository escapes and linked path components
are rejected. The development gate requires the repository files; export packaging
and state recovery from registry snapshots are still campaign-adapter work.

## Surface bundle contract

A `planned_campaign_surface` asset must be validated and cover the full manifest
extent. Its hashed JSON descriptor has these fields:

```json
{
  "schemaVersion": 1,
  "kind": "terrain3d_campaign_surface",
  "bounds": {"west": 12.2, "south": 41.65, "east": 12.75, "north": 42},
  "originLonLat": [12.491258174554883, 41.8899769864849],
  "originRevision": 0,
  "terrainRevision": 1,
  "heightPresentationScale": 1.5,
  "files": [
    {"role": "regions", "path": "path/to/region.res", "sha256": "64 lowercase hex characters"},
    {"role": "material", "path": "path/to/material.tres", "sha256": "64 lowercase hex characters"},
    {"role": "assets", "path": "path/to/assets.tres", "sha256": "64 lowercase hex characters"}
  ]
}
```

List every required payload, including textures and further regions. The adapter
must stage the corresponding native data and supply a provider `migration_binding`
with backend `terrain3d`, descriptor `surfaceSha256`, `terrainRevision` and
`originRevision`. The ordinary preview provider has no approved campaign binding.
Hash/descriptor checks do not establish geometric coverage themselves: actual
coverage, contact and loading must also pass the required campaign evidence.

## Evidence contract

Each passing validation node references one or more repository-relative JSON
reports. A report must identify schema version 1, the exact `regionId` and
`manifestRevision`, scope `campaign`, `passed: true`, matching `terrainRevision`,
`originRevision` and `coverageBounds`. Its `checks` and `features` arrays enumerate
what was exercised. Its `files` dictionary binds repository-relative input paths
to current SHA-256 hashes.

Every report binds the schema, inventory and its source files, feature checklist,
current feature and migration runtime source modules, surface descriptors/payloads, authority contract
and three rollback snapshots. The region manifest is separately bound by the
registry, avoiding an evidence/manifest hash cycle. Reports themselves are hashed
when staged; replacing a report after staging also blocks publication.

All 15 required gates must pass; none may be waived with `not_applicable`. The
overall report additionally covers `overall` and all five foundation dependency
IDs. Parity evidence covers every required checklist feature. Reports are local
engineering evidence, not signed attestations or automatic proof of visual quality.
The actual checks/review must be carried out before producing passing reports.

The census preserves every approved, presentation and located research anchor
inside the extent, including neighboring-wave sites. Unlocated research references
retain their inventory status. Footprint/road crossings and boundary guard coverage
still need the geometric checks in the campaign adapter; the anchor census alone
does not satisfy those checks.

## Verification

From the repository root, run Godot headless with `--path godot-prototype` and:

```text
--script res://tools/terrain-migration-gates-validate.gd
--script res://tools/terrain-migration-validate.gd
```

The first runs synthetic success/failure and registry transaction tests; those
fixtures are retained only under `.runtime/terrain3d/m0b-gate-fixture` and are not
campaign migration proof. The second validates the real planned pilot and writes
its blockers. A valid plan can exit successfully while `eligible` remains false.
The registry requires eligibility, not just structural validity.

Retained reports: `godot-prototype/evidence/terrain3d/m0b-migration-gates.json`
and `migration-preflight.json`. The first currently records 48 passing checks.
