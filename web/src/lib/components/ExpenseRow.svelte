<script lang="ts">
	import AmountCLP from './AmountCLP.svelte';
	import StateBadge from './StateBadge.svelte';
	import { CATEGORY_LABEL } from '#lib/format';
	import type { ExpenseSummary } from '#lib/api/types';
	let { expense, showSubmitter = false }: { expense: ExpenseSummary; showSubmitter?: boolean } = $props();
</script>

<a class="row" href="/gastos/{expense.id}">
	<span class="main">
		<strong>{expense.merchant_name}</strong>
		<small>{CATEGORY_LABEL[expense.category]} · {expense.card.nickname} ••••{expense.card.last4}{showSubmitter ? ` · ${expense.submitter.name}` : ''}</small>
	</span>
	<AmountCLP amount={expense.amount_clp} />
	<StateBadge state={expense.state} />
</a>
