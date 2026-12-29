import fs from 'node:fs';
import path from 'node:path';
import crypto from 'node:crypto';

const project = path.resolve('godot-prototype');
const relative = 'evidence/terrain3d/sicily-quality-2026-12-28/v1/';
const output = path.join(project, relative, 'receipt-v2.json');
const read = file => JSON.parse(fs.readFileSync(path.join(project, file), 'utf8'));
const hash = file => crypto.createHash('sha256').update(fs.readFileSync(path.join(project, file))).digest('hex');
function verify(receipt) {
  const failures = Object.entries(receipt.inputs).filter(([file, expected]) => hash(file) !== expected).map(([file]) => file);
  console.log(JSON.stringify({ verified: failures.length === 0, bindings: Object.keys(receipt.inputs).length, checks: receipt.checks, failures }));
  if (failures.length) throw Error('Sicily quality receipt bindings changed');
}
if (process.argv.includes('--verify')) {
  verify(JSON.parse(fs.readFileSync(output, 'utf8')));
} else {
  if (fs.existsSync(output)) throw Error('Completed receipt retained; choose a new revision');
  const fine = process.argv.find(arg => arg.startsWith('--fine-report='))?.slice('--fine-report='.length);
  if (!fine || !fine.startsWith('evidence/terrain3d/shared-fine-stream/') || !fine.endsWith('/validation.json')) throw Error('Supply the explicit completed final fine-travel report');
  const reports = [
    'evidence/terrain3d/sicily-lighting/2026-12-28T11-08-33/validation.json',
    'evidence/terrain3d/sicily-fine-retirement/2026-12-28T11-21-27/validation.json',
    relative + 'capture-audit-v2.json',
    fine,
  ];
  const results = reports.map(read);
  if (results.some(report => !report.passed || report.failures.length)) throw Error('Passing reports required');
  const travel = results[3].details;
  if (travel.rendererSwitches !== 0 || travel.minimumVisibleInstances < 7156 || travel.raster.maximumSourceErrorMetres !== 0 || travel.finalStream.profile.maxResidentTiles > 4 || travel.finalStream.terrainId !== travel.stream.terrainId) throw Error('Bounded original-raster/native-owner travel regression failed');
  const inputs = {};
  const bind = file => { inputs[file] = hash(file); };
  for (const [file, expected] of Object.entries(results[2].hashes)) {
    if (hash(file) !== expected) throw Error('Capture/source binding changed: ' + file);
    inputs[file] = expected;
  }
  for (const file of reports) bind(file);
  for (const file of [relative + 'settlement-census.json', relative + 'comparison-v2.html', relative + 'logs/fine-regression-final-console-after-launch.txt', 'tools/terrain3d-sicily-quality-receipt.mjs']) bind(file);
  const census = read(relative + 'settlement-census.json');
  if (!census.passed || census.sourceCount !== 15 || census.nativeCount !== 15 || census.approvedAnchors !== 2) throw Error('Complete Sicily identity census required');
  for (const file of [relative + 'logs/lighting-unit.log', relative + 'logs/retirement.log', relative + 'logs/fine-regression-final.log', relative + 'logs/native-etna-v3.log']) {
    bind(file);
    const log = fs.readFileSync(path.join(project, file), 'utf8');
    const errors = log.split(/\r?\n/).filter(line => /^(?:ERROR:|SCRIPT ERROR:|SHADER ERROR:)/.test(line) && !line.includes('Failed to read the root certificate store.'));
    if (errors.length || /(?:Leaked instance dependency|RIDs of type .* were leaked)/.test(log)) throw Error('Positive validation log has rendering/script/shader errors or leaks: ' + file);
  }
  const receipt = {
    schemaVersion: 1,
    status: 'verified_sicily_quality_substeps',
    regionCutover: false,
    wholeRegionImplemented: false,
    userApproved: false,
    reports,
    checks: results.map(report => report.checks),
    inputs,
    scope: 'Sicily POC sun/shadow range, inland grass/cliff classification with protected Etna treatment, unchanged native/source/ocean data, matched GPU samples, identity census and native instance retirement/travel. Earlier failed shutdowns and rejected Etna material variants remain recorded. Coarse shoreline geometry, full contacts/gameplay, measured performance, all-region lifecycle and user visual approval remain open.',
  };
  fs.writeFileSync(output, JSON.stringify(receipt, null, 2) + '\n');
  verify(receipt);
}
