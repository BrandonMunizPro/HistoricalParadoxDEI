# Shared visual terrain elevation authority

Contract, 16 November 2026. M0A foundation modules and the Roma diagnostic camera
are implemented and validated; existing campaign consumers still need integration
in M0C. See [resume checkpoint](RESUME.md) for exact evidence and scope.

One campaign terrain-surface service owns **visual surface height queries**.
Settlements, roads/streets, farms, vegetation, terrain picking and camera ground
clearance all consume this service. Geography remains the source of geographic
facts; this visual service resolves the active rendered surface, including its
presentation height scale and published terrain revision.

## Proposed interface

```text
sample_surface(geographic_position, surface_revision?) -> SurfaceSample
sample_footprint(geographic_anchor, footprint_metres, orientation) -> FootprintSample
sample_water_surface(geographic_position) -> WaterSample
subscribe_surface_changes(geographic_extent, consumer)

SurfaceSample:
    status: ready | pending | unavailable | out_of_coverage
    elevation_metres: number or null
    normal_local: vector or null
    land_or_water: land | water | unknown
    provider: legacy | terrain3d
    coordinate_frame_id
    origin_revision
    terrain_revision
    source_revision
```

All heights and footprint dimensions at this interface are explicitly in metres.
An adapter converts for a remaining kilometre-space consumer once at its boundary.
The source geographic position stays independent of the current render origin.
Terrain height and water-surface elevation are separate values; a river surface
must not be substituted for a river bed or a harbor's land foundation.

## Provider selection and publication

The service resolves its provider from the published regional migration registry.
It does not choose whichever height file happens to be available first.

- While replacement data is pending, retain the last valid rendered surface and
  that surface's height provider together. Both may remain on the legacy backend.
- Prepare Terrain3D data, materials, terrain contact and affected consumers before
  publication. Commit the rendered surface and provider revision atomically.
- During an origin change, update the coordinate frame, camera, object transforms
  and query results as one transaction. A cached local position from an old origin
  cannot be used under a new frame.
- Keep seam/guard regions on the same shared height samples. A client cannot
  individually switch to a neighboring provider to hide a seam.
- Do not reload a freshly imported active Terrain3D region set in place. Use the
  verified cold-load/staging path to avoid the native reload crash already observed.

## Consumer rules

| Consumer | Required use |
|---|---|
| Settlement/building foundation | Query footprint samples and normals; evaluate grade/relief before placement; use declared plinth/terrace rules |
| Roads and existing streets/paths | Sample the route/cross-section; bridge/deck height is a separate explicit structure offset |
| Farm buildings | Same foundation samples as other buildings |
| Farm fields/fences | Drape from the same published surface revision, including slope and water exclusions |
| Vegetation and ground props | Query or batch-sample the shared service; obey the same land/water mask and revision |
| Ports and quays | Validate land foundation, shore approach and water side against the service's terrain/water pair |
| Picking and camera | Resolve hits/ground clearance against the same active surface used for drawing |

Existing architectural base offsets are valid explicit offsets above sampled
ground. They cannot become arbitrary per-city height corrections. Missing data
must not silently produce a zero height, NaN transform, random elevation or
worldwide flattening.

Direct reads of raw height textures/files are limited to terrain import,
provider internals and validation fixtures. Consumer-specific DEM readers must
be removed or routed through the shared service during migration.

## Cache invalidation and updates

Retained terrain edits or new source data change `terrain_revision` and notify
affected consumers. Source sample caches use geographic keys and source/terrain
revisions; local geometry/transform caches also include the origin/frame revision.
Changes invalidate only intersecting regions, with shared edge dependencies.
Fields, foundations, foliage and road geometry cannot keep stale heights after
an edited hill or new terrain surface is published.

## Acceptance requirements

1. At shared probe points, terrain drawing, building contact, road/field samples,
   vegetation roots and picking agree within a documented numeric tolerance.
2. Test flat ground, slopes, shorelines, a river bank, region seams and an origin
   rebase. Numeric tolerance does not imply higher archaeological accuracy.
3. Change an isolated test height patch: all affected consumers update to the new
   published revision; consumers outside the patch stay stable.
4. Delay or fail a replacement load: the existing rendered terrain and its height
   provider remain paired. No client receives an unpublished replacement height.
5. Round-trip geographic coordinates and existing save state unchanged. Explicit
   foundation offsets remain visible in placement diagnostics.
6. All regional cutovers identify the terrain service contract/version in their
   migration manifest. A mixed-provider or stale-frame result blocks cutover.
