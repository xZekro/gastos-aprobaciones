import type { StorybookConfig } from '@storybook/sveltekit';

const config: StorybookConfig = {
	stories: ['../src/lib/**/*.stories.ts'],
	framework: '@storybook/sveltekit',
	core: { disableTelemetry: true }
};
export default config;
