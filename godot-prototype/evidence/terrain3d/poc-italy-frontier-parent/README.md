# Resource-only native-parent join diagnostic

`2026-12-29T22-24-31/`: **504 checks, two failures**, exit 1. This is an
unsealed resource-only diagnostic, not original-boot or rendered acceptance.
Exact helper, raw console and 256 sample comparisons are retained.

Comparing the current Ostia 8 m authoritative field to the existing central-Italy
100 m native parent gives these maximum exposed-boundary differences:

| Edge | Difference (m) |
| --- | ---: |
| West | 0 (submerged samples match within 0.000008 m) |
| North | 0.000159 |
| East | 8.738113 |
| South | 82.638492 |

Loading that parent alone therefore does not solve all four joins. Do not adopt
it or relax the fixed 1 m exposed-ground tolerance to declare success. The
original Ostia detail donor is only 512 by 512 vertices at 25 m, a 12.8 km field;
it does not cover the entire 16.352 km coastal witness boundary either. Next
qualify the actual original POC's neighboring height/coast sources, preserving
their relief and the current interior surface when authoring a frontier join.
