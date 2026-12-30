# Rejected shared-grid diagnostic

This directory contains a failed 8 m shared-origin import stage, **not a usable
terrain derivative**. Its stage records zero native regions; no accepted
`manifest.json` was created. The importer also exposed an initialization-size
reset. Installed property inspection confirms a maximum 2048-pixel region and
the native map's -16..15 region indices; 8 m data at Ostia's shared-frame northing
would still fall outside that range after correcting initialization.

Retain these diagnostic bytes. Do not cold-promote this stage, overwrite it or
count it as implemented geography. Build/cold logs and subsequent lossless detail
qualification are in `evidence/terrain3d/poc-italy-build/2026-12-29/` and
`evidence/terrain3d/poc-italy-detail/`.
