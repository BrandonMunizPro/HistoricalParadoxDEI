import fs from 'node:fs';
import path from 'node:path';
import crypto from 'node:crypto';
import { unzipSync } from 'fflate';
import { open } from 'shapefile';

const project = 'godot-prototype/';
const output = project + 'data/terrain3d/sicily-native/island-coast-v2/';
const work = '.runtime/terrain3d/sicily-island-coast-v2/';
if (fs.existsSync(output + 'stage.json') || fs.existsSync(output + 'manifest.json')) throw Error('Retain existing derivative; use a new revision');
fs.mkdirSync(output, { recursive: true });
const read = file => JSON.parse(fs.readFileSync(file, 'utf8'));
const sha = file => crypto.createHash('sha256').update(fs.readFileSync(file)).digest('hex');
const floats = file => { const b = fs.readFileSync(file); return new Float32Array(b.buffer, b.byteOffset, b.length / 4); };
const smooth = (a, b, x) => { const t = Math.max(0, Math.min(1, (x - a) / (b - a))); return t * t * (3 - 2 * t); };
const mix = (a, b, t) => a + (b - a) * t;
function projectGeo(lon, lat) {
  const p = lat * Math.PI / 180, p0 = 41.5 * Math.PI / 180, dl = (lon - 13.5) * Math.PI / 180;
  const c = Math.acos(Math.max(-1, Math.min(1, Math.sin(p0) * Math.sin(p) + Math.cos(p0) * Math.cos(p) * Math.cos(dl))));
  const k = c < 1e-10 ? 1 : c / Math.sin(c);
  return [6371.0088 * k * Math.cos(p) * Math.sin(dl), -6371.0088 * k * (Math.cos(p0) * Math.sin(p) - Math.sin(p0) * Math.cos(p) * Math.cos(dl))];
}
const origin = projectGeo(15.305, 37.854);
function geographic(x, z) {
  const east = x / 1000 + origin[0], north = -(z / 1000 + origin[1]), rho = Math.max(1e-10, Math.hypot(east, north)), c = rho / 6371.0088, p0 = 41.5 * Math.PI / 180;
  return [(13.5 * Math.PI / 180 + Math.atan2(east * Math.sin(c), rho * Math.cos(p0) * Math.cos(c) - north * Math.sin(p0) * Math.sin(c))) * 180 / Math.PI, Math.asin(Math.cos(c) * Math.sin(p0) + north * Math.sin(c) * Math.cos(p0) / rho) * 180 / Math.PI];
}
function simplify(p, tolerance = .018) {
  if (p.length < 3) return p;
  const a = p[0], b = p.at(-1), dx = b[0] - a[0], dz = b[1] - a[1]; let best = 0, index = 0;
  for (let i = 1; i < p.length - 1; i++) {
    const t = Math.max(0, Math.min(1, ((p[i][0] - a[0]) * dx + (p[i][1] - a[1]) * dz) / (dx * dx + dz * dz || 1)));
    const distance = Math.hypot(p[i][0] - a[0] - t * dx, p[i][1] - a[1] - t * dz);
    if (distance > best) { best = distance; index = i; }
  }
  return best > tolerance ? [...simplify(p.slice(0, index + 1), tolerance).slice(0, -1), ...simplify(p.slice(index), tolerance)] : [a, b];
}
const catalogPath = project + 'data/world-coasts/manifest.json', catalog = read(catalogPath);
const archivePath = 'data/geography/source-cache/gshhg.zip';
if (sha(archivePath) !== catalog.archiveSha256) throw Error('Original coastline archive mismatch');
const zip = unzipSync(fs.readFileSync(archivePath), { filter: f => /GSHHS_f_L1\.(shp|dbf)$/.test(f.name) });
const shape = await open(zip['GSHHS_shp/f/GSHHS_f_L1.shp'].buffer, zip['GSHHS_shp/f/GSHHS_f_L1.dbf'].buffer);
const rings = [], segments = [], needed = new Map();
while (true) {
  const row = await shape.read(); if (row.done) break;
  const geometry = row.value.geometry; if (!geometry) continue;
  for (const polygon of geometry.type === 'MultiPolygon' ? geometry.coordinates : [geometry.coordinates]) for (const ring of polygon) {
    const bounds = [180, 90, -180, -90];
    for (const p of ring) { bounds[0] = Math.min(bounds[0], p[0]); bounds[1] = Math.min(bounds[1], p[1]); bounds[2] = Math.max(bounds[2], p[0]); bounds[3] = Math.max(bounds[3], p[1]); }
    if (bounds[0] < 12 || bounds[2] > 15.8 || bounds[1] < 36.4 || bounds[3] > 38.35) continue;
    const simplified = simplify(ring.map(p => projectGeo(...p))), rounded = [simplified[0]];
    for (let i = 1; i < simplified.length; i++) { const a = simplified[i - 1], b = simplified[i]; rounded.push(a.map((v, k) => v * .75 + b[k] * .25), a.map((v, k) => v * .25 + b[k] * .75)); }
    rounded.push(simplified.at(-1));
    const global = rounded.map(p => p.map(Math.fround));
    const local = global.map(p => p.map((v, k) => (v - origin[k]) * 1000));
    rings.push({ sourceId: row.value.properties.id ?? row.value.properties.ID, sourceBounds: bounds, points: local });
    for (let i = 1; i < global.length; i++) {
      const a = local[i - 1], b = local[i], dx = b[0] - a[0], dz = b[1] - a[1];
      if (Math.hypot(dx, dz) < 1) continue;
      const segment = { a, b, dx, dz, length2: dx * dx + dz * dz, matched: false };
      needed.set([...global[i - 1], ...global[i]].join(','), segment); segments.push(segment);
    }
  }
}
for (const chunk of catalog.chunks) {
  const values = floats(project + 'data/world-coasts/' + chunk.file);
  for (let i = 0; i < values.length; i += 12) {
    if (values[i] < -160 || values[i] > 210 || values[i + 1] < 340 || values[i + 1] > 570) continue;
    const match = needed.get([values[i], values[i + 1], values[i + 2], values[i + 3]].join(','));
    if (match) Object.assign(match, { nx: values[i + 4], nz: values[i + 5], beach: values[i + 8], rock: values[i + 9], matched: true });
  }
}
if (!segments.length || segments.some(s => !s.matched)) throw Error(`Original catalog segment mismatch: ${segments.filter(s => !s.matched).length}/${segments.length}`);
const sourceManifest = read(project + 'data/mediterranean_islands/manifest.json');
const sourceHeights = floats(project + 'data/mediterranean_islands/source-metres.bin');
function sourceHeight(x, z) {
  const [lon, lat] = geographic(x, z), b = sourceManifest.bounds;
  const px = Math.max(0, Math.min(sourceManifest.width - 1.00001, (lon - b.west) / (b.east - b.west) * (sourceManifest.width - 1)));
  const py = Math.max(0, Math.min(sourceManifest.height - 1.00001, (b.north - lat) / (b.north - b.south) * (sourceManifest.height - 1)));
  const ix = Math.floor(px), iy = Math.floor(py), u = px - ix, v = py - iy, w = sourceManifest.width;
  return Math.max(1, mix(mix(sourceHeights[iy * w + ix], sourceHeights[iy * w + ix + 1], u), mix(sourceHeights[(iy + 1) * w + ix], sourceHeights[(iy + 1) * w + ix + 1], u), v) * 1.5);
}
const original = floats(work + 'original-parent.rf'), parent = new Float32Array(original.length), shore = new Uint8Array(original.length);
function sample(array, x, z) {
  const px = Math.max(0, Math.min(4094.99999, (x + 307200) / 100)), py = Math.max(0, Math.min(3070.99999, (z + 102400) / 100));
  const ix = Math.floor(px), iy = Math.floor(py), u = px - ix, v = py - iy;
  return mix(mix(array[iy * 4096 + ix], array[iy * 4096 + ix + 1], u), mix(array[(iy + 1) * 4096 + ix], array[(iy + 1) * 4096 + ix + 1], u), v);
}
const bins = new Map(), tiles = new Map(), rows = new Map(), radius = 1200, cell = 2000, span = 25600;
for (const segment of segments) {
  const midX = (segment.a[0] + segment.b[0]) / 2, midZ = (segment.a[1] + segment.b[1]) / 2;
  segment.relief = sourceHeight(midX + segment.nx * 300, midZ + segment.nz * 300);
  segment.sand = Math.min(segment.beach, 1 - smooth(25, 85, segment.relief));
  for (let y = Math.floor((Math.min(segment.a[1], segment.b[1]) - radius) / cell); y <= Math.floor((Math.max(segment.a[1], segment.b[1]) + radius) / cell); y++) for (let x = Math.floor((Math.min(segment.a[0], segment.b[0]) - radius) / cell); x <= Math.floor((Math.max(segment.a[0], segment.b[0]) + radius) / cell); x++) {
    const key = x + ',' + y; if (!bins.has(key)) bins.set(key, []); bins.get(key).push(segment);
  }
  for (let y = Math.floor((Math.min(segment.a[1], segment.b[1]) - 1800) / span); y <= Math.floor((Math.max(segment.a[1], segment.b[1]) + 1800) / span); y++) for (let x = Math.floor((Math.min(segment.a[0], segment.b[0]) - 1800) / span); x <= Math.floor((Math.max(segment.a[0], segment.b[0]) + 1800) / span); x++) tiles.set(x + ',' + y, [x, y]);
}
function inside(x, z) {
  let intersections = rows.get(z);
  if (!intersections) {
    intersections = [];
    for (const ring of rings) { const p = ring.points; for (let i = 0, j = p.length - 1; i < p.length; j = i++) { const a = p[j], b = p[i]; if ((a[1] > z) !== (b[1] > z)) intersections.push(a[0] + (z - a[1]) * (b[0] - a[0]) / (b[1] - a[1])); } }
    intersections.sort((a, b) => a - b); rows.set(z, intersections);
  }
  let lo = 0, hi = intersections.length;
  while (lo < hi) { const middle = (lo + hi) >>> 1; if (intersections[middle] <= x) lo = middle + 1; else hi = middle; }
  return (lo & 1) !== 0;
}
function profile(x, z) {
  const list = bins.get(Math.floor(x / cell) + ',' + Math.floor(z / cell)); let best = radius * radius, near = null;
  if (list) for (const segment of list) {
    const t = Math.max(0, Math.min(1, ((x - segment.a[0]) * segment.dx + (z - segment.a[1]) * segment.dz) / segment.length2));
    const dx = x - segment.a[0] - segment.dx * t, dz = z - segment.a[1] - segment.dz * t, ds = dx * dx + dz * dz;
    if (ds < best) { best = ds; near = segment; }
  }
  let height = sample(original, x, z), land = inside(x, z);
  if (land && height <= 0) height = sourceHeight(x, z);
  if (!near) return { height, bits: height < 0 ? 0 : 1, shore: 0 };
  const d = Math.sqrt(best) * (land ? 1 : -1), beach = near.sand, raw = Math.max(1, height);
  const sandHeight = Math.max(Math.min(5.5, d * .03), raw * smooth(0, 600, d));
  const cliffHeight = Math.max(raw, Math.max(8, Math.min(55, near.relief * .35)) * (1 - smooth(80, 350, d))) * smooth(0, 25, d);
  const coast = land ? mix(cliffHeight, sandHeight, beach) : -80 * (1 - Math.exp(d / mix(60, 200, beach)));
  height = mix(height, coast, 1 - smooth(700, 1200, Math.abs(d)));
  let bits = height < 0 ? 0 : 1;
  if (beach > .5 && Math.abs(d) < 300 && height < 12) bits = ((1 << 27) | (2 << 22) | (Math.round(smooth(25, 160, Math.max(0, d)) * 255) << 14)) >>> 0;
  return { height, bits, shore: Math.round(beach * (1 - smooth(250, 700, Math.abs(d))) * 255) };
}
const controls = new Uint32Array(parent.length);
for (let y = 0; y < 3072; y++) {
  for (let x = 0; x < 4096; x++) { const index = y * 4096 + x, value = profile(-307200 + x * 100, -102400 + y * 100); parent[index] = value.height; controls[index] = value.bits; shore[index] = value.shore; }
  if (y % 256 === 0) console.log('SICILY_COAST_PARENT_ROW', y);
}
fs.writeFileSync(output + 'water-shore-type.r8', shore);
fs.writeFileSync(output + 'rings.json', JSON.stringify({ originLonLat: [15.305, 37.854], rings }) + '\n');
const groups = [];
function saveTile(group, location, heights, control) {
  const stem = group.id + '-' + location.join('-'), height = stem + '.height', bits = stem + '.control';
  fs.writeFileSync(work + height, Buffer.from(heights.buffer, heights.byteOffset, heights.byteLength));
  fs.writeFileSync(work + bits, Buffer.from(control.buffer, control.byteOffset, control.byteLength));
  const samples = [], size = group.regionSize;
  for (const y of [0, 1, 127, size >> 1, size - 2, size - 1]) for (const x of [0, 1, 127, size >> 1, size - 2, size - 1]) samples.push([(location[0] * size + x) * group.spacingMetres, (location[1] * size + y) * group.spacingMetres, heights[y * size + x]]);
  group.tiles.push({ location, height, control: bits, samples });
}
const coarse = { id: 'parent', terrainId: 'sicily', regionSize: 1024, spacingMetres: 100, startMetres: [-307200, -102400], imageSize: [4096, 3072], tiles: [] };
for (let y = -1; y <= 1; y++) for (let x = -3; x <= 0; x++) {
  const height = new Float32Array(1024 * 1024), bits = new Uint32Array(height.length);
  for (let row = 0; row < 1024; row++) { const offset = ((y + 1) * 1024 + row) * 4096 + (x + 3) * 1024; height.set(parent.subarray(offset, offset + 1024), row * 1024); bits.set(controls.subarray(offset, offset + 1024), row * 1024); }
  saveTile(coarse, [x, y], height, bits);
}
groups.push(coarse);
for (const item of [{ id: 'taormina', revision: 'taormina-v7', spacing: 8, size: 1024, blend: 500 }, { id: 'etna', revision: 'etna-v2', spacing: 25, size: 512, blend: 1000 }]) {
  const manifest = read(project + 'data/terrain3d/sicily-native/' + item.revision + '/manifest.json');
  const group = { id: item.id, terrainId: item.id, regionSize: item.size, spacingMetres: item.spacing, startMetres: manifest.startMetres, imageSize: manifest.imageSize, tiles: [] };
  for (let ty = 0; ty < manifest.imageSize[1] / item.size; ty++) for (let tx = 0; tx < manifest.imageSize[0] / item.size; tx++) {
    const location = [manifest.startMetres[0] / item.spacing / item.size + tx, manifest.startMetres[1] / item.spacing / item.size + ty];
    const stem = item.id + '-' + location.join('-'), heights = new Float32Array(floats(work + stem + '.height'));
    const data = fs.readFileSync(work + stem + '.control'), bits = new Uint32Array(data.buffer, data.byteOffset, data.length / 4);
    for (let y = 0; y < item.size; y++) for (let x = 0; x < item.size; x++) {
      const xx = tx * item.size + x, yy = ty * item.size + y, edge = Math.min(xx, yy, manifest.imageSize[0] - 1 - xx, manifest.imageSize[1] - 1 - yy) * item.spacing;
      if (edge >= item.blend) continue;
      const px = (location[0] * item.size + x) * item.spacing, pz = (location[1] * item.size + y) * item.spacing;
      heights[y * item.size + x] += (sample(parent, px, pz) - sample(original, px, pz)) * (1 - smooth(0, item.blend, edge));
    }
    saveTile(group, location, heights, bits);
  }
  groups.push(group);
}
const coast = { id: 'coast', terrainId: 'sicily_coast', regionSize: 1024, spacingMetres: 25, startMetres: [-307200, -102400], imageSize: [16384, 12288], tiles: [] };
for (const location of [...tiles.values()].sort((a, b) => a[1] - b[1] || a[0] - b[0])) {
  const heights = new Float32Array(1024 * 1024), bits = new Uint32Array(heights.length);
  for (let y = 0; y < 1024; y++) for (let x = 0; x < 1024; x++) {
    const px = (location[0] * 1024 + x) * 25, pz = (location[1] * 1024 + y) * 25, value = profile(px, pz);
    const edge = Math.min(x, y, 1023 - x, 1023 - y) * 25;
    heights[y * 1024 + x] = mix(sample(parent, px, pz), value.height, smooth(0, 200, edge)); bits[y * 1024 + x] = value.bits;
  }
  saveTile(coast, location, heights, bits); console.log('SICILY_COAST_FINE_TILE', location.join(','), coast.tiles.length, tiles.size);
}
groups.push(coast);
const sources = {};
for (const file of ['data/world-coasts/manifest.json', 'data/mediterranean_islands/manifest.json', 'data/mediterranean_islands/source-metres.bin', 'data/terrain3d/sicily-native/detail-v6/manifest.json']) sources['res://' + file] = sha(project + file);
for (const revision of ['sicily-v2', 'taormina-v7', 'etna-v2']) {
  const file = 'data/terrain3d/sicily-native/' + revision + '/manifest.json', m = read(project + file); sources['res://' + file] = sha(project + file);
  for (const [name, digest] of Object.entries(m.nativeHashes)) sources[m.nativeDirectory + '/' + name] = digest;
}
for (const name of ['water-shore-type.r8', 'rings.json']) sources['res://data/terrain3d/sicily-native/island-coast-v2/' + name] = sha(output + name);
for (const license of ['GSHHG-LICENSE.TXT', 'GSHHG-COPYING.LESSERv3']) fs.copyFileSync(project + 'data/world-coasts/' + license, output + license);
const stage = { schemaVersion: 1, id: 'sicily-island-coast-v2', frameOriginLonLat: [15.305, 37.854], metresPerRenderUnit: 1, heightPresentationScale: 1.5, sourceArchiveSha256: catalog.archiveSha256, matchedOriginalSegments: segments.length, sourceRingCount: rings.length, sources, groups, regionCutover: false, scope: 'Original closed GSHHG rings and exact original float32 shore segments/classes. Graded native 100 m parent and sparse 25 m coast interpolation; original native inland relief, accepted fine core and Etna core retained. Authored shoreline grade and -80 m shelf, not measured bathymetry or newly measured 25 m relief. Fine tile edges blend over 200 m to actual parent; existing detail perimeter adjusted to the new parent under this new derivative only.' };
fs.writeFileSync(output + 'stage.json', JSON.stringify(stage, null, 2) + '\n');
console.log(JSON.stringify({ groups: groups.map(g => ({ id: g.id, tiles: g.tiles.length })), segments: segments.length, rings: rings.length, stage: output + 'stage.json' }));
