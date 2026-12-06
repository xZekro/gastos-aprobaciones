import { expect, test } from '@playwright/test';
import { login, logout, reportPurchase } from './helpers';

test('empleado rinde, jefatura y finanzas aprueban', async ({ page }) => {
	await login(page, 'diego.soto@ejemplo.cl');
	const url = await reportPurchase(page, 'Compra de prueba e2e');
	await expect(page.getByText('Pendiente de aprobación').first()).toBeVisible();
	// El empleado no puede aprobar su propio gasto.
	await expect(page.getByRole('button', { name: 'Aprobar' })).toHaveCount(0);
	await logout(page);

	await login(page, 'camila.rojas@ejemplo.cl');
	await page.goto(url);
	await page.getByRole('button', { name: 'Aprobar' }).click();
	await expect(page.getByText('Aprobado').first()).toBeVisible();
	await logout(page);
});

test('rechazar exige comentario', async ({ page }) => {
	await login(page, 'diego.soto@ejemplo.cl');
	const url = await reportPurchase(page, 'Compra para rechazar');
	await logout(page);

	await login(page, 'camila.rojas@ejemplo.cl');
	await page.goto(url);
	await page.getByRole('button', { name: 'Rechazar' }).click();
	await expect(page.getByRole('alert')).toBeVisible();
	await page.getByLabel(/Comentario/).fill('Sin respaldo');
	await page.getByRole('button', { name: 'Rechazar' }).click();
	await expect(page.getByText('Rechazado').first()).toBeVisible();
});
