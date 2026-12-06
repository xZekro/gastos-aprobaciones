<script lang="ts">
	import { enhance } from '$app/forms';
	import AmountCLP from '#lib/components/AmountCLP.svelte';
	import StateBadge from '#lib/components/StateBadge.svelte';
	import ApprovalTimeline from '#lib/components/ApprovalTimeline.svelte';
	import DecisionForm from '#lib/components/DecisionForm.svelte';
	import { CATEGORY_LABEL, formatDate } from '#lib/format';
	import type { PageProps } from './$types';
	let { data, form }: PageProps = $props();
	const e = $derived(data.expense);
	const isDecisionError = $derived(['approve', 'reject', 'request_info'].includes(form?.kind ?? ''));
	const canDecide = $derived(e.can.approve || e.can.reject || e.can.request_info);
</script>

<p><a href="/">← Volver</a></p>
<header class="detail">
	<div>
		<h1>{e.merchant_name}</h1>
		<p class="muted">{CATEGORY_LABEL[e.category]} · {e.card.nickname} ••••{e.card.last4} · {formatDate(e.occurred_at)} · {e.submitter.name}</p>
	</div>
	<div class="right"><AmountCLP amount={e.amount_clp} /><StateBadge state={e.state} /></div>
</header>

<p class="desc">{e.description}</p>
{#if e.rule}<p class="muted">Regla aplicada: <strong>{e.rule.name}</strong></p>{/if}

{#if form?.message && !isDecisionError}<p class="error" role="alert">{form.message}</p>{/if}

{#if e.can.submit}
	<form method="POST" action="?/submit" use:enhance>
		<button class="primary">{e.state === 'needs_info' ? 'Reenviar a aprobación' : 'Enviar a aprobación'}</button>
	</form>
{/if}

{#if canDecide}
	<DecisionForm lockVersion={e.lock_version} error={isDecisionError ? form?.message : null} />
{/if}

<ApprovalTimeline steps={e.steps} timeline={e.timeline} />
