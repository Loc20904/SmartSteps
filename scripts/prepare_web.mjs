// Keep HTML and Flutter's launch configuration in the same revalidated response.
import { createHash } from 'node:crypto';
import { readFileSync, renameSync, writeFileSync, mkdirSync } from 'node:fs';

process.chdir('build/web');
const read = file => readFileSync(file, 'utf8');
const hash = file => createHash('sha256').update(readFileSync(file)).digest('hex').slice(0, 20);
const app = 'runtime/' + hash('main.dart.js') + '/main.dart.js';
const loader = read('flutter_bootstrap.js');
const revision = loader.match(/"engineRevision"\s*:\s*"([a-f0-9]+)"/)?.[1];
if (!revision || !loader.includes('"main.dart.js"') || !loader.includes("'canvaskit/'")) {
  throw new Error('Unexpected Flutter bootstrap format');
}
const kit = 'runtime/' + revision + '/canvaskit';
mkdirSync(app.slice(0, app.lastIndexOf('/')), { recursive: true });
mkdirSync('runtime/' + revision, { recursive: true });
renameSync('main.dart.js', app);
renameSync('canvaskit', kit);
const bootstrap = loader.replaceAll('"main.dart.js"', JSON.stringify(app))
  .replace("'canvaskit/'", JSON.stringify(kit + '/'));
const html = read('index.html')
  .replace('<!-- startup-preloads -->', '<link rel="preload" as="script" href="' + app + '" fetchpriority="high">')
  .replace('<script src="flutter_bootstrap.js" async></script>', () => '<script>' + bootstrap + '</script>');
if (!html.includes('href="' + app + '"') || !html.includes(kit)) throw new Error('Missing startup markers');
writeFileSync('index.html', html);
writeFileSync('flutter_bootstrap.js', bootstrap);
