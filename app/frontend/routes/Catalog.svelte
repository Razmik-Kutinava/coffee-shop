<script>
  import { onMount } from "svelte"
  import { api } from "../lib/api.js"
  import CategorySection from "../components/CategorySection.svelte"

  let categories = $state([])
  let loading = $state(true)
  let err = $state(null)

  onMount(async () => {
    try {
      categories = await api("/categories")
    } catch (e) {
      err = e.message
    } finally {
      loading = false
    }
  })
</script>

{#if loading}
  <p class="text-center text-[#a0a0a0]">Загрузка…</p>
{:else if err}
  <p class="text-center text-red-400">{err}</p>
{:else}
  {#each categories as cat (cat.id)}
    <CategorySection category={cat} />
  {/each}
{/if}
