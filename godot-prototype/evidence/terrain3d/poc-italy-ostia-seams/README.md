# Ostia boundary diagnostics

`2026-12-29T22-00-59/` is a **failed, unsealed diagnostic** of candidate v33.
744 assertions, seven failures, exit 1. Exact helper source, console and four
original-boot edge captures are retained. No seam acceptance is claimed.

The raw same-coordinate comparison includes underwater native seabed against
the original provider's height clamped to at least 1 m. Its water sign comparisons
therefore do not measure the original renderer's land mask. West's raw 81 m gap
is submerged, not an 81 m exposed cliff. Separate those semantics before using
this diagnostic as a future acceptance test.

Exposed native points still reveal real height discrepancies: up to **15.5752 m
on the east edge** and **23.9385 m on the north edge**. The west capture also
shows a sharp boundary between native and original water shading. These remain
open implementation issues; center-of-patch or zoom proofs do not close them.

Next: join Italy's plugin ocean appearance to the original surrounding sea while
retaining Sicily's native near-water appearance and shared dry-land mask. Then
resolve the terrain frontier before extending coverage to Roma/Aricia.
