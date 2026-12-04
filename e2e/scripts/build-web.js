// Arayüz testleri için Flutter web derlemesi (semantics açık).
import { spawnSync } from 'node:child_process';
import { existsSync, rmSync } from 'node:fs';
import { fileURLToPath } from 'node:url';

import { backendUrl } from './check-backend.js';

const root = fileURLToPath(new URL('../..', import.meta.url));
const output = new URL('../../build/e2e-web', import.meta.url);
const mainScript = new URL('../../build/e2e-web/main.dart.js', import.meta.url);

function build() {
  // Eski bir çıktıyla test koşulmasın.
  rmSync(output, { recursive: true, force: true });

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
  if (result.status !== 0) process.exit(result.status ?? 1);
  return existsSync(mainScript);
}

// Flutter "Built" dese de ana betik bazen eksik kalıyor (nedeni belirsiz);
// bir sonraki derleme tamamlıyor. Testler boş sayfayla koşmasın.
if (!build()) {
  console.warn('main.dart.js üretilmedi, derleme bir kez daha deneniyor...');
  if (!build()) {
    console.error(
      'build/e2e-web/main.dart.js yine üretilmedi. "flutter clean" çalıştırıp yeniden deneyin.',
    );
    process.exit(1);
  }
}
