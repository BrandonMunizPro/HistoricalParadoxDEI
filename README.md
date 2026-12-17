# HistoricalGame

Repository for a historical strategy game.

## Open a map

- **Original reference / POC:** [Open-Italy-Sicily.cmd](Open-Italy-Sicily.cmd)
- **New native map:** [Open-Continuous-Campaign.cmd](Open-Continuous-Campaign.cmd)

These are the two map launchers. The new map uses F11 for fullscreen. Former
regional, fullscreen and preview shortcuts are preserved as non-executable
historical records under `docs/terrain3d/archived-launchers/`.

## What is established

- The **campaign simulation is authoritative**. It owns strategic state: the
  simulation is the single source of truth for the campaign.
- **Tactical battles are delegated** to an external battle engine. The first
  integration target is Total War: Rome II / Divide et Impera, reached only
  through an adapter boundary (`BattleAdapter`).
- The **campaign owns its own geography**. An adapter translates campaign
  geographic context into an engine battlefield representation; the domain never
  contains engine map or battlefield identifiers.
- The campaign owns the **command hierarchy** and decides who commands and who is
  player-controlled, but it issues **no tactical orders** during a battle. Rome II
  / DeI *is* the tactical battlefield.
- **Cohesion, population migration and government are campaign state**, not
  presentation concerns: organisational survival after battle, mobile
  population cohorts, and mutable government with political transformation are
  all simulated.
- The MVP is **single-player only**. No networking or multiplayer architecture is
  carried. Determinism is retained for debugging, testing, benchmarking,
  save/load, bug reproduction and controlled replay.
- **AI is external.** Jev is implemented in and exposed through **TheRev**, not
  in this repository. The game owns canonical state, knowledge filtering and the
  legal-action gate, and keeps only a game-side intelligence seam; provider
  selection, routing and model management belong to TheRev (ADR-0012).
- **Playable is not the same as simulated.** A limited set of factions receives
  handcrafted playable packages; every faction in the world is simulated.
- The domain layer never imports engine-specific code, identifiers, file formats
  or catalogue structures.
- `research/rome2-dei/` contains the **completed interoperability research**:
  read-only extraction of Rome II / DeI database tables, the resulting catalogues,
  and the tooling needed to reproduce them. See
  [`research/rome2-dei/HANDOFF.md`](research/rome2-dei/HANDOFF.md).
- VS1–VS4 provide the identity, time, ledger, persistence and living-character
  foundations. VS5 now includes a central Italy geography and 3D map prototype;
  later simulation systems and production map fidelity remain in development.

## Layout

```
src/
  domain/battles/      Engine-agnostic battle types + BattleAdapter interface
  simulation/          Authoritative headless drivers and campaign read models
  tactical/adapters/   Battle engine adapters (Rome2DeIAdapter shell)
  infrastructure/      Catalogue access boundary (interface + shell)
  shared/              Small cross-cutting helpers
tests/                 TypeScript tests (vitest)
map/                   Three.js central Italy presentation prototype
public/data/           Reproducible geographic bundle
docs/                  Design documentation (see docs/README.md)
research/rome2-dei/    Preserved Rome II / DeI interoperability research
```

## Design documentation

Design documentation lives under [`docs/`](docs/README.md): the domain
relationship model, system dependency graph, simulation scheduling and
performance analysis, event taxonomy, legal-action architecture, vertical slices
and epics, an assumptions/open-decisions register, a glossary, the event
catalogue, the presentation requirements, and the architecture decision records
(ADRs).

Every recommendation is marked **Approved**, **Proposal**, **Unresolved** or
**Research-dependent**. Unresolved items are design questions, not implicit
decisions, and nothing in `docs/` authorises building a gameplay system yet.

See also [ARCHITECTURE.md](ARCHITECTURE.md).

## Working on the code

The continuous campaign-world 3D map is runnable with `npm run map:dev`.
The latest [regional terrain identity and continuous zoom report](docs/vs5/regional-terrain-identity.md)
documents sourced ecological materials, the Nile/desert correction, LOD morphing,
screenshots and performance. Use `npm run map:ecology` to regenerate its source bundle
and `npm run map:verify:regional` to validate the production browser build.
See the [full campaign geography foundation](docs/vs5/full-campaign-world-foundation.md)
for implemented bounds, source coverage, streaming, regional screenshots and measured
700-entity scalability with 1,000-entity growth headroom. Italy remains the detailed
settlement prototype within this same world.
See [VS5 implementation, sources, architecture and evidence](docs/vs5/central-italy-prototype.md).
The [world-scope and Italian settlement atlas report](docs/vs5/world-scope-and-settlement-atlas.md)
documents the current 36-candidate atlas and 23-site rendering expansion.
The latest [Italian geography calibration, sources, reconstruction limits and screenshots](docs/vs5/italy-geographic-calibration.md)
documents streamed peninsula terrain and the Rome, Capua and Neapolis visual pass.
The newer [geographic fidelity and development-driven architecture report](docs/vs5/geographic-fidelity-and-development-visuals.md)
includes overhead diagnostics, the bathymetry fix, Norba, and the external structure-snapshot prototype.
Use `npm run map:terrain` to reproduce that terrain and `npm run map:verify:italy`
to validate the production browser build.
Use `npm run map:build` for its separate browser build; the TypeScript simulation
remains authoritative and existing milestone validation still uses `npm run validate`.

Requires Node.js 22 or newer.

```bash
npm install
npm run typecheck   # tsc --noEmit over src, tests and config
npm run lint        # eslint
npm run test        # vitest run
npm run build       # emit JavaScript + declarations into dist/
npm run validate    # typecheck + lint + test + build
```

## Research data policy

The generated research output (`research/rome2-dei/extracted/`,
`research/rome2-dei/catalogs/`) and the pack inventories are **not tracked in
Git**. They are reproducible from the tracked tooling and are kept local. No
Rome II, DeI or RPFM assets or binaries belong in this repository. See
`.gitignore` and `ARCHITECTURE.md`.

The [campaign camera and regional detail report](docs/vs5/campaign-map-experience.md) documents configurable navigation, sourced Greece/Egypt detail, browser evidence and remaining coverage limits.

The [streaming smoothness report](docs/vs5/streaming-smoothness.md) includes repeatable camera-path profiling, bounded incremental terrain preparation, responsiveness evidence and remaining stalls.

VS6: [terrain presentation and measurements](docs/vs6/terrain-presentation.md) and [review-gated settlement promotion](docs/vs6/settlement-promotion.md). The 12-site pilot remains blocked pending independent verification and approval.
