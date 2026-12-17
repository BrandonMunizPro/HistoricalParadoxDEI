# Shared coarse terrain and retained regional scenery

The native campaign now keeps one coarse Terrain3D node as well as the existing
shared fine node, camera and world. Native source height/control images and live
material parameters are captured before retiring each original terrain node.
`campaign_coarse_stream.gd` publishes the active source's native regions into
the persistent coarse node using the same stable-container lifecycle as fine
terrain. Actual native data still drive the private visual surface authority.

`campaign_region_cache.gd` retains at most **two regional entries total**, including
the active entry. Entries hold original scenery scenes, captured immutable source
images/material settings and their fine-view facade. Recent revisits restore
those entries rather than constructing another regional scene. A third source
evicts the least recently used inactive entry. The unchanged two launchers remain
the only map entry points.

Parking stops new source scenery scheduling and detail processing, restores
original tree proxies, and drains current scenery/rivers/alignment against the
still-active source frame before changing shared GPU data. It then hides and
disables the source scene. Retired native tree owners drop their shared-terrain
references, so later cache disposal cannot clear another owner's native trees.
Strategic zoom retains these CPU sources while clearing hidden coarse/fine GPU
regions. Reactivation restores actual source data/uniforms, ownership masks,
native camera/frame and detail scheduling. The reference renderer stays hidden.

This is bounded retention and shared node ownership, not a completed direct
disk-streaming or simultaneously resident all-region terrain system. First visits
still construct the accepted source scene. Geography still selects the active
source/frame. Coarse GPU publication uses the complete active native source (up
to 16 regions in this route); fine GPU publication retains its four-region limit.
CPU sources and two scenery entries remain resident, so there is no peak RAM
reduction claim. No terrain, art, regional manifest or settlement identity was
regenerated.
Existing regional overlap hysteresis is retained: the route test exits Sicily's
envelope via 15.8 E, 38.4 N before returning to Pellaro. This does not establish
simultaneous neighboring fine-patch ownership or certify the entire Strait join.

Close also drains the non-rendering reference settlement system. Its Roma/Neapolis
coroutines can hold detached MultiMeshes while awaiting asset assembly. Earlier
route tests passed their JSON assertions but leaked those nodes at exit because
the original close drain watched only scenery/rivers. The native owner now stops
new reference updates, waits for existing settlement/visual/building preparation,
and flushes deferred deletion. It does not free arbitrary orphan nodes or change
sealed original settlement code. Shared instancer assets and prepared geometry
are released before the rendering device exits. Full process output is captured:
exit-time errors can occur after Godot closes its normal log file.

Final RTX 3060 / D3D12 evidence, relative to
`godot-prototype/evidence/terrain3d/`:

- **147 checks**, `retained-regions/2026-12-15T18-03-56/validation.json`: source
  coarse height/control bytes and uniforms, stable coarse/fine/camera/world IDs,
  nine original South scenery cells retained through Sicily and strategic zoom,
  inactive producer quiescence, two-entry LRU eviction on central Italy, empty
  cache/native datasets and zero detached MultiMesh nodes after close. The final
  close waited 3.201 seconds for an active reference settlement coroutine.
- **20,037 checks**, `continuous-scenery-adaptation/2026-12-15T17-54-36/validation.json`:
  prior exact-buffer/realignment/lifecycle gates plus paused source scheduling
  while bounded alignment advances.
- **118 checks**, `native-visual-owner/2026-12-15T18-06-07/validation.json`: 24 pitch/yaw
  views, modes/menu/core travel and zero original/base angle switches.
- **14 checks**, `native-owner-boot/2026-12-15T18-09-06/validation.json`: exact native
  launcher arguments, native-ready startup at 44.266 seconds, F11/Escape/menu and
  complete close. No visible pending scenery at cover release.

All four final consoles are free of engine/script errors and exit resource/RID
leaks. Source terrain and vegetation/water screenshots were inspected. Fresh
receipt: `retained-regions-v1/receipt.json`; verify with
`node godot-prototype/tools/terrain3d-retained-regions-receipt.mjs --verify`.
Generation and immediate verification exit 0: 8,126 inputs and 20 evidence files;
8,117 prior inputs unchanged, with only the four explicitly permitted native
owner/fine-stream/scenery/scenery-test inputs changed. Completed receipts remain.
Failed intermediate reports are retained and excluded from acceptance.

Measured limits remain substantial. Coarse data publication took 301-428 ms in
the retained route. Cached source restoration took 713 and 1,043 ms, in addition
to producer/terrain parking work (5-783 ms across the recorded route).
These are component timings, not complete camera-frame latency or a performance
budget certificate. Cold loading, all-region coverage and gameplay picking/
functional building contacts remain unfinished.

The actual current South fine ownership perimeter has a **239.163 m** source/coarse
height difference near **15.4719265 E, 38.1788796 N**, among 128 finite samples.
Samples use native vertices within two source spacings of an owned/unowned edge;
this is not a rendered crack-width measurement or seam acceptance. It replaces
the former interior-only comparison with an explicit ownership-boundary witness.
Next work must correct rendered and sampled joins together while retaining raw
source rasters and accepted shore/water behavior. No seamless-map or public
region activation claim is made.
