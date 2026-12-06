<script lang="ts">
	import { enhance } from '$app/forms';
	import type { PageProps } from './$types';
	let { form }: PageProps = $props();
	let busy = $state(false);
</script>

<svelte:head><title>Ingresar · Gastos con tarjeta</title></svelte:head>

<section class="login">
	<h1>Gastos con tarjeta</h1>
	<p class="muted">Demo con datos ficticios. Usuarios de prueba en el README (contraseña <code>demo1234</code>).</p>
	<form method="POST" use:enhance={() => { busy = true; return async ({ update }) => { await update(); busy = false; }; }}>
		<label for="email">Correo</label>
		<input id="email" name="email" type="email" autocomplete="username" required value={form?.email ?? ''} />
		<label for="password">Contraseña</label>
		<input id="password" name="password" type="password" autocomplete="current-password" required />
		{#if form?.message}<p class="error" role="alert">{form.message}</p>{/if}
		<button class="primary" disabled={busy}>{busy ? 'Ingresando…' : 'Ingresar'}</button>
	</form>
</section>
