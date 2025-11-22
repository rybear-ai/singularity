import { defineConfig } from 'tsup';

export default defineConfig({
  entry: ['src/index.ts'],
  format: ['esm'],
  target: 'node20',
  platform: 'node',
  outDir: 'dist',
  clean: true,
  sourcemap: true,
  dts: true,
  splitting: false,
  bundle: true,
  minify: false,
  shims: true,
  skipNodeModulesBundle: true,
  external: [
    '@anthropic-ai/sdk',
    '@modelcontextprotocol/sdk',
    'openai',
    '@google/generative-ai',
    'elevenlabs-node',
    'express',
    'winston',
    'zod',
    'axios',
    'uuid',
    'dotenv'
  ],
  onSuccess: 'chmod +x dist/index.js'
});
