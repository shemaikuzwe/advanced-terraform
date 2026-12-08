<script lang="ts">
  import type { PageProps } from './$types';
  import { formatDate } from '$lib/format';
  import { formatCents } from '$lib/money';

  let { data }: PageProps = $props();
</script>

<div class="page-head">
  <div>
    <h1>Expenses</h1>
    <p class="muted">{data.expenses.length} recorded</p>
  </div>
  <a class="button primary" href="/expenses/new">New expense</a>
</div>

<section class="stats">
  <div class="stat">
    <span>Total</span>
    <strong>{formatCents(data.totalCents)}</strong>
  </div>
  <div class="stat">
    <span>This month</span>
    <strong>{formatCents(data.monthCents)}</strong>
  </div>
  <div class="stat">
    <span>Categories</span>
    <strong>{data.byCategory.length}</strong>
  </div>
</section>

<section class="card">
  {#if data.expenses.length === 0}
    <div class="empty">
      <strong>No expenses yet</strong>
      Add your first expense and attach a receipt photo.
      <div style="margin-top: 14px;">
        <a class="button primary" href="/expenses/new">Add expense</a>
      </div>
    </div>
  {:else}
    <table>
      <thead>
        <tr>
          <th>Date</th>
          <th>Merchant</th>
          <th>Category</th>
          <th>Receipts</th>
          <th class="amount">Amount</th>
        </tr>
      </thead>
      <tbody>
        {#each data.expenses as expense (expense.id)}
          <tr>
            <td><a href="/expenses/{expense.id}">{formatDate(expense.spentOn)}</a></td>
            <td><a href="/expenses/{expense.id}">{expense.merchant}</a></td>
            <td><span class="pill">{expense.category}</span></td>
            <td>{expense.receiptCount}</td>
            <td class="amount">{formatCents(expense.amountCents)}</td>
          </tr>
        {/each}
      </tbody>
    </table>
  {/if}
</section>

{#if data.byCategory.length > 0}
  <section class="card">
    <div class="card-head">
      <h2>By category</h2>
    </div>
    <table>
      <tbody>
        {#each data.byCategory as [category, cents] (category)}
          <tr>
            <td>{category}</td>
            <td class="amount">{formatCents(cents)}</td>
          </tr>
        {/each}
      </tbody>
    </table>
  </section>
{/if}
