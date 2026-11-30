# Settlement slot inspection

Implemented 16 November 2026. Restart the native game, select a settlement,
open Buildings, and click a slot. A modal 3D view presents the completed building
using the grain gallery's lighting and camera style. Drag to orbit, use the wheel
to zoom, or use Previous/Next slot. Return to settlement or Escape closes it;
the campaign camera and world placement are preserved.

The view supports every existing building family through shared display
definitions. Farms use their authored standalone scenes, including fields and
yards. Other assets are framed from their combined bounds. Empty, locked and
unmodeled core plots have explicit placeholder states. Queued upgrades retain
the completed predecessor and show remaining turns. Model changes refresh the
selected slot and its existing effects without writing development state.

All settlements expose the inspection entry point. The six configured building
profiles show real local development state. Other settlements expose read-only
preview slots, with no assigned buildings, effects, or construction actions.
Known identity classes determine 4/8 preview capacity; unclassified sites use
four provisional preview slots. This does not assign a historical settlement
class or enable Roman building chains globally.

Asset-specific statistics and controls remain future work. Current effects are
the existing development model's provisional values, not a new economy system.
The older Inspect selected district on map action remains available separately.

Validation: 223 existing building model/display checks passed. The new inspector
validator covers all 35 bundled sites, every building definition, slot navigation,
read-only behavior, construction, completed upgrades, and reset. Native Vulkan
captures and input checks cover rotation and wheel zoom. Final counts and results
are in `godot-prototype/evidence/slot-inspection-validation.json`; rendered farm
stages, sanctuary and empty-plot examples are in `evidence/slot-inspection/`.
These captures validate the inspector itself; no full-world startup pass was run.
