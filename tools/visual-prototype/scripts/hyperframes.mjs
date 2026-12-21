import {spawnSync} from 'node:child_process';
import {createRequire} from 'node:module';
import {fileURLToPath} from 'node:url';
import path from 'node:path';
import fs from 'node:fs/promises';
import chromium, {inflate, setupLambdaEnvironment} from '@sparticuz/chromium';

const require = createRequire(import.meta.url);
const here = path.dirname(fileURLToPath(import.meta.url));
const root = path.resolve(here, '..');
const hyperframesPackage = require.resolve('hyperframes/package.json');
const hyperframesRoot = path.dirname(hyperframesPackage);
const manifest = JSON.parse(await fs.readFile(hyperframesPackage, 'utf8'));
const cli = path.resolve(hyperframesRoot, manifest.bin.hyperframes);
const ffmpeg = require('ffmpeg-static-electron-v5-linux-x64').path;
const ffprobe = path.join(root, 'node_modules', '@ffprobe-installer', 'linux-x64', 'ffprobe');
const chromiumRoot = path.resolve(path.dirname(require.resolve('@sparticuz/chromium')), '..');
const al2023Root = await inflate(path.join(chromiumRoot, 'bin', 'al2023.tar.br'));
setupLambdaEnvironment(path.join(al2023Root, 'lib'));
const chrome = await chromium.executablePath();

const result = spawnSync(process.execPath, [cli, ...process.argv.slice(2)], {
  cwd: root,
  stdio: 'inherit',
  env: {
    ...process.env,
    HYPERFRAMES_BROWSER_PATH: chrome,
    HYPERFRAMES_FFMPEG_PATH: ffmpeg,
    HYPERFRAMES_FFPROBE_PATH: ffprobe,
    HYPERFRAMES_NO_TELEMETRY: '1',
    DO_NOT_TRACK: '1',
  },
});

if (result.error) {
  console.error(result.error);
  process.exitCode = 1;
} else {
  process.exitCode = result.status ?? 1;
}
