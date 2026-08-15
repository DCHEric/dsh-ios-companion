/** Bundles the Cordis bridge while leaving its host-provided peer external. */
import { defineConfig } from 'tsdown'

export default defineConfig({
  entry: ['bridge/src/index.ts'],
  outDir: 'lib',
  format: ['esm'],
  platform: 'node',
  target: 'es2024',
  dts: true,
  clean: true,
  deps: {
    neverBundle: ['@deepseek-ai/cordis'],
  },
})
