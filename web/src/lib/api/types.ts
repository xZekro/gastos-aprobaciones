// Espejo de docs/api.md. Si cambia el contrato, cambia aquí y allá.
export type Role = 'employee' | 'finance' | 'admin';
export type ExpenseState = 'draft' | 'pending_approval' | 'needs_info' | 'approved' | 'rejected';
export type Category = 'travel' | 'meals' | 'software' | 'supplies' | 'other';
export type StepStatus = 'pending' | 'approved' | 'rejected' | 'info_requested';

export interface User { id: number; name: string; email: string; role: Role; manager_id: number | null }
export interface CardInfo { nickname: string; last4: string }

export interface CardTransaction {
	id: number; merchant_name: string; amount_clp: number; occurred_at: string; card: CardInfo;
}

export interface ExpenseSummary {
	id: number; state: ExpenseState; lock_version: number; category: Category; description: string;
	amount_clp: number; merchant_name: string; occurred_at: string; card: CardInfo;
	submitter: { id: number; name: string }; submitted_at: string | null;
}

export interface Step {
	position: number; approver_role: 'manager' | 'finance'; approver: string | null;
	status: StepStatus; decided_by: string | null; decided_at: string | null; comment: string | null;
}

export interface TimelineEntry { at: string; action: string; actor: string | null; comment: string | null }

export interface Can { submit: boolean; approve: boolean; reject: boolean; request_info: boolean }

export interface ExpenseDetail extends ExpenseSummary {
	rule: { name: string; steps: string[] } | null;
	steps: Step[]; timeline: TimelineEntry[]; can: Can;
}

export interface ApiErrorBody { error: { code: string; message: string; details: Record<string, unknown> } }
