import type { User } from '#lib/api/types';

declare global {
	namespace App {
		interface Locals {
			token: string | undefined;
			user: User | null;
		}
	}
}

export {};
