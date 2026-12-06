import { describe, expect, it } from 'vitest';
import { formatCLP, formatDate, ACTION_LABEL } from './format';

describe('formatCLP', () => {
	it('usa punto de miles y sin decimales', () => {
		expect(formatCLP(184500)).toBe('$184.500');
		expect(formatCLP(1250000)).toBe('$1.250.000');
		expect(formatCLP(0)).toBe('$0');
	});
});

describe('formatDate', () => {
	it('muestra guion si no hay fecha', () => expect(formatDate(null)).toBe('—'));
	it('convierte a hora de Santiago', () => {
		// 2026-12-02T13:14Z son las 10:14 en Santiago (UTC-3 en verano)
		expect(formatDate('2026-12-02T13:14:00Z')).toContain('10:14');
	});
});

describe('ACTION_LABEL', () => {
	it('cubre todas las acciones que emite la API', () => {
		for (const a of ['expense.created', 'expense.submitted', 'expense.approve', 'expense.reject', 'expense.request_info']) {
			expect(ACTION_LABEL[a]).toBeTruthy();
		}
	});
});
