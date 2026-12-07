import type { Meta, StoryObj } from '@storybook/sveltekit';
import AmountCLP from './AmountCLP.svelte';

const meta = { title: 'Gastos/AmountCLP', component: AmountCLP } satisfies Meta<typeof AmountCLP>;
export default meta;
type Story = StoryObj<typeof meta>;

export const Chico: Story = { args: { amount: 45000 } };
export const Grande: Story = { args: { amount: 1250000 } };
