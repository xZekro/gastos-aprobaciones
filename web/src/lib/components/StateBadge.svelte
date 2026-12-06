<script lang="ts">
	import { STATE_LABEL } from '#lib/format';
	import type { ExpenseState } from '#lib/api/types';
	let { state }: { state: ExpenseState } = $props();
</script>

<span class="badge {state}">{STATE_LABEL[state]}</span>
