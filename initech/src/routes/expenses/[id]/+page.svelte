<script lang="ts">
  import { invalidateAll } from '$app/navigation';
  import type { PageProps } from './$types';
  import { CATEGORIES } from '$lib/schemas';
  import { formatBytes, formatDate } from '$lib/format';
  import { formatCents } from '$lib/money';
  import ReceiptUploader from '$lib/components/ReceiptUploader.svelte';

  let { data, form }: PageProps = $props();

  type EditValues = {
    merchant: string;
    amount: string;
    category: string;
    spentOn: string;
    notes: string;
  };

  function editValues(): EditValues {
    const saved = form?.values;
    if (saved) {
      return {
        merchant: saved.merchant ?? '',
        amount: saved.amount ?? '',
        category: saved.category ?? data.expense.category,
        spentOn: saved.spentOn ?? data.expense.spentOn,
        notes: saved.notes ?? ''
      };
    }

    return {
      merchant: data.expense.merchant,
      amount: (data.expense.amountCents / 100).toFixed(2),
      category: data.expense.category,
      spentOn: data.expense.spentOn,
      notes: data.expense.notes ?? ''
    };
  }

  const values: EditValues = $derived(editValues());
  const errors: Record<string, string> = $derived(form?.errors ?? {});

  async function removeReceipt(id: number) {
    if (!confirm('Delete this receipt?')) return;
    const response = await fetch(`/api/receipts/${id}`, { method: 'DELETE' });
    if (!response.ok) {
      alert('Could not delete the receipt.');
      return;
    }
    await invalidateAll();
  }
</script>

<div class="detail-top">
  <div>
    <a class="muted" href="/">← All expenses</a>
    <h1>{data.expense.merchant}</h1>
    <p class="muted">
      {formatDate(data.expense.spentOn)} · <span class="pill">{data.expense.category}</span>
    </p>
  </div>
  <div class="detail-amount">{formatCents(data.expense.amountCents)}</div>
</div>

{#if form && 'saved' in form}
  <div class="notice" style="margin-bottom: 18px;">Changes saved.</div>
{/if}

<section class="card">
  <div class="card-head">
    <h2>Details</h2>
  </div>
  <div class="card-body">
    <form class="stack" method="POST" action="?/update">
      <div class="grid-2">
        <label>
          Merchant
          <input name="merchant" value={values.merchant ?? ''} required />
          {#if errors.merchant}<span class="field-error">{errors.merchant}</span>{/if}
        </label>

        <label>
          Amount (USD)
          <input name="amount" value={values.amount ?? ''} inputmode="decimal" required />
          {#if errors.amount}<span class="field-error">{errors.amount}</span>{/if}
        </label>
      </div>

      <div class="grid-2">
        <label>
          Category
          <select name="category">
            {#each CATEGORIES as category (category)}
              <option value={category} selected={values.category === category}>{category}</option>
            {/each}
          </select>
          {#if errors.category}<span class="field-error">{errors.category}</span>{/if}
        </label>

        <label>
          Date
          <input name="spentOn" type="date" value={values.spentOn ?? ''} required />
          {#if errors.spentOn}<span class="field-error">{errors.spentOn}</span>{/if}
        </label>
      </div>

      <label>
        Notes
        <textarea name="notes">{values.notes ?? ''}</textarea>
        {#if errors.notes}<span class="field-error">{errors.notes}</span>{/if}
      </label>

      <div class="actions">
        <button class="button primary" type="submit">Save changes</button>
      </div>
    </form>
  </div>
</section>

<section class="card">
  <div class="card-head">
    <h2>Receipts ({data.receipts.length})</h2>
  </div>
  <div class="card-body">
    <ReceiptUploader expenseId={data.expense.id} />

    {#if data.receipts.length > 0}
      <div class="receipts" style="margin-top: 18px;">
        {#each data.receipts as receipt (receipt.id)}
          <div class="receipt">
            {#if receipt.contentType.startsWith('image/')}
              <a href={receipt.url} target="_blank" rel="noreferrer">
                <img src={receipt.url} alt="Receipt for {data.expense.merchant}" loading="lazy" />
              </a>
            {:else}
              <a class="file" href={receipt.url} target="_blank" rel="noreferrer">PDF receipt</a>
            {/if}
            <div class="receipt-foot">
              <span>{formatBytes(receipt.sizeBytes)}</span>
              <button class="link-button" type="button" onclick={() => removeReceipt(receipt.id)}>
                Delete
              </button>
            </div>
          </div>
        {/each}
      </div>
    {:else}
      <p class="muted" style="margin-top: 14px;">No receipts attached yet.</p>
    {/if}
  </div>
</section>

<section class="card">
  <div class="card-body actions">
    <form
      method="POST"
      action="?/delete"
      onsubmit={(event) => {
        if (!confirm('Delete this expense and all of its receipts?')) event.preventDefault();
      }}
    >
      <button class="button danger" type="submit">Delete expense</button>
    </form>
  </div>
</section>
