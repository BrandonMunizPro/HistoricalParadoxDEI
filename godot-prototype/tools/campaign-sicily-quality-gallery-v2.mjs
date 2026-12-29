import fs from 'node:fs';
import path from 'node:path';
import crypto from 'node:crypto';

const project = path.resolve('godot-prototype');
const base = path.join(project, 'evidence/terrain3d/sicily-quality-2026-12-28/v1');
const read = file => JSON.parse(fs.readFileSync(file, 'utf8'));
const hash = file => crypto.createHash('sha256').update(fs.readFileSync(file)).digest('hex');
const reportPath = path.join(base, 'capture-audit-v2.json');
if (fs.existsSync(reportPath)) throw Error('Completed audit exists; retain it and choose a new evidence revision.');
const catalog = read(path.join(project, 'data/terrain3d/review/sicily-quality-2026-12-28-v1.json'));
const phases = ['original', 'native-before', 'native-after', 'native-ground'];
const failures = [];
let checks = 0;
const check = (value, message) => { checks++; if (!value) failures.push(message); };
const hashes = {};
const bind = file => { hashes[path.relative(project, file).replaceAll('\\', '/')] = hash(file); };
for (const name of ['tools/campaign-sicily-quality-capture.gd', 'tools/campaign-sicily-quality-gallery-v2.mjs', 'tools/campaign-sicily-lighting-validate.gd', 'tools/campaign-sicily-retirement-validate.gd', 'data/terrain3d/review/sicily-quality-2026-12-28-v1.json', 'campaign_native_owner.gd', 'campaign_fine_stream.gd', 'campaign_sicily_lighting.gd', 'campaign_sicily_ground.gd']) bind(path.join(project, name));
const frozenPath = path.join(base, 'frozen-inputs.json');
bind(frozenPath);
const frozen = read(frozenPath);
for (const [name, expected] of Object.entries(frozen.hashes)) {
  const file = path.join(project, name);
  check(hash(file) === expected, `Frozen native/source/ocean input unchanged: ${name}`);
  bind(file);
}
const captured = Object.fromEntries(phases.map(phase => {
  const file = path.join(base, phase, 'captures.json');
  bind(file);
  const data = read(file);
  check(data.records.length === catalog.records.length, `${phase}: complete pose census`);
  return [phase, data];
}));
const etnaRevision = read(path.join(base, 'native-etna-v3/captures.json'));
bind(path.join(base, 'native-etna-v3/captures.json'));
for (const ext of ['json', 'png']) bind(path.join(base, 'native-ground', `etna.${ext}`));
check(etnaRevision.records.length === 1 && etnaRevision.records[0].id === 'etna', 'Targeted Etna material-join revision contains one exact witness');
for (const name of ['capture-audit.json', 'diagnostic-sources/index.json', 'diagnostic-sources/campaign_sicily_ground.gd', 'diagnostic-sources/tools/campaign-sicily-quality-capture.gd', 'native-etna-v2/etna.json', 'native-etna-v2/etna.png', 'native-etna-v2/captures.json']) bind(path.join(base, name));
const folder = (phase, id) => phase === 'native-ground' && id === 'etna' ? 'native-etna-v3' : phase;
const records = catalog.records.map(entry => {
  const modes = {};
  for (const phase of phases) {
    const stem = path.join(base, folder(phase, entry.id), entry.id);
    const item = read(stem + '.json');
    modes[phase] = item;
    bind(stem + '.json'); bind(stem + '.png');
    check(item.id === entry.id && JSON.stringify(item.pose) === JSON.stringify(entry.pose), `${phase}/${entry.id}: exact catalog pose`);
    check(item.settled, `${phase}/${entry.id}: reached readiness`);
  }
  const original = modes.original, before = modes['native-before'], after = modes['native-ground'];
  check(original.coastBaselineReady, `${entry.id}: original coast baseline prepared`);
  for (const [phase, item] of Object.entries(modes).filter(([key]) => key !== 'original')) {
    check(item.gpu === original.gpu && JSON.stringify(item.viewport) === JSON.stringify(original.viewport), `${phase}/${entry.id}: matching GPU/viewport`);
    check(Math.hypot(...item.camera.position.map((v, i) => v - original.camera.position[i])) < 1e-5, `${phase}/${entry.id}: exact original eye position`);
    check(['pitch', 'yaw', 'distance', 'fov', 'near', 'far'].every(key => Math.abs(item.camera[key] - original.camera[key]) < 1e-5), `${phase}/${entry.id}: matching camera scalars`);
    check(item.cameraMatch.positionErrorMetres <= .1 && item.cameraMatch.basisError <= 1e-5 && item.cameraMatch.fovError <= 1e-5, `${phase}/${entry.id}: native camera mapping`);
    check(item.controller.presented && item.controller.area === 'sicily' && !item.controller.referenceWorldVisible && !item.controller.referenceCameraCurrent, `${phase}/${entry.id}: native-only Sicily ownership`);
    check(item.controller.campaignCameraUnchanged && item.controller.campaignPublicationUnchanged, `${phase}/${entry.id}: original services retained`);
    check(item.controller.fineStream.profile.maxResidentTiles <= 4, `${phase}/${entry.id}: fine tile bound retained`);
  }
  check(before.nativeSurface.status === 'ready' && JSON.stringify(before.nativeSurface) === JSON.stringify(after.nativeSurface), `${entry.id}: same native ground/query sample`);
  check(before.nativeLights.length === 1 && after.nativeLights.length === 1, `${entry.id}: one native sun`);
  const a = before.nativeLights[0], b = after.nativeLights[0];
  const rotation = b.rotation.match(/-?\d+(?:\.\d+)?/g).map(Number);
  check(rotation.every((v, i) => Math.abs(v - [-28, -48, 0][i]) < .001), `${entry.id}: POC sun direction`);
  check(Math.abs(b.shadowMaxMetres - Math.min(360, Math.max(3, entry.pose[2] * 1.6)) * 1000) < .01, `${entry.id}: POC shadow range in metres`);
  check(a.energy === b.energy && a.shadows === b.shadows, `${entry.id}: accepted native energy/shadow enable retained`);
  check(after.controller.sicilyLighting.active && !after.controller.sicilyLighting.error, `${entry.id}: production Sicily lighting adapter active`);
  check(after.controller.sicilyGround.active && !after.controller.sicilyGround.error, `${entry.id}: production Sicily coarse material adapter active`);
  const landmark = after.controller.fineStream.activeSource === 'etna';
  check(Math.abs(after.nativeMaterialParameters.parentAutoHeightReduction - (landmark ? .05 : 0)) < 1e-6 && Math.abs(after.nativeMaterialParameters.parentAutoSlope - (landmark ? .45 : 1 / .6)) < 1e-5, `${entry.id}: inland slope cutoff and protected Etna parent blend`);
  check(Math.abs(after.nativeMaterialParameters.fineAutoHeightReduction - .05) < 1e-6 && Math.abs(after.nativeMaterialParameters.fineAutoSlope - .45) < 1e-6, `${entry.id}: original Etna and accepted fine coast parameters retained`);
  return { id: entry.id, name: entry.name, nativeSurface: after.nativeSurface, beforeLight: a, afterLight: b, cameraMatch: after.cameraMatch };
});
for (const phase of phases.slice(1)) {
  const data = captured[phase].records;
  check(new Set(data.map(item => item.controller.nativeCamera)).size === 1, `${phase}: persistent native camera`);
  check(new Set(data.map(item => item.controller.nativeWorld)).size === 1, `${phase}: persistent native world`);
}
const phaseLogs = {};
for (const phase of [...phases, 'native-etna-v3']) {
  const file = path.join(base, 'logs', phase + '.log');
  bind(file);
  const log = fs.readFileSync(file, 'utf8');
  const lastCapture = log.lastIndexOf('VISUAL_COMPARISON_CAPTURE');
  const before = log.slice(0, lastCapture).split(/\r?\n/).filter(line => /^(?:ERROR:|SCRIPT ERROR:|SHADER ERROR:)/.test(line) && !line.includes('Failed to read the root certificate store.'));
  const errors = log.split(/\r?\n/).filter(line => /^(?:ERROR:|SCRIPT ERROR:|SHADER ERROR:)/.test(line) && !line.includes('Failed to read the root certificate store.'));
  check(lastCapture >= 0 && before.length === 0, `${phase}: no engine/script/shader errors before final capture, excluding known certificate startup error`);
  phaseLogs[phase] = { engineErrorsBeforeFinalCapture: before, engineErrorsAfterFinalCapture: errors.length, nullMeshErrors: errors.filter(line => line.includes('Parameter "mesh" is null')).length, renderingLeakWarning: /(?:Leaked instance dependency|RIDs of type .* were leaked)/.test(log), certificateStartupError: log.includes('Failed to read the root certificate store.') };
}
const report = { passed: failures.length === 0, checks, failures, records, hashes, phaseLogs, finalEtnaRevision: 'native-etna-v3', visualParityCertified: false, wholeSicilyImplemented: false, userApproved: false, scope: 'Matched Sicily captures, unchanged frozen inputs, shared native query samples, native ownership, POC sun/shadow conversion and automatic rock blend. Earlier capture shutdown failures are retained above; this report does not certify lifecycle, coast geometry, performance or full gameplay/contact approval.' };
fs.writeFileSync(reportPath, JSON.stringify(report, null, 2) + '\n');
const escape = value => String(value).replaceAll('&', '&amp;').replaceAll('<', '&lt;').replaceAll('"', '&quot;');
const sections = catalog.records.map(entry => `<section id="${escape(entry.id)}"><h2>${escape(entry.name)}</h2><div class="views">${phases.map(phase => `<figure><figcaption>${escape(phase)}${folder(phase, entry.id) !== phase ? ' (protected Etna revision 3)' : ''}</figcaption><a href="${folder(phase, entry.id)}/${entry.id}.png"><img loading="lazy" src="${folder(phase, entry.id)}/${entry.id}.png" alt="${escape(entry.name)} ${phase}"></a><a href="${folder(phase, entry.id)}/${entry.id}.json">Capture metadata</a></figure>`).join('')}</div></section>`).join('\n');
fs.writeFileSync(path.join(base, 'comparison-v2.html'), `<!doctype html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width"><title>Sicily quality: POC / before / lighting / ground</title><style>body{font:16px system-ui;background:#171b1e;color:#e6e9e9;margin:24px}a{color:#9cd9ff}nav{display:flex;flex-wrap:wrap;gap:12px;position:sticky;top:0;background:#171b1ef2;padding:12px}section{scroll-margin-top:80px;margin:36px 0}.views{display:grid;grid-template-columns:repeat(2,1fr);gap:12px}figure{margin:0}figcaption{font-weight:bold;padding:8px 0}img{width:100%;height:auto}p{max-width:1100px}@media(max-width:1000px){.views{grid-template-columns:1fr}}</style><h1>Sicily quality pass: POC / before / lighting / ground</h1><p>Eight matched absolute camera views on the same GPU and viewport. Corrections: source POC sun direction and camera-scaled shadows, then source-slope-based coarse grass/cliff blending in Sicily. Native-after is the lighting-only intermediate; native-ground is the final combined result; Etna uses the protected revision 3 to retain its established volcanic rock treatment. Accepted native water, environment, light energy/color, terrain and identities retained. Water/wind phases differ. POC cyan overlays are reference defects. Screenshots are not performance benchmarks. Capture checks do not establish whole-island visual quality or user approval.</p><p><a href="capture-audit-v2.json">Technical capture checks and hashes</a></p><nav>${catalog.records.map(r => `<a href="#${r.id}">${escape(r.id)}</a>`).join('')}</nav>${sections}</html>`);
console.log(JSON.stringify({ passed: report.passed, checks, failures, poses: records.length, bindings: Object.keys(hashes).length, gallery: path.join(base, 'comparison-v2.html') }));
if (failures.length) process.exitCode = 1;
