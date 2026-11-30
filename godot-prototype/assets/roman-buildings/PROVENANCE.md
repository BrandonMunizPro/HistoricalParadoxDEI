# Roman building catalog: source and authoring record

Created 16 November 2026 from the approved Roman tree proposal. These are native
3D visual studies, not archaeological reconstructions or a claim of matching
Rome II's commercial production art. No Creative Assembly/Paradox asset was used.

The offline authoring files are `tools/roman-building-catalog.mjs` (explicit
layouts/graph) and `tools/roman-building-art.gd` (architectural kit). `recipes.json`
retains module dimensions and every placed module; `manifest.json` identifies
near/far resources and the 182 scenes. The working art standard is
`docs/presentation/roman-building-visual-standard.md` at repository root.

## Reused licensed inputs

- **Kenney Fantasy Town Kit 2.0, CC0:** existing plain wall, square aperture,
  gable roof and timber-post source modules. Source GLBs and license remain in
  `../neapolis-free/source/`; its provenance records acquisition. Complete
  fantasy buildings are not imported into this set.
- **Poly Haven, CC0:** existing plaster, roof and soil photographic textures.
  Acquisition and licensing are retained in `../roma/PROVENANCE.md`,
  `../settlement-identities/PROVENANCE.md` where present, and the existing source
  records. The grain kit's plaster shader/materials establish the shared surface
  treatment. Roman roofs use a separately saved material; farm materials are
  unchanged.
- **Innerscene mature olive, CC0:** the existing GLB at
  `../regional-vegetation/olive.glb`, normalized to eight metres, with source
  materials preserved in the baked near mesh. Original license and acquisition
  records: `../regional-vegetation/ATTRIBUTION.md` and `SOURCES.json`. The far
  silhouette is original coarse geometry, not a photographic tree billboard.
- Existing timber/tuff materials retain the provenance recorded in
  `../roma-showcase/PROVENANCE.md`.

## Original work

Columns with bases/capitals and shaft fluting; stepped podia; open arcades and
arch voussoirs; rounded sanctuary construction; fountains/basins; cisterns;
seating, altars, retaining walls, kilns, workshop tools and working-yard props
are original mesh constructions in the authoring script. Chamfered edges,
material surfaces, UVs, normals and tangents are baked into ArrayMesh resources.
The paving shader and all district layouts are original repository work.

These are modular compositions, not 182 separately sculpted buildings. Structural
reuse is explicit. The dedications have different plans/dimensions and precinct
programs; detailed deity statuary and iconography are not complete. Sculptural
yard pieces are schematic workpieces, not museum-quality character sculpture.

## Status and limitations

The kit has 72 religious, 20 settlement-core, 10 sanitation, 16 military,
32 industrial and 32 civic compositions. Tier names are working design labels.
Building effects are intentionally empty pending system design. Regional inputs,
political relationships and recruitment sources are not assigned by making art.

All new catalog nodes carry pending historical admission. They can be inspected
without changing a save; they are not automatically constructed in the campaign.
In particular, later amphitheatres, libraries and monumental forms are studies,
not a statement that those buildings existed in each settlement in 278 BCE.

Standalone floor meshes follow the same layout as the world adapter's draped
surfaces. Flat gallery success does not establish real terrain suitability,
aqueduct routing, ancient historical accuracy, or final art approval. Current
core studies occupy an allocated plot; replacement of the entire legacy town
with a core-driven urban composition remains separate work.

Native rendered examples and measurements are in `evidence/roman-buildings/`.
Further bespoke detailing, iconography, vegetation transitions, irregular
weathering, precinct enclosure, animated operational details and art-direction
review remain appropriate iteration targets. Technical checks do not certify
equivalence to a commercial title's art quality.
