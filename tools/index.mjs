// Comprueba los plugins y genera index.json, el catálogo que lee WetNotes.
//   node tools/index.mjs           genera
//   node tools/index.mjs --check   falla si index.json no está al día
//   node tools/index.mjs --zip     además crea dist/<id>.zip con cada plugin (usa «tar», incluido en Windows)
import { createHash } from 'node:crypto';
import { execFileSync } from 'node:child_process';
import { existsSync, mkdirSync, readFileSync, readdirSync, rmSync, statSync, writeFileSync } from 'node:fs';
import { join, resolve } from 'node:path';

const root = resolve(import.meta.dirname, '..');
const dir = join(root, 'plugins');
const errors = [];
const walk = (d, base = '') => readdirSync(d, { withFileTypes: true }).flatMap((e) => (e.isDirectory() ? walk(join(d, e.name), `${base}${e.name}/`) : [`${base}${e.name}`]));

const plugins = readdirSync(dir).filter((id) => statSync(join(dir, id)).isDirectory()).sort().map((id) => {
  const at = (f) => join(dir, id, f);
  const bad = (m) => errors.push(`${id}: ${m}`);
  let m;
  try { m = JSON.parse(readFileSync(at('plugin.json'), 'utf8')); } catch (e) { bad(`plugin.json: ${e.message}`); return null; }
  if (m.id !== id) bad('la carpeta debe llamarse como «id»');
  if (!/^[a-z0-9][a-z0-9-]{0,59}$/.test(m.id ?? '')) bad('«id» solo admite minúsculas, números y guiones');
  if (!/^\d+\.\d+\.\d+$/.test(m.version ?? '')) bad('«version» debe ser como 1.0.0');
  for (const k of ['name', 'description', 'main']) if (!m[k]) bad(`falta «${k}»`);
  for (const f of [m.main, m.style]) if (f && !existsSync(at(f))) bad(`no existe ${f}`);
  if (!/\.(lua|m?js)$/.test(m.main ?? '')) bad('«main» debe ser .lua o .js');
  const shots = m.shots ?? [];
  shots.forEach((t, i) => { const f = join(root, 'capturas', id, `${i + 1}.webp`); if (typeof t !== 'string' || !t) bad(`la captura ${i + 1} no tiene texto`); if (!existsSync(f)) bad(`falta capturas/${id}/${i + 1}.webp`); else if (statSync(f).size > 400_000) bad(`capturas/${id}/${i + 1}.webp ocupa más de 400 KB`); });
  const files = walk(join(dir, id)).sort().map((path) => {
    const b = readFileSync(at(path));
    return { path, sha256: createHash('sha256').update(b).digest('hex'), size: b.length };
  });
  const details = existsSync(at('README.en.md')) ? readFileSync(at('README.en.md'), 'utf8').trim() : undefined;
  if (m.en?.shots && m.en.shots.length !== shots.length) bad('«en» no tiene tantos textos como capturas');
  return { ...m, en: m.en && { ...m.en, details }, icon: existsSync(at('icon.svg')) ? readFileSync(at('icon.svg'), 'utf8').trim() : undefined, details: existsSync(at('README.md')) ? readFileSync(at('README.md'), 'utf8').trim() : undefined, files };
});
if (errors.length) { console.error(errors.join('\n')); process.exit(1); }

const json = `${JSON.stringify({ version: 1, plugins }, null, 2)}\n`, out = join(root, 'index.json');
if (process.argv.includes('--check')) {
  if (!existsSync(out) || readFileSync(out, 'utf8') !== json) { console.error('index.json no está al día: ejecuta «node tools/index.mjs»'); process.exit(1); }
} else writeFileSync(out, json);
if (process.argv.includes('--zip')) {
  const dist = join(root, 'dist');
  rmSync(dist, { recursive: true, force: true });
  mkdirSync(dist);
  const tar = process.platform === 'win32' ? join(process.env.SystemRoot, 'System32', 'tar.exe') : 'zip';
  for (const p of plugins) execFileSync(tar, process.platform === 'win32' ? ['-a', '-c', '-f', join(dist, `${p.id}.zip`), ...p.files.map((f) => f.path)] : ['-q', join(dist, `${p.id}.zip`), ...p.files.map((f) => f.path)], { cwd: join(dir, p.id) });
}
console.log(`${plugins.length} plugins: bien`);
