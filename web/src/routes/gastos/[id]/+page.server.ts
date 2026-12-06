import { error, fail } from '@sveltejs/kit';
import { api, ApiFailure } from '#lib/server/api';
import type { ExpenseDetail } from '#lib/api/types';
import type { Actions, PageServerLoad } from './$types';

export const load: PageServerLoad = async ({ locals, params }) => {
	try {
		return { expense: await api<ExpenseDetail>(locals.token, 'GET', `/api/expenses/${params.id}`) };
	} catch (e) {
		if (e instanceof ApiFailure) error(e.status === 401 ? 403 : e.status, e.message);
		throw e;
	}
};

async function decide(event: Parameters<Actions[string]>[0], kind: 'approve' | 'reject' | 'request_info') {
	const f = await event.request.formData();
	try {
		await api(event.locals.token, 'POST', `/api/expenses/${event.params.id}/${kind}`, {
			lock_version: Number(f.get('lock_version')), comment: String(f.get('comment') ?? '')
		});
	} catch (e) {
		return fail(e instanceof ApiFailure ? e.status : 500, { kind, message: e instanceof ApiFailure ? e.message : 'No se pudo registrar tu decisión.' });
	}
}

export const actions: Actions = {
	approve: (e) => decide(e, 'approve'),
	reject: (e) => decide(e, 'reject'),
	request_info: (e) => decide(e, 'request_info'),
	submit: async ({ locals, params }) => {
		try { await api(locals.token, 'POST', `/api/expenses/${params.id}/submit`); }
		catch (e) { return fail(e instanceof ApiFailure ? e.status : 500, { kind: 'submit', message: e instanceof ApiFailure ? e.message : 'No se pudo enviar.' }); }
	}
};
