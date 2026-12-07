import type { Meta, StoryObj } from '@storybook/sveltekit';
import DecisionForm from './DecisionForm.svelte';

const meta = { title: 'Gastos/DecisionForm', component: DecisionForm } satisfies Meta<typeof DecisionForm>;
export default meta;
type Story = StoryObj<typeof meta>;

export const Normal: Story = { args: { lockVersion: 2 } };
export const ConError: Story = { args: { lockVersion: 2, error: 'Debes escribir un comentario.' } };
