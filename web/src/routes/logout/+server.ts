import { redirect } from '@sveltejs/kit';
import { api } from '#lib/server/api';
import { COOKIE } from '../../hooks.server';
import type { RequestHandler } from './$types';

export const POST: RequestHandler = async ({ cookies, locals }) => {
	try { await api(locals.token, 'DELETE', '/api/session'); } catch { /* si ya venció, da igual */ }
	cookies.delete(COOKIE, { path: '/' });
	redirect(303, '/login');
};
