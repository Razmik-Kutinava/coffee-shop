<script>
  import { onMount } from "svelte"
  import { api } from "../lib/api.js"

  let categories = $state(0)
  let products = $state(0)

  onMount(async () => {
    try {
      const c = await api("/categories")
      categories = c.length
      const p = await api("/products")
      products = p.length
    } catch {
      /* ignore */
    }
  })
</script>

<h1 class="mb-4 text-xl font-bold">Профиль</h1>
<p class="mb-2 text-[#a0a0a0]">Bar Shop · CODE:BLACK · Самара</p>
<p class="text-sm text-[#a0a0a0]">
  В каталоге: {categories} категорий, {products} товаров.
</p>
<p class="mt-6 text-sm text-[#a0a0a0]">
  Авторизация через Telegram и история заказов подключаются по интеграции из документации.
</p>
