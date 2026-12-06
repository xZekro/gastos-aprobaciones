<script lang="ts">
	import { formatCLP } from '#lib/format';
	let { amount }: { amount: number } = $props();
</script>

<span class="amount">{formatCLP(amount)}</span>
