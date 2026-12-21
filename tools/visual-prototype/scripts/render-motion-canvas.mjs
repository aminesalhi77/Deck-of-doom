import {spawn} from 'node:child_process';
import {createRequire} from 'node:module';
import {fileURLToPath} from 'node:url';
import path from 'node:path';
import fs from 'node:fs/promises';
import chromium, {inflate, setupLambdaEnvironment} from '@sparticuz/chromium';
import puppeteer from 'puppeteer-core';

const require = createRequire(import.meta.url);
const here = path.dirname(fileURLToPath(import.meta.url));
const root = path.resolve(here, '..');
const outputDir = path.join(root, 'output');
const renderDir = path.join(root, 'renders');
const port = 4175;
const baseUrl = `http://127.0.0.1:${port}/`;
const viteCli = path.join(root, 'node_modules', 'vite', 'bin', 'vite.js');
let server;
let browser;
let serverLog = '';

function delay(ms) {
  return new Promise(resolve => setTimeout(resolve, ms));
}

async function waitForServer() {
  const deadline = Date.now() + 60_000;
  while (Date.now() < deadline) {
    if (server.exitCode !== null) {
      throw new Error(`Vite exited early (${server.exitCode}).\n${serverLog}`);
    }
    try {
      const response = await fetch(baseUrl, {signal: AbortSignal.timeout(1_000)});
      if (response.ok) return;
    } catch {
      // Vite is still starting.
    }
    await delay(200);
  }
  throw new Error(`Vite did not answer at ${baseUrl}.\n${serverLog}`);
}

async function findPngs(dir) {
  const found = [];
  for (const entry of await fs.readdir(dir, {withFileTypes: true}).catch(() => [])) {
    const target = path.join(dir, entry.name);
    if (entry.isDirectory()) found.push(...await findPngs(target));
    else if (entry.isFile() && entry.name.toLowerCase().endsWith('.png')) found.push(target);
  }
  return found.sort((a, b) => a.localeCompare(b, undefined, {numeric: true}));
}

try {
  await fs.rm(outputDir, {recursive: true, force: true});
  await fs.mkdir(outputDir, {recursive: true});
  await fs.mkdir(renderDir, {recursive: true});

  server = spawn(process.execPath, [viteCli, '--host', '127.0.0.1', '--port', String(port), '--strictPort'], {
    cwd: root,
    env: {...process.env, BROWSER: 'none'},
    stdio: ['ignore', 'pipe', 'pipe'],
  });
  server.stdout.on('data', chunk => {
    serverLog += chunk.toString();
    process.stdout.write(chunk);
  });
  server.stderr.on('data', chunk => {
    serverLog += chunk.toString();
    process.stderr.write(chunk);
  });
  await waitForServer();

  const chromiumRoot = path.resolve(path.dirname(require.resolve('@sparticuz/chromium')), '..');
  const al2023Root = await inflate(path.join(chromiumRoot, 'bin', 'al2023.tar.br'));
  setupLambdaEnvironment(path.join(al2023Root, 'lib'));
  const executablePath = await chromium.executablePath();
  browser = await puppeteer.launch({
    executablePath,
    args: chromium.args,
    headless: 'shell',
    defaultViewport: {width: 1440, height: 950, deviceScaleFactor: 1},
  });
  const page = await browser.newPage();
  const browserErrors = [];
  page.on('pageerror', error => browserErrors.push(error.message));
  page.on('console', message => {
    // The editor references optional Google Fonts and a stylesheet on unpkg;
    // those requests are intentionally unavailable in this offline workflow.
    if (message.type() === 'error' && !message.text().includes('Failed to load resource')) {
      browserErrors.push(message.text());
    }
  });

  await page.goto(baseUrl, {waitUntil: 'domcontentloaded', timeout: 60_000});
  await page.waitForSelector('#rendering-tab', {timeout: 60_000});
  const videoTabIsActive = await page.$eval('#rendering-tab', element =>
    element.className.includes('active'),
  );
  if (!videoTabIsActive) await page.locator('#rendering-tab').click();
  await page.waitForSelector('#render', {timeout: 30_000});
  await delay(1_500);

  await page.locator('#render').click();
  await page.waitForFunction(
    () => document.querySelector('#render')?.getAttribute('data-rendering') === 'true',
    {timeout: 15_000},
  );
  await page.waitForFunction(
    () => document.querySelector('#render')?.getAttribute('data-rendering') !== 'true',
    {timeout: 120_000},
  );
  await delay(300);

  const frames = await findPngs(outputDir);
  if (frames.length < 4) {
    throw new Error(`Motion Canvas exported ${frames.length} PNG frame(s); expected at least 4.`);
  }
  if (browserErrors.length > 0) {
    throw new Error(`Motion Canvas browser errors:\n${browserErrors.join('\n')}`);
  }

  console.log(`Motion Canvas exported ${frames.length} frame(s) to ${path.relative(root, outputDir)}.`);
} catch (error) {
  if (browser) {
    try {
      const pages = await browser.pages();
      if (pages[0]) {
        const debugPath = path.join(renderDir, 'motion-canvas-editor-debug.png');
        await pages[0].screenshot({path: debugPath, fullPage: true});
        console.error(`Editor screenshot saved to ${path.relative(root, debugPath)}.`);
      }
    } catch {
      // Preserve the original failure.
    }
  }
  console.error(error);
  process.exitCode = 1;
} finally {
  if (browser) await browser.close().catch(() => {});
  if (server && server.exitCode === null) {
    server.kill('SIGTERM');
    await Promise.race([
      new Promise(resolve => server.once('exit', resolve)),
      delay(5_000),
    ]);
    if (server.exitCode === null) server.kill('SIGKILL');
  }
}
