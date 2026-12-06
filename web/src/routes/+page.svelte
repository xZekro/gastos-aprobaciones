<script lang="ts">
	import { enhance } from '$app/forms';
	import AmountCLP from '#lib/components/AmountCLP.svelte';
	import ExpenseRow from '#lib/components/ExpenseRow.svelte';
	import { CATEGORY_LABEL, formatDate } from '#lib/format';
	import type { PageProps } from './$types';
	let { data, form }: PageProps = $props();
	let openId = $state<number | null>(null);
	let busy = $state(false);
</script>

<h1>Mis gastos</h1>

<section aria-labelledby="sin-rendir">
	<div class="head">
		<h2 id="sin-rendir">Compras sin rendir <span class="count">{data.unreported.length}</span></h2>
		<form method="POST" action="?/simulate" use:enhance>
			<button class="ghost" title="Solo en modo demo">Simular compra</button>
		</form>
	</div>
	{#if data.unreported.length === 0}
		<p class="muted empty">No tienes compras pendientes de rendir.</p>
	{:else}
		<ul class="list">
			{#each data.unreported as t (t.id)}
				<li>
					<div class="row static">
						<span class="main"><strong>{t.merchant_name}</strong><small>{formatDate(t.occurred_at)} · {t.card.nickname} ••••{t.card.last4}</small></span>
						<AmountCLP amount={t.amount_clp} />
						<button onclick={() => (openId = openId === t.id ? null : t.id)} aria-expanded={openId === t.id}>Rendir</button>
					</div>
					{#if openId === t.id || form?.values?.transaction === String(t.id)}
						<form method="POST" action="?/report" class="report" use:enhance={() => { busy = true; return async ({ update }) => { await update({ reset: false }); busy = false; }; }}>
							<input type="hidden" name="card_transaction_id" value={t.id} />
							<label for="cat-{t.id}">Categoría</label>
							<select id="cat-{t.id}" name="category" required>
								{#each Object.entries(CATEGORY_LABEL) as [v, l] (v)}<option value={v} selected={form?.values?.category === v}>{l}</option>{/each}
							</select>
							<label for="desc-{t.id}">Descripción</label>
							<textarea id="desc-{t.id}" name="description" rows="2" required>{form?.values?.description ?? ''}</textarea>
							{#if form?.message && form?.values?.transaction === String(t.id)}<p class="error" role="alert">{form.message}</p>{/if}
							<button class="primary" disabled={busy}>Enviar a aprobación</button>
						</form>
					{/if}
				</li>
			{/each}
		</ul>
	{/if}
</section>

<section aria-labelledby="rendidos">
	<h2 id="rendidos">Rendiciones <span class="count">{data.expenses.length}</span></h2>
	{#if data.expenses.length === 0}
		<p class="muted empty">Todavía no has rendido gastos.</p>
	{:else}
		<div class="list">{#each data.expenses as e (e.id)}<ExpenseRow expense={e} showSubmitter={e.submitter.name !== ''} />{/each}</div>
	{/if}
</section>
