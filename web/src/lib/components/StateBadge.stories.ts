import type { Meta, StoryObj } from '@storybook/sveltekit';
import StateBadge from './StateBadge.svelte';

const meta = { title: 'Gastos/StateBadge', component: StateBadge } satisfies Meta<typeof StateBadge>;
export default meta;
type Story = StoryObj<typeof meta>;

export const Borrador: Story = { args: { state: 'draft' } };
export const Pendiente: Story = { args: { state: 'pending_approval' } };
export const PideInfo: Story = { args: { state: 'needs_info' } };
export const Aprobado: Story = { args: { state: 'approved' } };
export const Rechazado: Story = { args: { state: 'rejected' } };
