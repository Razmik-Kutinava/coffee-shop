<script>
  import { onMount } from "svelte"
  import { push } from "svelte-spa-router"
  import { api } from "../lib/api.js"

  let { params } = $props()

  let product = $state(null)
  let loading = $state(true)
  let error = $state(null)
  let selected = $state({})
  let qty = $state(1)

  onMount(async () => {
    try {
      product = await api(`/products/${params.id}`)
      for (const g of product.modifier_groups) {
        if (g.modifier_type === "radio") {
          selected[g.id] = g.modifiers[0]?.id
        } else {
          selected[g.id] = []
        }
      }
      selected = { ...selected }
    } catch (e) {
      error = e.message
    } finally {
      loading = false
    }
  })

  function toggleCheckbox(groupId, modId) {
    const arr = [ ...(selected[groupId] || []) ]
    const i = arr.indexOf(modId)
    if (i >= 0) arr.splice(i, 1)
    else arr.push(modId)
    selected[groupId] = arr
    selected = { ...selected }
  }

  let totalPrice = $derived.by(() => {
    if (!product) return 0
    let t = Number(product.price)
    for (const g of product.modifier_groups) {
      if (g.modifier_type === "radio") {
        const mid = selected[g.id]
        const m = g.modifiers.find((x) => x.id === mid)
        if (m) t += Number(m.price_change)
      } else {
        for (const mid of selected[g.id] || []) {
          const m = g.modifiers.find((x) => x.id === mid)
          if (m) t += Number(m.price_change)
        }
      }
    }
    return t * qty
  })

  async function addToCart() {
    const selected_modifiers = []
    for (const g of product.modifier_groups) {
      if (g.modifier_type === "radio") {
        const mid = selected[g.id]
        const m = g.modifiers.find((x) => x.id === mid)
        if (m)
          selected_modifiers.push({
            id: m.id,
            name: m.name,
            price: Number(m.price_change)
          })
      } else {
        for (const mid of selected[g.id] || []) {
          const m = g.modifiers.find((x) => x.id === mid)
          if (m)
            selected_modifiers.push({
              id: m.id,
              name: m.name,
              price: Number(m.price_change)
            })
        }
      }
    }
    await api("/cart/add", {
      method: "POST",
      body: JSON.stringify({
        product_id: product.id,
        quantity: qty,
        selected_modifiers
      })
    })
    push("/cart")
  }
</script>

{#if loading}
  <p class="text-[#a0a0a0]">Загрузка…</p>
{:else if error}
  <p class="text-red-400">{error}</p>
{:else if product}
  {#if product.image_url}
    <img src={product.image_url} alt="" class="mb-4 w-full rounded-xl object-cover" />
  {/if}
  <h1 class="mb-2 text-xl font-bold leading-tight">{product.name}</h1>
  <p class="mb-4 text-sm text-[#a0a0a0]">{product.description}</p>

  {#each product.modifier_groups as g (g.id)}
    <div class="mb-4">
      <p class="mb-2 text-sm font-medium">{g.name}</p>
      {#if g.modifier_type === "radio"}
        <div class="flex flex-wrap gap-2">
          {#each g.modifiers as m (m.id)}
            <label class="cursor-pointer">
              <input
                type="radio"
                name={"mg-" + g.id}
                checked={selected[g.id] === m.id}
                onchange={() => {
                  selected[g.id] = m.id
                  selected = { ...selected }
                }}
                class="peer sr-only"
              />
              <span
                class="inline-block rounded-lg border border-[#3a3a3a] px-3 py-2 text-sm peer-checked:border-[#ff8c42] peer-checked:bg-[#3a2a1a]"
              >
                {m.name}
                {#if Number(m.price_change) > 0}
                  <span class="text-[#ff8c42]">+{m.price_change}₽</span>
                {/if}
              </span>
            </label>
          {/each}
        </div>
      {:else}
        <div class="flex flex-wrap gap-2">
          {#each g.modifiers as m (m.id)}
            <label class="cursor-pointer">
              <input
                type="checkbox"
                checked={(selected[g.id] || []).includes(m.id)}
                onchange={() => toggleCheckbox(g.id, m.id)}
                class="peer sr-only"
              />
              <span
                class="inline-block rounded-lg border border-[#3a3a3a] px-3 py-2 text-sm peer-checked:border-[#ff8c42] peer-checked:bg-[#3a2a1a]"
              >
                {m.name}
                {#if Number(m.price_change) > 0}
                  <span class="text-[#ff8c42]">+{m.price_change}₽</span>
                {/if}
              </span>
            </label>
          {/each}
        </div>
      {/if}
    </div>
  {/each}

  <div class="mb-4 flex items-center gap-3">
    <span class="text-sm text-[#a0a0a0]">Кол-во</span>
    <button
      type="button"
      class="rounded-lg bg-[#3a3a3a] px-3 py-1"
      onclick={() => (qty = Math.max(1, qty - 1))}
    >
      −
    </button>
    <span>{qty}</span>
    <button type="button" class="rounded-lg bg-[#3a3a3a] px-3 py-1" onclick={() => (qty = qty + 1)}>+</button>
  </div>

  <button
    type="button"
    class="w-full rounded-xl bg-[#ff8c42] py-4 text-lg font-semibold text-black disabled:opacity-40"
    disabled={product.stock <= 0}
    onclick={addToCart}
  >
    В корзину · {Math.round(totalPrice)}₽
  </button>
{/if}
