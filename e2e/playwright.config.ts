import { defineConfig, devices } from '@playwright/test';

import { backendUrl } from './scripts/check-backend.js';

const webUrl = `http://localhost:${process.env.WEB_PORT ?? 4173}`;

export default defineConfig({
  testDir: './tests',
  globalSetup: './support/global-setup.ts',
  // Testler aynı backend'i kullanır; sırayla çalışsın.
  workers: 1,
  reporter: [['list'], ['html', { open: 'never' }]],
  webServer: {
    command: 'node scripts/serve-web.js',
    url: `${webUrl}/__health`,
    reuseExistingServer: false,
  },
  projects: [
    {
      name: 'api',
      testDir: './tests/api',
      use: { baseURL: backendUrl },
    },
    {
      name: 'ui',
      testDir: './tests/ui',
      timeout: 120_000,
      expect: { timeout: 20_000 },
      use: {
        ...devices['Desktop Chrome'],
        baseURL: webUrl,
        viewport: { width: 420, height: 860 },
        locale: 'tr-TR',
        trace: 'retain-on-failure',
        // YALNIZCA TEST: backend'de CORS ayarı olmadığı için tarayıcının
        // aynı kaynak kısıtı bu test penceresinde kapatılır.
        launchOptions: { args: ['--disable-web-security'] },
      },
    },
  ],
});
