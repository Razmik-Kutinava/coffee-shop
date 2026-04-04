<script>
  import { link } from "svelte-spa-router"
  import { ShoppingCart, User, Home } from "lucide-svelte"
</script>

<nav
  class="fixed bottom-0 left-0 right-0 z-40 border-t border-[#3a3a3a] bg-[#2a2a2a]/95 backdrop-blur"
>
  <div class="mx-auto flex max-w-lg justify-around py-2">
    <a use:link href="/" class="flex flex-col items-center gap-1 px-4 py-1 text-[#a0a0a0] hover:text-white">
      <Home class="h-6 w-6" />
      <span class="text-xs">Каталог</span>
    </a>
    <a use:link href="/cart" class="flex flex-col items-center gap-1 px-4 py-1 text-[#a0a0a0] hover:text-white">
      <ShoppingCart class="h-6 w-6" />
      <span class="text-xs">Корзина</span>
    </a>
    <a use:link href="/profile" class="flex flex-col items-center gap-1 px-4 py-1 text-[#a0a0a0] hover:text-white">
      <User class="h-6 w-6" />
      <span class="text-xs">Профиль</span>
    </a>
  </div>
</nav>
