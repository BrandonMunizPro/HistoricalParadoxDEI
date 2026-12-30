# GPU arithmetic qualification of the original Italy field

V44 (2026-12-30T11-44-11): all 4,096 samples pass fixed 2 m geographic / 0.25 m height thresholds and exact land/water classification. Four group assertions pass, exit 0, known certificate warning only. This passing report is retained unsealed: its entry label omitted the required resource-only prefix, and the existing resource sealer correctly refused it. A new run will use an explicit resource-only GPU entry label and bind the base assertion helper; completed reports are unchanged. This is not actual original-boot scene coverage. The fixture uses the actual product shader field at four edges, 12 fixed insets and interior points.

Immutable V42 is a negative control in the same GPU run: 4,096 geographic failures, 916 height failures and 22 classification changes. V43's first Newton correction already fixed all height/classification samples, but 1,323 positions missed the unchanged 2 m threshold; its failed exact source/log/report are retained, unsealed. V44 instead computes the latitude increment about 41.5 degrees without subtracting near-equal values and evaluates small-angle atan by an eleven-order series, with a corrected atan fallback outside the small-angle range. No tolerance was raised.

Normal original-campaign material/land and feature checks remain separate. No whole Italy completion, Roma activation or approval is claimed.

The typed resource-only GPU rerun 2026-12-30T15-11-17 passes identically and has a sealed 264-input resource receipt. It also binds the base assertion helper. Exit 0, known certificate warning only.
