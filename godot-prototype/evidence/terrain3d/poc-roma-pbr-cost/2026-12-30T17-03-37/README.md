V50 combined diagnostic: 301 assertions, ONE failure, exit 1. Roma PBR still
reduces GPU 39.089 -> 20.368 ms and all 1,440,000 ground pixels are identical.
Frame medians: original 40.495 ms, PBR only 34.027 ms, PBR+cache 32.454 ms,
original return 40.521 ms. Cache gain is 4.62%, below the fixed 5% gate. Do not
seal/promote this as a passing optimization certificate or relax its threshold.

Exact helper/console retained. V50 snapshots retain bound source. Cache records
1253 hits / zero tests per stationary measured frame, but the call path still
looks up encoded-coast identity and static bounds before checking a cached hit.
Next candidate can skip those redundant lookups for known immutable coast IDs,
while retaining shadow-state guard and exact camera/projection invalidation.
