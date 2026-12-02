import { build } from 'esbuild';
import { cp, mkdir, readFile, rm, writeFile } from 'node:fs/promises';
import { spawnSync } from 'node:child_process';
import { dirname, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const root = fileURLToPath(new URL('../', import.meta.url));
const at = path => resolve(root, path);
const pluginOnly = process.argv.includes('--plugin-only');
const web = at('build/plugin/webroot');
const plugin = dirname(web);
const zip = at('public/downloads/null-adb.zip');
const assets = ['mark.svg', 'hero-core.webp', 'hero-grid.svg'];

await rm(plugin, { recursive: true, force: true });
await cp(at('plugin'), plugin, { recursive: true });
await mkdir(web, { recursive: true });
await mkdir(dirname(zip), { recursive: true });
await Promise.all(assets.map(asset => cp(at(`public/${asset}`), resolve(web, asset))));

await build({
  absWorkingDir: root,
  entryPoints: ['src/app.js'],
  bundle: true,
  minify: true,
  format: 'iife',
  target: ['chrome105'],
  outdir: web,
  loader: { '.woff2': 'file' },
  assetNames: 'fonts/[name]-[hash]',
  external: ['/hero-core.webp', '/hero-grid.svg'],
});
const cssPath = resolve(web, 'app.css');
await writeFile(cssPath, (await readFile(cssPath, 'utf8')).replaceAll('/hero-core.webp', './hero-core.webp').replaceAll('/hero-grid.svg', './hero-grid.svg'));

const html = (await readFile(at('index.html'), 'utf8')).replace(
  '<script type="module" src="/src/app.js"></script>', '<script defer src="./app.js"></script>',
).replace('</head>', '  <link rel="stylesheet" href="./app.css" />\n  </head>');
const localSources = "'self' ax://plugin.local https://mui.kernelsu.org";
const nativeCsp = `<meta http-equiv="Content-Security-Policy" content="default-src 'none'; script-src ${localSources}; style-src ${localSources}; img-src ${localSources}; font-src ${localSources}; base-uri 'none'; form-action 'none'" />`;
await writeFile(resolve(web, 'index.html'), html.replace('<meta charset="UTF-8" />', `<meta charset="UTF-8" />\n    ${nativeCsp}`));
await cp(at('THIRD_PARTY_NOTICES'), resolve(plugin, 'THIRD_PARTY_NOTICES'));
const lic = resolve(plugin, 'licenses');
await cp(at('licenses'), lic, { recursive: true });
for (const [pkg, filename] of [['lucide', 'LUCIDE-ISC.txt'], ['@fontsource-variable/inter', 'INTER-OFL.txt'], ['@fontsource-variable/space-grotesk', 'SPACE-GROTESK-OFL.txt']]) {
  await cp(at(`node_modules/${pkg}/LICENSE`), resolve(lic, filename));
}
const archive = spawnSync('python3', ['-c', `
import pathlib, sys, zipfile
root, out = map(pathlib.Path, sys.argv[1:])
tmp = out.with_suffix('.tmp')
with zipfile.ZipFile(tmp, 'w', zipfile.ZIP_DEFLATED, compresslevel=9) as z:
    for path in sorted(root.rglob('*')):
        if path.is_file():
            item = zipfile.ZipInfo(path.relative_to(root).as_posix(), (2026, 1, 1, 0, 0, 0))
            item.create_system = 3
            item.external_attr = (0o100755 if path.name == 'nulladb-diagnose' else 0o100644) << 16
            z.writestr(item, path.read_bytes(), zipfile.ZIP_DEFLATED, compresslevel=9)
tmp.replace(out)
`, plugin, zip], { stdio: 'inherit' });
if (archive.error || archive.status !== 0) throw archive.error ?? new Error('Plugin ZIP creation failed.');
console.log('AxManager package: public/downloads/null-adb.zip');

if (!pluginOnly) {
  const dist = at('dist');
  await rm(dist, { recursive: true, force: true });
  await cp(web, dist, { recursive: true });
  await writeFile(resolve(dist, 'index.html'), html);
  await mkdir(resolve(dist, 'downloads'), { recursive: true });
  await cp(zip, resolve(dist, 'downloads/null-adb.zip'));
  await cp(lic, resolve(dist, 'licenses'), { recursive: true });
  await cp(at('THIRD_PARTY_NOTICES'), resolve(dist, 'THIRD_PARTY_NOTICES'));
  console.log('Browser build: dist/');
}
