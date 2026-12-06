<script lang="ts">
	import '../app.css';
	import { page } from '$app/state';
	import type { LayoutProps } from './$types';
	let { data, children }: LayoutProps = $props();
	const link = (href: string) => (page.url.pathname === href ? 'page' : undefined);
</script>

<svelte:head><title>Gastos con tarjeta</title></svelte:head>

{#if data.user}
	<header class="topbar">
		<div>
			<a class="brand" href="/">Gastos</a>
			<nav aria-label="Secciones">
				<a href="/" aria-current={link('/')}>Mis gastos</a>
				<a href="/bandeja" aria-current={link('/bandeja')}>Bandeja de aprobación</a>
			</nav>
			<form method="POST" action="/logout" class="who">
				<span>{data.user.name}</span>
				<button class="ghost">Salir</button>
			</form>
		</div>
	</header>
{/if}
<main>{@render children()}</main>
