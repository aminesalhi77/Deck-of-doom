import {createRequire} from 'node:module';
import {fileURLToPath} from 'node:url';
import path from 'node:path';
import fs from 'node:fs/promises';

const require = createRequire(import.meta.url);
const here = path.dirname(fileURLToPath(import.meta.url));
const root = path.resolve(here, '..', '..', '..');
const prototype = path.join(root, 'tools', 'visual-prototype');
const promoAssets = path.join(prototype, 'promo', 'assets');

const sources = [
  ['assets/production/battle/battle-backdrop-source.png', 'world/battlefield.png'],
  ['assets/production/intro/road-sigil.png', 'world/road-sigil.png'],
  ['assets/cards/portraits/warden.png', 'cards/warden.png'],
  ['assets/cards/portraits/hollow.png', 'cards/hollow.png'],
  ['assets/fonts/DejaVuSerif-Bold.ttf', 'fonts/DejaVuSerif-Bold.ttf'],
  ['assets/fonts/DejaVuSans.ttf', 'fonts/DejaVuSans.ttf'],
  ['assets/fonts/LICENSE-DejaVu.txt', 'fonts/LICENSE-DejaVu.txt'],
];

for (const [source, destination] of sources) {
  const from = path.join(root, source);
  const to = path.join(promoAssets, destination);
  await fs.mkdir(path.dirname(to), {recursive: true});
  await fs.copyFile(from, to);
}

const gsapPackage = path.join(prototype, 'node_modules', 'gsap');
const gsapBundle = path.join(gsapPackage, 'dist', 'gsap.min.js');
const gsapManifest = JSON.parse(await fs.readFile(path.join(gsapPackage, 'package.json'), 'utf8'));
const vendorDir = path.join(promoAssets, 'vendor');
await fs.mkdir(vendorDir, {recursive: true});
await fs.copyFile(gsapBundle, path.join(vendorDir, 'gsap.min.js'));
await fs.writeFile(
  path.join(vendorDir, 'GSAP-LICENSE-NOTICE.txt'),
  [
    `GSAP ${gsapManifest.version}`,
    `NPM license identifier: ${gsapManifest.license}`,
    'The NPM package does not include a separate license-text file.',
    'Review the upstream terms before redistributing or shipping this copy:',
    'https://gsap.com/standard-license',
    '',
    'This local copy is generated for this development-only prototype.',
  ].join(String.fromCharCode(10)),
);

console.log(`Prepared local HyperFrames assets under ${path.relative(root, promoAssets)}.`);
console.log('The source images and typefaces are copied from this repository; nothing is fetched by the composition.');
