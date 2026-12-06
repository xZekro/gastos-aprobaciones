import { defineConfig } from '@playwright/test';

export default defineConfig({
	testDir: 'e2e',
	workers: 1, // los flujos comparten la base de datos de demo
	use: {
		baseURL: process.env.WEB_URL ?? 'http://localhost:5173',
		launchOptions: process.env.CHROMIUM_PATH ? { executablePath: process.env.CHROMIUM_PATH } : {}
	}
});
