const clp = new Intl.NumberFormat('es-CL', { style: 'currency', currency: 'CLP', maximumFractionDigits: 0 });

/** 184500 → "$184.500". El CLP no tiene decimales: siempre enteros. */
export function formatCLP(amount: number): string {
	return clp.format(amount).replace(/\s/g, '');
}

export function formatDate(iso: string | null): string {
	if (!iso) return '—';
	return new Intl.DateTimeFormat('es-CL', { dateStyle: 'medium', timeStyle: 'short', timeZone: 'America/Santiago' }).format(new Date(iso));
}

export const STATE_LABEL = {
	draft: 'Borrador', pending_approval: 'Pendiente de aprobación', needs_info: 'Falta información',
	approved: 'Aprobado', rejected: 'Rechazado'
} as const;

export const CATEGORY_LABEL = {
	travel: 'Viajes', meals: 'Alimentación', software: 'Software', supplies: 'Insumos', other: 'Otros'
} as const;

export const STEP_LABEL = { pending: 'Pendiente', approved: 'Aprobado', rejected: 'Rechazado', info_requested: 'Pidió información' } as const;
export const ROLE_LABEL = { manager: 'Jefatura', finance: 'Finanzas' } as const;

export const ACTION_LABEL: Record<string, string> = {
	'expense.created': 'Gasto creado', 'expense.submitted': 'Enviado a aprobación', 'expense.approve': 'Aprobó un paso',
	'expense.reject': 'Rechazó el gasto', 'expense.request_info': 'Pidió más información'
};
