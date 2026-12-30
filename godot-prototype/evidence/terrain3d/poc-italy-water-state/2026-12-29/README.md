# Resource-only Italy water state regression

Run with `--headless --path godot-prototype --script
res://tools/poc-italy-water-state-validate.gd`. This exercises the product's
water-mode switching with small shader/host fixtures and skips terrain binding.
It is a functional regression, not original-boot GPU or visual evidence.

`probe-source.gd.txt` is the exact helper for both retained logs. Product source
is frozen in the corresponding v34/v35 runtime source snapshots.

- `v34-failed-console.txt`: exit 1. Far-to-near Italy travel followed by a
  near-Sicily return restores roughness 0.2 instead of native 0.7, and loses the
  native-only parameter.
- `v35-passed-console.txt`: exit 0. Saved native values 0.7/0.6 are restored;
  native shader/LOD entries return to their original identities, and current
  clipmap tracking survives restoration.

The fix reads saved native defaults when the previous material was distant and
preserves the current underscore-prefixed tracking uniforms on return. Actual
Sicily travel and the Ostia water boundary require separate original-boot proof.
