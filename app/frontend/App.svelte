<script>
  import Router from "svelte-spa-router"
  import Header from "./components/Header.svelte"
  import BottomNav from "./components/BottomNav.svelte"
  import Catalog from "./routes/Catalog.svelte"
  import Product from "./routes/Product.svelte"
  import Cart from "./routes/Cart.svelte"
  import Checkout from "./routes/Checkout.svelte"
  import Profile from "./routes/Profile.svelte"
  import { initTelegram } from "./lib/telegram.js"

  initTelegram()

  const routes = {
    "/": Catalog,
    "/product/:id": Product,
    "/cart": Cart,
    "/checkout": Checkout,
    "/profile": Profile
  }
</script>

<div class="min-h-screen bg-[#1a1a1a] text-white">
  <Header />
  <main class="mx-auto max-w-lg px-3 pb-28 pt-14">
    <Router {routes} />
  </main>
  <BottomNav />
</div>
