import { defineConfig } from '@playwright/test';

const start = 'node ../../node_modules/next/dist/bin/next start';

export default defineConfig({
  testDir: 'tests',
  fullyParallel: true,
  forbidOnly: Boolean(process.env.CI),
  reporter: process.env.CI ? [['list'], ['github']] : 'line',
  use: {
    baseURL: 'http://localhost:3101',
    // PW_CHANNEL=chrome uses the installed Chrome instead of a downloaded one.
    channel: process.env.PW_CHANNEL,
  },
  webServer: [
    {
      command: `${start} -p 3101`,
      port: 3101,
      env: {
        APK_URL: 'https://example.com/kafalati.apk',
        GITHUB_URL: 'https://github.com/example/kafalati',
      },
    },
    {
      command: `${start} -p 3102`,
      port: 3102,
      env: { APK_URL: 'http://example.com/a.apk', GITHUB_URL: '' },
    },
  ],
});
