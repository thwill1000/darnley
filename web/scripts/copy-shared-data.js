import { cpSync, existsSync, rmSync, statSync } from 'node:fs';
import { dirname, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const repoRoot = resolve(dirname(fileURLToPath(import.meta.url)), '../..');
const source = resolve(repoRoot, 'shared/data');
const destination = resolve(repoRoot, 'web/data');

if (!existsSync(source) || !statSync(source).isDirectory()) {
  throw new Error(`Shared game data directory not found: ${source}`);
}

rmSync(destination, { recursive: true, force: true });
cpSync(source, destination, { recursive: true });
