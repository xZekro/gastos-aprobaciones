import { fail, redirect } from '@sveltejs/kit';
import { api, ApiFailure } from '#lib/server/api';
import { COOKIE } from '../../hooks.server';
import type { User } from '#lib/api/types';
import type { Actions, PageServerLoad } from './$types';

export const load: PageServerLoad = ({ locals }) => {
	if (locals.user) redirect(303, '/');
};

export const actions: Actions = {
	default: async ({ request, cookies }) => {
		const form = await request.formData();
		const email = String(form.get('email') ?? '');
		try {
			const res = await api<{ token: string; user: User }>(undefined, 'POST', '/api/session', {
				email, password: String(form.get('password') ?? '')
			});
			cookies.set(COOKIE, res.token, { path: '/', httpOnly: true, sameSite: 'lax', secure: process.env.NODE_ENV === 'production', maxAge: 60 * 60 * 12 });
		} catch (e) {
			const msg = e instanceof ApiFailure ? e.message : 'No pudimos ingresar.';
			return fail(e instanceof ApiFailure ? e.status : 500, { message: msg, email });
		}
		redirect(303, '/');
	}
};
