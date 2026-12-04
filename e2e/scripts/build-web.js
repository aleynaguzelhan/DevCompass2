// Arayüz testleri için Flutter web derlemesi (semantics açık).
import { spawnSync } from 'node:child_process';
import { rmSync } from 'node:fs';
import { fileURLToPath } from 'node:url';

import { backendUrl } from './check-backend.js';

const root = fileURLToPath(new URL('../..', import.meta.url));
// Eski bir çıktıyla test koşulmasın.
rmSync(new URL('../../build/e2e-web', import.meta.url), {
  recursive: true,
  force: true,
});

const result = spawnSync(
  'flutter',
  [
    'build',
    'web',
    // CanvasKit internetten değil derlemenin içinden yüklensin.
    '--no-web-resources-cdn',
    '--dart-define=E2E=true',
    `--dart-define=API_BASE_URL=${backendUrl}`,
    '--output=build/e2e-web',
  ],
  {
    cwd: root,
    stdio: 'inherit',
    // Windows'ta flutter bir .bat dosyasıdır.
    shell: process.platform === 'win32',
  },
);
process.exit(result.status ?? 1);
