import type { Meta, StoryObj } from '@storybook/sveltekit';
import ExpenseRow from './ExpenseRow.svelte';
import type { ExpenseSummary } from '#lib/api/types';

const base = {
	id: 1, merchant_name: 'Taxi Rápido Ltda. (ficticia)', amount_clp: 18500, category: 'transporte',
	state: 'pending_approval', occurred_at: '2026-12-01T15:00:00-03:00',
	card: { nickname: 'Gastos menores', last4: '1234' }, submitter: { id: 3, name: 'Diego Soto (ficticio)' }
} as unknown as ExpenseSummary;

const meta = { title: 'Gastos/ExpenseRow', component: ExpenseRow } satisfies Meta<typeof ExpenseRow>;
export default meta;
type Story = StoryObj<typeof meta>;

export const Pendiente: Story = { args: { expense: base } };
export const ConSolicitante: Story = { args: { expense: base, showSubmitter: true } };
export const Aprobado: Story = { args: { expense: { ...base, state: 'approved' } } };
