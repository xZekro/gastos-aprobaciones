import { expect, type Page } from '@playwright/test';

export async function login(page: Page, email: string) {
	await page.goto('/login');
	await page.waitForLoadState('networkidle');
	await page.getByLabel('Correo').fill(email);
	await page.getByLabel('Contraseña').fill('demo1234');
	await page.waitForLoadState('networkidle');
	await page.getByRole('button', { name: 'Ingresar' }).click();
	await expect(page.getByRole('heading', { name: 'Mis gastos' })).toBeVisible();
}

export async function logout(page: Page) {
	await page.getByRole('button', { name: 'Salir' }).click();
	await expect(page).toHaveURL(/\/login$/);
}

/** Simula una compra y la rinde. Devuelve la URL del gasto. */
export async function reportPurchase(page: Page, description: string) {
	await page.getByRole('button', { name: 'Simular compra' }).click();
	const before = page.getByRole('button', { name: 'Rendir' });
	await expect(before.first()).toBeVisible();
	await before.first().click();
	await page.getByLabel('Descripción').fill(description);
	await page.getByRole('button', { name: 'Enviar a aprobación' }).click();
	await expect(page).toHaveURL(/\/gastos\/\d+$/);
	return page.url();
}
