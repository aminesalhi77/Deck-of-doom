import {defineConfig} from 'vite';
import motionCanvasModule from '@motion-canvas/vite-plugin';

// This package ships CommonJS with an `exports.default` wrapper. Unwrap it
// explicitly so the ESM Vite config works on current Node versions.
const motionCanvas = (motionCanvasModule as unknown as {default: typeof motionCanvasModule}).default;

export default defineConfig({
  plugins: [motionCanvas({project: './src/project.ts', output: './output'})],
  server: {
    host: '0.0.0.0',
    port: 4175,
    strictPort: true,
    allowedHosts: ['.e2b.app'],
  },
});
