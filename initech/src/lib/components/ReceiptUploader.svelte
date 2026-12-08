<script lang="ts">
  import { invalidateAll } from '$app/navigation';

  let { expenseId }: { expenseId: number } = $props();

  let uploading = $state(false);
  let errorMessage = $state<string | null>(null);

  async function upload(event: Event) {
    const input = event.currentTarget as HTMLInputElement;
    const file = input.files?.[0];
    if (!file) return;

    if (file.size > 20 * 1024 * 1024) {
      errorMessage = 'Receipts must be 20 MB or smaller.';
      input.value = '';
      return;
    }

    uploading = true;
    errorMessage = null;

    try {
      const presign = await fetch('/api/uploads', {
        method: 'POST',
        headers: { 'content-type': 'application/json' },
        body: JSON.stringify({ filename: file.name, contentType: file.type })
      });
      if (!presign.ok) throw new Error((await presign.json().catch(() => null))?.message ?? 'Could not prepare the upload');

      const { key, url } = (await presign.json()) as { key: string; url: string };

      const put = await fetch(url, {
        method: 'PUT',
        headers: { 'content-type': file.type },
        body: file
      });
      if (!put.ok) throw new Error(`Upload to storage failed (${put.status})`);

      const confirm = await fetch('/api/receipts', {
        method: 'POST',
        headers: { 'content-type': 'application/json' },
        body: JSON.stringify({ key, expenseId, contentType: file.type, sizeBytes: file.size })
      });
      if (!confirm.ok) throw new Error('Could not save the receipt record');

      await invalidateAll();
    } catch (error) {
      errorMessage = error instanceof Error ? error.message : 'Upload failed';
    } finally {
      uploading = false;
      input.value = '';
    }
  }
</script>

<div class="uploader">
  <input
    type="file"
    accept="image/jpeg,image/png,image/webp,image/heic,application/pdf"
    onchange={upload}
    disabled={uploading}
    aria-label="Attach a receipt"
  />
  {#if uploading}
    <span class="muted">Uploading…</span>
  {/if}
  {#if errorMessage}
    <span class="field-error">{errorMessage}</span>
  {/if}
</div>
