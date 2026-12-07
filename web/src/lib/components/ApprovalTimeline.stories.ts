import type { Meta, StoryObj } from '@storybook/sveltekit';
import ApprovalTimeline from './ApprovalTimeline.svelte';
import type { Step, TimelineEntry } from '#lib/api/types';

const steps = [
	{ position: 1, approver_role: 'manager', approver: 'Camila Rojas (ficticia)', status: 'approved', decided_by: 'Camila Rojas (ficticia)', decided_at: '2026-12-02T10:00:00-03:00', comment: null },
	{ position: 2, approver_role: 'finance', approver: null, status: 'pending', decided_by: null, decided_at: null, comment: null }
] as unknown as Step[];
const timeline = [
	{ at: '2026-12-01T16:00:00-03:00', action: 'submitted', actor: 'Diego Soto (ficticio)', comment: null },
	{ at: '2026-12-02T10:00:00-03:00', action: 'approved', actor: 'Camila Rojas (ficticia)', comment: 'Ok' }
] as unknown as TimelineEntry[];

const meta = { title: 'Gastos/ApprovalTimeline', component: ApprovalTimeline } satisfies Meta<typeof ApprovalTimeline>;
export default meta;
type Story = StoryObj<typeof meta>;

export const DosPasos: Story = { args: { steps, timeline } };
export const SinEnviar: Story = { args: { steps: [], timeline: [] } };
