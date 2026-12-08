<script lang="ts">
  import type { PageProps } from './$types';
  import { CATEGORIES } from '$lib/schemas';

  let { data, form }: PageProps = $props();

  const values = $derived(form?.values ?? {});
  const errors = $derived(form?.errors ?? {});
</script>

<div class="page-head">
  <div>
    <h1>New expense</h1>
    <p class="muted">Log a purchase, then attach the receipt.</p>
  </div>
</div>

<section class="card">
  <div class="card-body">
    <form class="stack" method="POST">
      <div class="grid-2">
        <label>
          Merchant
          <input name="merchant" value={values.merchant ?? ''} placeholder="Office Depot" required />
          {#if errors.merchant}<span class="field-error">{errors.merchant}</span>{/if}
        </label>

        <label>
          Amount (USD)
          <input
            name="amount"
            value={values.amount ?? ''}
            placeholder="42.50"
            inputmode="decimal"
            required
          />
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
          <input name="spentOn" type="date" value={values.spentOn ?? data.today} required />
          {#if errors.spentOn}<span class="field-error">{errors.spentOn}</span>{/if}
        </label>
      </div>

      <label>
        Notes
        <textarea name="notes" placeholder="What was this for?">{values.notes ?? ''}</textarea>
        {#if errors.notes}<span class="field-error">{errors.notes}</span>{/if}
      </label>

      <div class="actions">
        <button class="button primary" type="submit">Save expense</button>
        <a class="button" href="/">Cancel</a>
      </div>
    </form>
  </div>
</section>
