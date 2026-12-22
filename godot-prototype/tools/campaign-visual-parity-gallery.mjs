import fs from 'node:fs';
import path from 'node:path';
import crypto from 'node:crypto';
import { execFileSync } from 'node:child_process';

const project = path.resolve('godot-prototype');
const base = path.join(project, 'evidence/terrain3d/visual-parity-2026-12-22/matched-v2');
if (process.argv.includes('--verify-staged')) {
  const auditPath = path.relative(process.cwd(), path.join(base, 'capture-audit.json')).replaceAll('\\', '/');
  const audit = JSON.parse(execFileSync('git', ['show', `:${auditPath}`], { maxBuffer: 32 * 1024 * 1024 }));
  const failures = [];
  for (const [relative, expected] of Object.entries(audit.hashes)) {
    const bytes = execFileSync('git', ['show', `:godot-prototype/${relative}`], { maxBuffer: 32 * 1024 * 1024 });
    if (crypto.createHash('sha256').update(bytes).digest('hex') !== expected) failures.push(relative);
  }
  console.log(JSON.stringify({ stagedBindings: Object.keys(audit.hashes).length, failures }));
  process.exit(failures.length ? 1 : 0);
}
const read = p => JSON.parse(fs.readFileSync(p, 'utf8'));
const catalog = read(path.join(project, 'data/terrain3d/review/coverage-2026-12-21-22-v1.json'));
const entries = [{ id: 'etna', name: 'Etna — original POC preset' }, ...catalog.records];
const escape = s => String(s).replaceAll('&', '&amp;').replaceAll('<', '&lt;').replaceAll('"', '&quot;');
const hashes = {};
for (const relative of ['world.gd', 'northern_italy_world.gd', 'terrain.gdshader', 'native_region_map.gd', 'sicily_native_map.gd', 'sicily_native_ground_detail.gdshaderinc', 'campaign_native_owner.gd', 'campaign_native_features.gd', 'campaign_fine_stream.gd', 'campaign_coarse_stream.gd', 'campaign_water_lod.gd', 'tools/campaign-visual-parity-capture.gd', 'data/terrain3d/review/coverage-2026-12-21-22-v1.json']) {
  hashes[relative] = crypto.createHash('sha256').update(fs.readFileSync(path.join(project, relative))).digest('hex');
}
const failures = [];
const records = entries.map(entry => {
  const pair = {};
  for (const mode of ['original', 'native']) {
    const stem = path.join(base, mode, entry.id);
    pair[mode] = read(`${stem}.json`);
    for (const ext of ['json', 'png']) {
      const file = `${stem}.${ext}`;
      hashes[path.relative(project, file).replaceAll('\\', '/')] = crypto.createHash('sha256').update(fs.readFileSync(file)).digest('hex');
    }
    if (!pair[mode].settled) failures.push(`${entry.id}: ${mode} readiness timed out`);
  }
  const a = pair.original, b = pair.native;
  if (!a.coastBaselineReady) failures.push(`${entry.id}: original coast baseline missing`);
  if (a.gpu !== b.gpu || JSON.stringify(a.viewport) !== JSON.stringify(b.viewport)) failures.push(`${entry.id}: GPU/viewport mismatch`);
  const positionErrorKm = Math.hypot(...a.camera.position.map((v, i) => v - b.camera.position[i]));
  if (positionErrorKm > 1e-5 || Math.abs(a.camera.fov - b.camera.fov) > 1e-5) failures.push(`${entry.id}: source camera mismatch`);
  if (b.cameraMatch.positionErrorMetres > .1 || b.cameraMatch.basisError > 1e-5 || b.cameraMatch.fovError > 1e-5) failures.push(`${entry.id}: native camera mapping mismatch`);
  if (b.controller.referenceWorldVisible || b.controller.referenceCameraCurrent) failures.push(`${entry.id}: original renderer exposed in native pass`);
  return { id: entry.id, name: entry.name, originalReady: a.settled, nativeReady: b.settled, originalCoastBaselineReady: a.coastBaselineReady, sourceCameraPositionErrorKm: positionErrorKm, nativeCameraMatch: b.cameraMatch, nativeArea: b.controller.area };
});
const report = { captureChecksPassed: failures.length === 0, failures, records, hashes, visualParityCertified: false, scope: 'Capture readiness, matched cameras, GPU, viewport and native ownership only. Regional visual findings require image inspection; this report never certifies visual parity.' };
const reportPath = path.join(base, 'capture-audit.json');
if (fs.existsSync(reportPath)) throw new Error('Completed audit exists; choose a new evidence revision.');
fs.writeFileSync(reportPath, JSON.stringify(report, null, 2) + '\n');
const sections = entries.map(entry => `<section id="${escape(entry.id)}"><h2>${escape(entry.name)}</h2><div class="pair">${['original', 'native'].map(mode => `<figure><figcaption>${mode === 'original' ? 'Original POC renderer' : 'Continuous native map'}</figcaption><a href="${mode}/${entry.id}.png"><img loading="lazy" src="${mode}/${entry.id}.png" alt="${escape(entry.name)} — ${mode}"></a><a href="${mode}/${entry.id}.json">Camera and capture metadata</a></figure>`).join('')}</div></section>`).join('\n');
fs.writeFileSync(path.join(base, 'comparison.html'), `<!doctype html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width"><title>Original POC / native campaign comparison</title><style>body{font:16px system-ui;background:#171b1e;color:#e6e9e9;margin:24px}a{color:#9cd9ff}nav{display:flex;flex-wrap:wrap;gap:12px;position:sticky;top:0;background:#171b1ef2;padding:12px;z-index:1}section{scroll-margin-top:110px;margin:36px 0}.pair{display:grid;grid-template-columns:1fr 1fr;gap:14px}figure{margin:0}figcaption{font-weight:bold;padding:8px 0}img{width:100%;height:auto}h1{font-size:26px}p{max-width:1000px}@media(max-width:900px){.pair{grid-template-columns:1fr}}</style><h1>Original POC / continuous native map</h1><p>17 locations, matching absolute camera positions, field of view, 1600 × 900 viewport, D3D12 and the same RTX 3060. Click an image for full resolution. Water animation phase differs; distant flat native water is intentional. Capture readiness does not certify visual parity. See the written regional findings before accepting a match.</p><p><a href="capture-audit.json">Capture checks and image hashes</a></p><nav>${entries.map(e => `<a href="#${e.id}">${escape(e.id)}</a>`).join('')}</nav>${sections}</html>`);
console.log(JSON.stringify({ records: records.length, captureChecksPassed: report.captureChecksPassed, failures, gallery: path.join(base, 'comparison.html') }, null, 2));
if (failures.length) process.exitCode = 1;
