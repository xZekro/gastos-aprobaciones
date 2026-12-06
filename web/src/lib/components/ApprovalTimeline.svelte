<script lang="ts">
	import { ACTION_LABEL, ROLE_LABEL, STEP_LABEL, formatDate } from '#lib/format';
	import type { Step, TimelineEntry } from '#lib/api/types';
	let { steps, timeline }: { steps: Step[]; timeline: TimelineEntry[] } = $props();
</script>

<section aria-label="Pasos de aprobación">
	<h3>Pasos de aprobación</h3>
	{#if steps.length === 0}
		<p class="muted">Aún no se envía a aprobación.</p>
	{:else}
		<ol class="steps">
			{#each steps as s (s.position)}
				<li class={s.status}>
					<strong>{s.position}. {ROLE_LABEL[s.approver_role]}</strong>
					<span>{s.approver ?? 'Cualquier persona de finanzas'}</span>
					<span class="pill {s.status}">{STEP_LABEL[s.status]}</span>
					{#if s.decided_by}<small>por {s.decided_by}, {formatDate(s.decided_at)}</small>{/if}
					{#if s.comment}<q>{s.comment}</q>{/if}
				</li>
			{/each}
		</ol>
	{/if}
</section>

<section aria-label="Historial">
	<h3>Historial</h3>
	<ul class="timeline">
		{#each timeline as t, i (i)}
			<li>
				<time>{formatDate(t.at)}</time>
				<span>{ACTION_LABEL[t.action] ?? t.action}{t.actor ? ` · ${t.actor}` : ''}</span>
				{#if t.comment}<q>{t.comment}</q>{/if}
			</li>
		{/each}
	</ul>
</section>
