# FRONTEND - Svelte архитектура

## СТЕК

- **Framework:** Svelte 4
- **Build tool:** Vite
- **Router:** svelte-spa-router
- **State:** Svelte stores
- **Styling:** Tailwind CSS
- **Icons:** Lucide icons

---

## СТРУКТУРА

```
app/frontend/
├── entrypoints/
│   └── app.js              # Entry point
├── components/
│   ├── Layout.svelte       # Основной layout
│   ├── Header.svelte
│   ├── BottomNav.svelte
│   ├── ProductCard.svelte
│   ├── CategorySection.svelte
│   └── ui/
│       ├── Button.svelte
│       ├── Input.svelte
│       └── Modal.svelte
├── routes/
│   ├── Catalog.svelte      # Главная
│   ├── Product.svelte      # Карточка товара
│   ├── Cart.svelte         # Корзина
│   ├── Checkout.svelte     # Оформление
│   └── Profile.svelte      # Профиль
├── stores/
│   ├── cart.js             # Корзина
│   ├── user.js             # Юзер
│   └── telegram.js         # TG integration
├── lib/
│   ├── api.js              # API calls
│   ├── telegram.js         # TG SDK wrapper
│   └── utils.js            # Утилиты
└── styles/
    └── app.css             # Tailwind + custom
```

---

## STORES

### cart.js
```javascript
import { writable } from 'svelte/store';

function createCart() {
  const { subscribe, set, update } = writable([]);
  
  return {
    subscribe,
    add: (product, modifiers) => update(items => {
      const existing = items.find(i => 
        i.product_id === product.id && 
        JSON.stringify(i.modifiers) === JSON.stringify(modifiers)
      );
      
      if (existing) {
        existing.quantity += 1;
        return [...items];
      }
      
      return [...items, {
        product_id: product.id,
        product,
        quantity: 1,
        modifiers
      }];
    }),
    remove: (index) => update(items => {
      items.splice(index, 1);
      return items;
    }),
    updateQuantity: (index, delta) => update(items => {
      items[index].quantity += delta;
      if (items[index].quantity <= 0) {
        items.splice(index, 1);
      }
      return items;
    }),
    clear: () => set([]),
    getTotal: () => {
      let items;
      subscribe(val => items = val)();
      return items.reduce((sum, item) => {
        const basePrice = item.product.price;
        const modifiersPrice = item.modifiers.reduce((s, m) => s + m.price_change, 0);
        return sum + (basePrice + modifiersPrice) * item.quantity;
      }, 0);
    }
  };
}

export const cart = createCart();
```

---

## COMPONENTS

### ProductCard.svelte
```svelte
<script>
  export let product;
  import { cart } from '$lib/stores/cart';
  
  function addToCart() {
    if (product.stock <= 0) {
      alert('Нет в наличии');
      return;
    }
    cart.add(product, []);
  }
</script>

<div class="product-card {product.stock <= 0 ? 'opacity-50' : ''}">
  <img src={product.image_url} alt={product.name} />
  <h3>{product.name}</h3>
  <p class="price">{product.price}₽</p>
  
  <div class="actions">
    <button on:click={addToCart} disabled={product.stock <= 0}>
      {product.stock > 0 ? 'В корзину' : 'Нет в наличии'}
    </button>
  </div>
</div>

<style>
  .product-card {
    background: var(--bg-secondary);
    border-radius: 12px;
    padding: 16px;
  }
  
  .opacity-50 {
    opacity: 0.5;
    pointer-events: none;
  }
</style>
```

---

## API CALLS

### lib/api.js
```javascript
const BASE_URL = '/api';

export async function fetchProducts() {
  const res = await fetch(`${BASE_URL}/products`);
  if (!res.ok) throw new Error('Failed to fetch');
  return res.json();
}

export async function fetchProduct(id) {
  const res = await fetch(`${BASE_URL}/products/${id}`);
  if (!res.ok) throw new Error('Product not found');
  return res.json();
}

export async function createOrder(orderData) {
  const res = await fetch(`${BASE_URL}/orders`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(orderData)
  });
  if (!res.ok) throw new Error('Order failed');
  return res.json();
}

export async function applyPromoCode(code, total) {
  const res = await fetch(`${BASE_URL}/promo_codes/apply`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ code, order_total: total })
  });
  if (!res.ok) {
    const err = await res.json();
    throw new Error(err.error);
  }
  return res.json();
}
```

---

## ROUTING

```javascript
// app.js
import { Router } from 'svelte-spa-router';
import Catalog from './routes/Catalog.svelte';
import Product from './routes/Product.svelte';
import Cart from './routes/Cart.svelte';
import Checkout from './routes/Checkout.svelte';
import Profile from './routes/Profile.svelte';

const routes = {
  '/': Catalog,
  '/product/:id': Product,
  '/cart': Cart,
  '/checkout': Checkout,
  '/profile': Profile
};

export default Router;
```

---

## DARK THEME

```css
/* styles/app.css */
:root {
  --bg-primary: #1a1a1a;
  --bg-secondary: #2a2a2a;
  --text-primary: #ffffff;
  --text-secondary: #a0a0a0;
  --accent: #ff8c42;
  --accent-hover: #ff7028;
  --border: #3a3a3a;
}

body {
  background: var(--bg-primary);
  color: var(--text-primary);
  font-family: system-ui, -apple-system, sans-serif;
}
```

---

## ПОЛЕЗНЫЕ ПАТТЕРНЫ

### Reactive calculations
```svelte
<script>
  let price = 295;
  let quantity = 1;
  $: total = price * quantity;
</script>

<p>Total: {total}₽</p>
```

### Await blocks
```svelte
<script>
  let productsPromise = fetchProducts();
</script>

{#await productsPromise}
  <p>Loading...</p>
{:then products}
  {#each products as product}
    <ProductCard {product} />
  {/each}
{:catch error}
  <p>Error: {error.message}</p>
{/await}
```

---

Готово! Фронтенд документация завершена.