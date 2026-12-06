<script lang="ts">
	import { enhance } from '$app/forms';
	let { lockVersion, error = null }: { lockVersion: number; error?: string | null } = $props();
	let comment = $state('');
	let busy = $state(false);
</script>

<form method="POST" class="decision" use:enhance={() => { busy = true; return async ({ update }) => { await update(); busy = false; }; }}>
	<input type="hidden" name="lock_version" value={lockVersion} />
	<label for="comment">Comentario <small>(obligatorio para rechazar o pedir información)</small></label>
	<textarea id="comment" name="comment" rows="3" bind:value={comment}></textarea>
	{#if error}<p class="error" role="alert">{error}</p>{/if}
	<div class="acts">
		<button formaction="?/approve" class="primary" disabled={busy}>Aprobar</button>
		<button formaction="?/request_info" disabled={busy}>Pedir información</button>
		<button formaction="?/reject" class="danger" disabled={busy}>Rechazar</button>
	</div>
</form>
