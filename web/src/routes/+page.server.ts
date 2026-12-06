import { fail, redirect } from '@sveltejs/kit';
import { api, ApiFailure } from '#lib/server/api';
import type { CardTransaction, ExpenseSummary, ExpenseDetail } from '#lib/api/types';
import type { Actions, PageServerLoad } from './$types';

export const load: PageServerLoad = async ({ locals }) => {
	const [expenses, unreported] = await Promise.all([
		api<ExpenseSummary[]>(locals.token, 'GET', '/api/expenses'),
		api<CardTransaction[]>(locals.token, 'GET', '/api/card_transactions?unreported=true')
	]);
	return { expenses, unreported };
};

export const actions: Actions = {
	simulate: async ({ locals }) => {
		try { await api(locals.token, 'POST', '/api/card_transactions/simulate', {}); }
		catch (e) { return fail(400, { message: e instanceof ApiFailure ? e.message : 'No se pudo simular.' }); }
	},
	report: async ({ request, locals }) => {
		const f = await request.formData();
		const values = { transaction: String(f.get('card_transaction_id')), category: String(f.get('category') ?? ''), description: String(f.get('description') ?? '') };
		let id: number;
		try {
			const draft = await api<ExpenseDetail>(locals.token, 'POST', '/api/expenses', {
				card_transaction_id: Number(values.transaction), category: values.category, description: values.description
			});
			id = draft.id;
			await api(locals.token, 'POST', `/api/expenses/${id}/submit`);
		} catch (e) {
			return fail(e instanceof ApiFailure ? e.status : 500, { message: e instanceof ApiFailure ? e.message : 'No se pudo enviar.', values });
		}
		redirect(303, `/gastos/${id}`);
	}
};
