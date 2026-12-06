<script lang="ts">
	import ExpenseRow from '#lib/components/ExpenseRow.svelte';
	import type { PageProps } from './$types';
	let { data }: PageProps = $props();
</script>

<h1>Bandeja de aprobación</h1>
{#if data.inbox.length === 0}
	<p class="muted empty">No tienes gastos esperando tu decisión.</p>
{:else}
	<div class="list">{#each data.inbox as e (e.id)}<ExpenseRow expense={e} showSubmitter />{/each}</div>
{/if}
