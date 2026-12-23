import fs from 'node:fs';
import path from 'node:path';
import { createHash } from 'node:crypto';
const root = 'godot-prototype/';
const output = root + 'evidence/terrain3d/etna-perimeter-repair-v1/receipt.json';
const local = p => p.startsWith('res://') ? root + p.slice(6) : p;
const read = p => JSON.parse(fs.readFileSync(local(p)));
const hash = p => createHash('sha256').update(fs.readFileSync(local(p))).digest('hex');
function verify(receipt) {
  for (const [file, expected] of Object.entries(receipt.inputs)) if (hash(file) !== expected) throw Error('Repair binding changed: ' + file);
  for (const file of receipt.reports) { const report = read(file); if (!report.passed || report.failures.length) throw Error('Repair report rejected: ' + file); }
  console.log('ETNA_REPAIR_RECEIPT_OK', Object.keys(receipt.inputs).length, 'bindings', receipt.reports.length, 'passing reports');
}
if (process.argv.includes('--verify')) { verify(read(output)); process.exit(0); }
if (fs.existsSync(output)) throw Error('Keep completed receipt; choose a new revision');
const reports = process.argv.slice(2);
if (reports.length !== 3) throw Error('Pass window, Etna GPU acceptance and shared-fine GPU regression validation.json paths');
const parsed = reports.map(read);
if (parsed.some(r => !r.passed || r.failures.length)) throw Error('Every acceptance report must pass');
const etna = parsed[1].details, fine = parsed[2].details;
if (parsed[0].checks < 31 || parsed[1].checks < 206 || etna.maximumAuthorityErrorMetres > .05 || etna.maximumEdgeDeltaMetres >= 2 || etna.gpuGapPixels.repaired <= 500 || etna.gpuGapPixels.introduced !== 0 || etna.gpuSupported.misses.length || etna.perimeterVisits.length !== 4) throw Error('Etna source, authority, GPU negative control and perimeter gates required');
if (parsed[2].checks < 58 || fine.raster.maximumSourceErrorMetres !== 0 || fine.rendererSwitches !== 0 || fine.minimumVisibleInstances <= 0 || fine.stream.profile.maxResidentTiles > 4 || fine.finalStream.terrainId !== fine.stream.terrainId) throw Error('Bounded regional/detail travel and raster-fidelity regression required');
const inputs = {};
const bind = file => { inputs[file] = hash(file); };
for (const file of ['campaign_fine_stream.gd', 'campaign_fine_support.gd', 'campaign_coarse_stream.gd', 'campaign_native_owner.gd', 'campaign_region_cache.gd', 'campaign_native_features.gd', 'campaign_water_lod.gd', 'terrain_campaign_camera.gd', 'tools/campaign-fine-window-validate.gd', 'tools/campaign-etna-perimeter-validate.gd', 'tools/campaign-etna-repair-validate.gd', 'tools/campaign-fine-stream-validate.gd', 'tools/terrain3d-etna-repair-receipt.mjs']) bind('res://' + file);
const visited = new Set();
function manifest(file) {
  if (visited.has(file)) return;
  visited.add(file); bind(file);
  const data = read(file);
  // Imported metadata can contain a descriptive source-cache inventory array.
  // Its bytes are pinned above; only runtime path -> hash maps are traversed.
  const sources = Array.isArray(data.sources) ? {} : (data.sources ?? {});
  for (const [source, expected] of Object.entries(sources)) {
    if (hash(source) !== expected) throw Error('Frozen source changed: ' + source);
    bind(source);
    if (source.endsWith('/manifest.json')) manifest(source);
  }
  for (const [name, expected] of Object.entries(data.nativeHashes ?? {})) {
    const source = data.nativeDirectory + '/' + name;
    if (hash(source) !== expected) throw Error('Frozen native raster changed: ' + source);
    bind(source);
  }
}
for (const file of ['sicily-v2', 'taormina-v7', 'etna-v2']) manifest('res://data/terrain3d/sicily-native/' + file + '/manifest.json');
for (const file of ['res://evidence/terrain3d/visual-parity-2026-12-22/matched-v2/native/etna.png', 'res://evidence/terrain3d/visual-parity-2026-12-22/matched-v2/original/etna.json', 'res://evidence/terrain3d/etna-perimeter/2026-12-22T18-07-29/fine-shader.txt', 'res://evidence/terrain3d/etna-perimeter-repair-v1/comparison.html']) bind(file);
for (const file of reports) {
  bind(file);
  const directory = path.dirname(local(file));
  for (const name of fs.readdirSync(directory)) if (/\.(png|txt)$/.test(name)) bind(path.join(directory, name).replaceAll('\\', '/'));
}
for (const file of reports.slice(1)) {
  const log = path.join(path.dirname(local(file)), 'gpu.txt');
  if (/^(?:ERROR:|SCRIPT ERROR:|SHADER ERROR:|CrashHandlerException:)/m.test(fs.readFileSync(log, 'utf8'))) throw Error('GPU log errors: ' + log);
}
const diagnostics = ['2026-12-22T18-05-19', '2026-12-22T18-07-29', '2026-12-22T18-12-01', '2026-12-22T18-15-57', '2026-12-22T18-18-28'].map(stamp => root + 'evidence/terrain3d/etna-perimeter/' + stamp + '/validation.json');
for (const file of diagnostics) {
  bind(file);
  for (const name of fs.readdirSync(path.dirname(file))) if (/\.(png|txt)$/.test(name)) bind(path.join(path.dirname(file), name).replaceAll('\\', '/'));
}
const receipt = { schemaVersion: 1, status: 'verified_etna_native_perimeter_repair', regionCutover: false, reports, diagnostics, checks: parsed.map(r => r.checks), inputs, scope: 'Etna bounded window, parent-backed finite clipmap support, unchanged native source bytes and surface queries, actual GPU gap negative control, four perimeter views/five orbits and shared-fine regional/detail travel. Diagnostics include retained failed test-harness runs, not acceptance. Other regional coasts, materials, shadows, seams and gameplay contact remain open.' };
fs.mkdirSync(path.dirname(output), { recursive: true });
fs.writeFileSync(output, JSON.stringify(receipt, null, 2) + '\n');
verify(receipt);
