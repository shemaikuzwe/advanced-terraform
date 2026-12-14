<script lang="ts">
  import type { LayoutProps } from './$types';
  import '../app.css';

  let { children }: LayoutProps = $props();
</script>

<svelte:head>
  <title>Initech — Expense Ledger</title>
  <meta name="description" content="Track expenses and attach receipt photos." />
</svelte:head>

<div class="shell">
  <header class="topbar">
    <a class="brand" href="/">
      <span class="mark">I</span>
      <span>Initech <small>Expense Ledger</small></span>
    </a>
    <nav>
      <a href="/">Expenses</a>
      <a class="button primary" href="/expenses/new">New expense</a>
    </nav>
  </header>
  <main>
    {@render children()}
  </main>
</div>
