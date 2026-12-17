# Workspace storage audit — 15 December 2026

Measured file lengths total approximately **47.1 GiB of disk storage**, including
Git history and ignored working directories. This is not process RAM usage.
No Godot processes were running at the time of the audit.

| Area | Approximate GiB |
|---|---:|
| Git objects/history (`.git`) | 16.07 |
| Map/project data (`godot-prototype/data`) | 14.50 |
| Validation captures/evidence (`godot-prototype/evidence`) | 7.59 |
| Local scratch/cache (`.runtime`) | 6.43 |
| Project assets (`godot-prototype/assets`) | 0.56 |
| Godot import cache (`godot-prototype/.godot`) | 0.27 |

Git reports 6.90 GiB in 10,638 loose objects and 9.16 GiB in three packs.
Scratch includes about 5.95 GiB under `.runtime/terrain3d`.

Launcher consolidation archives 47 redundant root CMDs and eight project preview
PowerShell scripts, totaling **11,409 bytes**. This clears executable entry-point
clutter and does not materially reduce disk or RAM usage. The retained reference
and native launchers and original compatibility runner are unchanged.

No map data, evidence, Git objects/history or caches were deleted by this cleanup.
Substantial storage reduction is separate work requiring artifact/reference
auditing; active validation bindings and source data must remain intact. Runtime
RAM reduction requires limiting loaded data/assets and background work rather
than deleting shortcut files.
