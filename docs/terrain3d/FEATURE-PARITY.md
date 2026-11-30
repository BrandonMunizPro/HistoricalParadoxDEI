# Existing feature parity is a migration requirement

Planning baseline, 16 November 2026. The renderer is changing inside the existing
campaign application. Menus, interactions, read models, saved development state
and existing art/features carry across. The separate terrain preview window is
a diagnostic entry point, not the final replacement campaign UI.

The machine-readable [feature checklist](feature-parity.json) records current
source modules and required checks. Each regional manifest references checklist
IDs and results. A shared-shell feature can reuse evidence for the exact same
implementation revision, but regional map-dependent behavior must be checked
again where geography, navigation, settlement placement or source data differ.

## Carry the application shell into the new campaign host

Reuse the current campaign UI, theme and read models. Put a presentation facade
between existing UI calls and the chosen renderer, rather than rebuilding a
reduced menu around Terrain3D. Current calls such as settlement selection,
navigation preset jumps, research/water toggles and building inspection must
retain their meaning while the renderer implementation changes.

| Area | Must carry forward |
|---|---|
| Campaign chrome | Existing header, command bar, side rail, artwork/theme, retract/expand controls, responsive layout and resize behavior |
| Campaign menu | Continue, settings, artwork/licenses and currently disabled actions with their existing reasons |
| Navigation menus | Factions, Government, Military, Economy, Provinces, Characters, Technology, Diplomacy, Decisions, Records and Settings; existing tabs and availability states |
| Faction browser | Cultural grouping, search/aliases, faction selection, emblems, article/detail tabs, source references and full reading view |
| Geographic browsing | Region camera presets, overview/strategic shortcuts, settlement search/list and development-settlement entry points |
| Settlement panel | Geographic record, coordinates, research/source information, recorded relationships, building slots and existing future-system explanations |
| Building management | Construction, upgrades, costs, turn progress, cancellation/refunds, demolition, expansion, 8/4 capacity, treasury/growth and local development-save semantics |
| Building inspection | Live selected building, orbit/zoom/reset, previous/next slot, construction predecessor display, return behavior and allocated footprints |
| Roman art catalog | All current 182 visual studies, category/tier selection and honest preview-only status; no automatic construction/perk activation |
| Map presentation | Settlement/rural/hero representations, labels, political colors/boundaries/emblems, research markers and recorded visibility rules |
| Landscape | Existing vegetation/biome selection, water animation/static toggle, rivers, lakes, ocean, shores, ports and any current road/street displays |
| Input | WASD/arrows, Q/E rotation, right orbit, middle pan, wheel zoom, Home/overview, selection and inspection-camera return rules |
| UI focus | Escape closes the topmost layer, Tab/Shift-Tab navigation, focus restoration, scrolling, modal camera blocking and reduced-motion preference |
| Startup | Loading screen, destination readiness, shader warmup, bounded caches, errors/fallbacks and diagnostic entry points |
| Records | Current geographic counts, chronicle/notices, source links and accurate explanations of unavailable campaign statistics |

Preserve a placeholder **as a placeholder**. Government, combat, recruitment,
economy, diplomacy or research gameplay must not be presented as implemented
merely because their menu entries survive. Conversely, a currently functional
feature cannot be replaced with a placeholder during renderer migration.

## State that must survive a renderer switch

Keep the selected settlement ID, selected plot, active panel/tab, faction browser
selection/filter/reading view, camera geographic focus/orientation, chrome state,
session settings and pending model transactions. Retain existing save IDs and
values; do not reset construction, spending or growth. Do not introduce new
persistence promises for preferences that currently exist only for the session.

Bindings must refer to stable identities/read-model commands, not disposed nodes
from the prior renderer. Viewport changes require explicit rebinding of picking,
focus ownership and camera blocking. Returning from an inspector/reference view
must restore the actual campaign, including its prior processing/render state.

## Evidence and release gate

For each checklist item, record the baseline behavior, implementation revision,
test route, result, evidence links and any approved exception. Initial results
are `not_run`; a plan entry is not a passing test. Use `not_applicable` only with
an explicit reason showing that the feature was absent from that region before
the migration; it cannot excuse a missing global menu or a broken city panel.

The pilot's end-to-end route includes startup → region search → settlement
selection → construction/upgrade/cancel → slot inspection → faction reading view
→ settings changes → camera travel/rebase → save/reload → return/close behavior.
Exercise normal menu operation over the actual migrated terrain, not only an
isolated fake UI or a reference demo.

**A region cannot become live with unverified or regressed required features.**
The global rollout cannot be declared complete until every implemented feature
has current parity evidence and every inventory record has a disposition.
