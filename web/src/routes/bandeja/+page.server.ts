import { api } from '#lib/server/api';
import type { ExpenseSummary } from '#lib/api/types';
import type { PageServerLoad } from './$types';

export const load: PageServerLoad = async ({ locals }) => ({
	inbox: await api<ExpenseSummary[]>(locals.token, 'GET', '/api/approvals/inbox')
});
