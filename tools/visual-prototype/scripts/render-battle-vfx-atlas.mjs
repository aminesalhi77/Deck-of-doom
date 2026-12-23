import {createRequire} from 'node:module';
import {fileURLToPath} from 'node:url';
import path from 'node:path';
import fs from 'node:fs/promises';
import http from 'node:http';
import chromium, {inflate, setupLambdaEnvironment} from '@sparticuz/chromium';
import puppeteer from 'puppeteer-core';

const require = createRequire(import.meta.url);
const here = path.dirname(fileURLToPath(import.meta.url));
const workspace = path.resolve(here, '../../..');
const pagePath = '/preview/battle_element_fx.html';
const outputPath = path.join(workspace, 'assets/production/fx/battle-element-vfx.png');
const mime = {
  '.html': 'text/html; charset=utf-8',
  '.js': 'text/javascript; charset=utf-8',
  '.css': 'text/css; charset=utf-8',
  '.png': 'image/png',
};
let browser;

const server = http.createServer(async (request, response) => {
  try {
    const url = new URL(request.url || '/', 'http://127.0.0.1');
    const target = path.resolve(workspace, `.${decodeURIComponent(url.pathname)}`);
    if (!target.startsWith(workspace + path.sep)) {
      response.writeHead(403).end('Forbidden');
      return;
    }
    const body = await fs.readFile(target);
    response.writeHead(200, {
      'content-type': mime[path.extname(target)] || 'application/octet-stream',
      'cache-control': 'no-store',
    });
    response.end(body);
  } catch {
    response.writeHead(404).end('Not found');
  }
});

try {
  await new Promise((resolve, reject) => {
    server.once('error', reject);
    server.listen(0, '127.0.0.1', resolve);
  });
  const address = server.address();
  const chromiumRoot = path.resolve(path.dirname(require.resolve('@sparticuz/chromium')), '..');
  const al2023Root = await inflate(path.join(chromiumRoot, 'bin', 'al2023.tar.br'));
  setupLambdaEnvironment(path.join(al2023Root, 'lib'));
  browser = await puppeteer.launch({
    executablePath: await chromium.executablePath(),
    args: chromium.args,
    headless: 'shell',
    defaultViewport: {width: 1200, height: 900, deviceScaleFactor: 1},
  });

  const page = await browser.newPage();
  const errors = [];
  page.on('pageerror', error => errors.push(error.message));
  await page.goto(`http://127.0.0.1:${address.port}${pagePath}`, {
    waitUntil: 'domcontentloaded',
    timeout: 60_000,
  });
  await page.waitForFunction(() => window.__BATTLE_FX_READY__ === true, {timeout: 60_000});

  const result = await page.evaluate(() => ({
    dataUrl: window.__BATTLE_FX_ATLAS__,
    rows: window.__BATTLE_FX_ROWS__,
  }));
  if (errors.length) throw new Error(`Three.js page error(s):\n${errors.join('\n')}`);
  if (!result.dataUrl?.startsWith('data:image/png;base64,')) {
    throw new Error('The Three.js renderer did not return a PNG atlas.');
  }
  if (result.rows?.length !== 12) {
    throw new Error(`Expected 12 battle effect rows, got ${result.rows?.length ?? 0}.`);
  }

  const png = Buffer.from(result.dataUrl.slice('data:image/png;base64,'.length), 'base64');
  const width = png.readUInt32BE(16);
  const height = png.readUInt32BE(20);
  if (width !== 1024 || height !== 1536) {
    throw new Error(`Unexpected atlas size ${width}x${height}; expected 1024x1536.`);
  }
  await fs.mkdir(path.dirname(outputPath), {recursive: true});
  await fs.writeFile(outputPath, png);
  console.log(`Rendered ${result.rows.length} Three.js battle FX rows to ${path.relative(workspace, outputPath)} (${width}x${height}).`);
  for (const row of result.rows) console.log(`  row ${row.row}: ${row.key}`);
} catch (error) {
  console.error(error);
  process.exitCode = 1;
} finally {
  if (browser) await browser.close().catch(() => {});
  await new Promise(resolve => server.close(resolve));
}
