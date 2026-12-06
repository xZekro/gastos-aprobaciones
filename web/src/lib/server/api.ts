import type { ApiErrorBody } from '#lib/api/types';

export class ApiFailure extends Error {
	constructor(public status: number, public code: string, message: string) {
		super(message);
	}
}

const base = () => process.env.API_URL ?? 'http://localhost:3000';

/** Llama a Rails desde el servidor de SvelteKit. El token nunca llega al navegador. */
export async function api<T>(token: string | undefined, method: string, path: string, body?: unknown): Promise<T> {
	let res: Response;
	try {
		res = await fetch(`${base()}${path}`, {
			method,
			headers: {
				Accept: 'application/json',
				...(body !== undefined ? { 'Content-Type': 'application/json' } : {}),
				...(token ? { Authorization: `Bearer ${token}` } : {})
			},
			body: body !== undefined ? JSON.stringify(body) : undefined
		});
	} catch {
		throw new ApiFailure(503, 'unreachable', 'No pudimos conectar con el servidor. Intenta de nuevo en un momento.');
	}
	if (res.status === 204) return undefined as T;
	const data = await res.json().catch(() => null);
	if (!res.ok) {
		const err = (data as ApiErrorBody | null)?.error;
		throw new ApiFailure(res.status, err?.code ?? 'unknown', err?.message ?? 'Ocurrió un error inesperado.');
	}
	return data as T;
}
