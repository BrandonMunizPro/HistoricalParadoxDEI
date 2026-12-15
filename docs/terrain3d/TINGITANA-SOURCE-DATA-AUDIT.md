# Tingitana source and identity audit - 11 December 2026

Tingitana's existing parent terrain at [-5.8,34.7] now has independent original
source, habitat and five-record data proofs. This milestone does not implement
a viewer, fine terrain, rendered settlements, GPU comparison or campaign cutover.

The unchanged parent-v1 retains sixteen native 100 m regions, 4,356 cold checks
and maximum import error 1.1368683772161603e-13 m. Its original source counts
remain 14,726,569 western Maghreb and 2,050,647 Hispania vertices. The historical
parent status label mentions central Maghreb; actual ID, frame, directory,
source bindings and native regions are Tingitana and are checked directly.

## Independent source proof

`native-tingitana-source-check.gd` executes unchanged original sampler function
bodies, retaining ordered African scopes followed by Hispania. It compares the
cold native grid with original masks, triangular near/far placement relief and
original habitat. Source-v1 passes:

| Check | Actual result |
|---|---|
| Original masks | 14,763; zero mismatches |
| Western Maghreb selections / land samples | 12,902 / 7,991 |
| Hispania selections / land samples | 1,861 / 590 |
| Eastern Maghreb selections / land samples | 0 / 0 |
| Maximum original relief difference, western Maghreb | 0.101864129 m |
| Maximum original relief difference, Hispania | 0.068611331 m |
| Habitat samples / maximum blend difference | 8,581 / 0.001996718 (<1/255) |
| Original climate / scope differences | 0 / 0 |
| Unscoped water fallback / threshold skips | 0 / 0 |

The retained audit reselects all five complete settlement records from the
original full presentation data. Every original coordinate has finite native
parent coverage. Nearest 100 m grid nodes agree with original source relief
within 0.006020 m. Arbitrary coordinate interpolation is recorded separately;
these checks do not prove detailed house or foundation placement.

## Original settlement eligibility

`native-tingitana-data-audit.gd` passes 82 checks. All five records retain their
full canonical IDs, names, coordinates, alternate names, sources, notes and
unapproved research statuses. They are not newly validated historical sites.

| Original record | Original source | Population eligible |
|---|---|---|
| Malaca | Hispania | Yes |
| Carteia | Hispania | No: original water rejection |
| Tingis | Western Maghreb | Yes |
| Volubilis | Western Maghreb | Yes |
| Lixus | Western Maghreb | Yes |

The audit executes the unchanged eligibility loop extracted from
`settlement_population.gd`, against the original ordered land function from
`northern_italy_world.gd`. The latter retains its original scoped branches and
Vector2 mask calls. Only its base `super.is_land` delegation is adapted to a
separate instance executing the original `world.gd` base function. The complete
eligibility loop and this adaptation are recorded in the evidence.

Carteia's original [-5.41,36.18] coordinate is water in the Hispania source mask,
and its original record is unapproved. The original population rule therefore
rejects it. Preserve the canonical record and that eligibility behavior. Do not
move the coordinate, manufacture land, approve the record or add houses just to
make every census record render. Its source water height is -80 m; the coarse
parent interpolates -70.16721344 m at this arbitrary coordinate, a 9.83278656 m
difference across neighboring coarse samples. Its nearest native grid node
agrees exactly. This is disclosed interpolation, not a failed identity audit or
a passed fine shore/placement proof.

The original world projection is also executed independently and compared with
the native metre frame: maximum difference 0.069170691 m (<0.25 m), allowing
the original float32 kilometre quantization. Complete original river features are independently selected by
the existing viewing-window predicate, and original lake vertex bounds are
rechecked: both selections remain zero. No water route or lake is introduced.

## Sealed preservation and continuation

`source-data-receipt-v1.json` seals 1,054 inputs and seven evidence files. All
1,025 prior western Maghreb inputs and all 25 prior evidence files remain
unchanged, including campaign UI, byte attributes, native geometry and all 43
bookmarked original water files. There are no exceptions to prior preservation
in this milestone. The existing census, parent manifests, sources, completed
validation records and prior receipts have not been rewritten.

Both source and data audits and their parser checks exit 0 without script,
shader or renderer errors. These are headless data checks; they provide no
original/native GPU or OS window evidence.

Read-only verification from the repository root:

```powershell
node godot-prototype/tools/terrain3d-tingitana-audit-receipt.mjs --verify
```

Evidence and retained logs are under
`godot-prototype/evidence/terrain3d/native-tingitana/`. Scripts refuse to overwrite
completed output. Further candidates require new output revisions.

Next, build bounded fine terrain covering the four original eligible settlement
layouts and original coast controls, then the private Tingitana viewer using
the shared terrain authority. Preserve all five canonical records and carry the
original Carteia population exclusion explicitly. Malaca is near the parent
northern edge, so bound fine terrain inside saved parent interpolation coverage.
Require actual native/original rendered comparisons, contact checks and window
regressions before claiming the viewer verified.

Work remains local, uncommitted and unpushed. No region is live. Shore/bank/harbor
contacts, materials, zoom edges, building-session behavior and full gameplay
parity remain campaign cutover gates. The later Roman art pass remains deferred.
