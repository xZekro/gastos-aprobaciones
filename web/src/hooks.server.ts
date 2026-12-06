import { redirect } from '@sveltejs/kit';
import type { Handle } from '@sveltejs/kit/hooks';
import { api, ApiFailure } from '#lib/server/api';
import type { User } from '#lib/api/types';

export const COOKIE = 'gastos_session';

export const handle: Handle = async ({ event, resolve }) => {
	event.locals.token = event.cookies.get(COOKIE);
	event.locals.user = null;

	if (event.locals.token) {
		try {
			event.locals.user = await api<User>(event.locals.token, 'GET', '/api/me');
		} catch (e) {
			// Sesión vencida o inválida: se limpia la cookie y se vuelve al login.
			if (e instanceof ApiFailure && e.status === 401) {
				event.cookies.delete(COOKIE, { path: '/' });
				event.locals.token = undefined;
			}
		}
	}

	const isPublic = event.url.pathname === '/login';
	if (!event.locals.user && !isPublic) redirect(303, '/login');
	return resolve(event);
};
