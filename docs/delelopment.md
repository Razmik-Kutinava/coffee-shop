# DEVELOPMENT - Процесс разработки Bar Shop

## РОЛИ В КОМАНДЕ

Проект использует 5 специализированных AI агентов, каждый отвечает за свою зону.

### 1. BACKEND_AGENT 🔴
**Отвечает за:** Rails API, модели, бизнес-логика
**Файлы:** `app/models/`, `app/controllers/api/`, `db/migrate/`
**Документация:** `/docs/DATABASE.md`, `/docs/API.md`

### 2. FRONTEND_AGENT 🔵  
**Отвечает за:** Svelte UI, компоненты, стили
**Файлы:** `app/frontend/`
**Документация:** `/docs/FRONTEND.md`

### 3. ADMIN_AGENT 🟢
**Отвечает за:** Avo Admin конфигурация
**Файлы:** `app/avo/`
**Документация:** `/docs/ADMIN.md`

### 4. INTEGRATION_AGENT 🟡
**Отвечает за:** Telegram Mini App, PWA, внешние API
**Файлы:** `app/frontend/lib/telegram.js`, `public/manifest.json`
**Документация:** `/docs/INTEGRATIONS.md`

### 5. DEVOPS_AGENT 🟣
**Отвечает за:** Deploy, окружение, CI/CD  
**Файлы:** `fly.toml`, `Procfile`, `.env`
**Документация:** `/docs/DEPLOYMENT.md`

---

## ЭТАПЫ РАЗРАБОТКИ

### Phase 1: Setup (2-3 часа)
**Ответственный:** DEVOPS_AGENT + BACKEND_AGENT

**Задачи:**
- [ ] Инициализировать Rails проект
- [ ] Настроить Vite + Svelte
- [ ] Подключить PostgreSQL
- [ ] Создать базовые миграции
- [ ] Настроить Avo gem
- [ ] Seeds с тестовыми данными

**Команды:**
```bash
rails new bar-shop --database=postgresql
cd bar-shop
bundle add vite_rails
bundle exec vite install
bundle add avo
rails generate avo:install
rails db:create db:migrate
```

**Проверка:**
```bash
rails s
# http://localhost:3000 - работает
# http://localhost:3000/admin - Avo работает
```

---

### Phase 2: Backend Core (4-6 часов)
**Ответственный:** BACKEND_AGENT

**Задачи:**
- [ ] Models: User, Category, Product, ModifierGroup, Modifier
- [ ] Validations для всех моделей
- [ ] Associations (belongs_to, has_many)
- [ ] Scopes: active, in_stock
- [ ] Seeds с 9 товарами из PROMPT.md

**Команды:**
```bash
rails g model User telegram_id:bigint:uniq name:string phone:string balance:decimal points:integer discount_percent:decimal
rails g model Category name:string position:integer active:boolean
rails g model Product category:references name:string description:text price:decimal image_url:string stock:integer active:boolean
rails g model ModifierGroup product:references name:string modifier_type:string position:integer
rails g model Modifier modifier_group:references name:string price_change:decimal position:integer
rails db:migrate
```

**Проверка:**
```ruby
rails c
Product.count  # 9
Product.first.category.name  # "Фильтр-кофе"
Product.first.modifier_groups.count  # > 0
```

---

### Phase 3: API Controllers (3-4 часа)
**Ответственный:** BACKEND_AGENT

**Задачи:**
- [ ] Api::CategoriesController (index)
- [ ] Api::ProductsController (index, show)
- [ ] Api::CartController (add, show, remove)
- [ ] Api::OrdersController (create, show)
- [ ] Api::PromoCodesController (apply)

**Endpoints:**
```
GET  /api/categories          # с вложенными products
GET  /api/products            # все товары
GET  /api/products/:id        # с modifier_groups и modifiers
POST /api/cart/add            # добавить в корзину (session)
GET  /api/cart                # получить корзину
POST /api/orders              # создать заказ
POST /api/promo_codes/apply   # применить промокод
```

**Проверка:**
```bash
curl http://localhost:3000/api/products | jq
# Должен вернуть массив товаров
```

---

### Phase 4: Frontend Layout (2-3 часа)
**Ответственный:** FRONTEND_AGENT

**Задачи:**
- [ ] Базовый layout (header, bottom nav)
- [ ] Роутинг (svelte-spa-router)
- [ ] Dark theme CSS
- [ ] Общие компоненты (Button, Card)

**Структура:**
```
app/frontend/
├── entrypoints/
│   └── app.js              # Entry point
├── components/
│   ├── Layout.svelte
│   ├── Header.svelte
│   ├── BottomNav.svelte
│   └── ui/
│       ├── Button.svelte
│       └── Card.svelte
├── routes/
│   ├── Catalog.svelte
│   ├── Product.svelte
│   ├── Cart.svelte
│   ├── Checkout.svelte
│   └── Profile.svelte
└── stores/
    ├── cart.js
    └── user.js
```

**Проверка:**
```
http://localhost:3000
- Виден header
- Виден bottom nav
- Роутинг работает
```

---

### Phase 5: Каталог товаров (4-5 часов)
**Ответственный:** FRONTEND_AGENT

**Задачи:**
- [ ] Catalog.svelte - главная страница
- [ ] ProductCard.svelte - карточка товара
- [ ] CategorySection.svelte - секция категории
- [ ] Горизонтальный скролл карточек
- [ ] Кнопка "Смотреть все"
- [ ] Поиск (опционально)

**Компоненты:**
```svelte
<!-- Catalog.svelte -->
<script>
  import { onMount } from 'svelte';
  let categories = [];
  
  onMount(async () => {
    const res = await fetch('/api/categories');
    categories = await res.json();
  });
</script>

{#each categories as category}
  <CategorySection {category} />
{/each}
```

**Проверка:**
- Видны 2 категории
- Карточки скроллятся горизонтально
- Цены, названия правильные

---

### Phase 6: Карточка товара (5-6 часов)
**Ответственный:** FRONTEND_AGENT

**Задачи:**
- [ ] Product.svelte - детальная страница
- [ ] Модификаторы (radio, checkbox)
- [ ] Расчет итоговой цены с модификаторами
- [ ] Добавление в корзину
- [ ] Кнопки "Написать", "Поделиться", "Избранное"

**Логика:**
```javascript
let selectedModifiers = {};
let totalPrice = basePrice;

function updatePrice() {
  let additionalPrice = 0;
  Object.values(selectedModifiers).forEach(mod => {
    additionalPrice += mod.price_change;
  });
  totalPrice = basePrice + additionalPrice;
}
```

**Проверка:**
- Модификаторы работают
- Цена пересчитывается
- Добавление в корзину работает

---

### Phase 7: Корзина (4-5 часов)
**Ответственный:** FRONTEND_AGENT + BACKEND_AGENT

**Задачи:**
- [ ] Cart.svelte - страница корзины
- [ ] Изменение количества (+/-)
- [ ] Удаление товара
- [ ] Применение промокода
- [ ] Расчет итоговой суммы

**Backend (session):**
```ruby
# app/controllers/api/cart_controller.rb
def add
  cart = session[:cart] || []
  cart << params[:item]
  session[:cart] = cart
  render json: { cart: cart }
end
```

**Проверка:**
- Товары отображаются
- +/- работает
- Промокод применяется
- Сумма правильная

---

### Phase 8: Чекаут (4-5 часов)
**Ответственный:** FRONTEND_AGENT + BACKEND_AGENT

**Задачи:**
- [ ] Checkout.svelte - форма оформления
- [ ] Валидация формы
- [ ] Создание заказа (POST /api/orders)
- [ ] Редирект на оплату (заглушка)

**Форма:**
```javascript
let orderData = {
  name: '',
  phone: '',
  comment: '',
  is_car_pickup: false,
  car_number: ''
};

async function submitOrder() {
  const res = await fetch('/api/orders', {
    method: 'POST',
    body: JSON.stringify({
      order: orderData,
      cart: $cart
    })
  });
  const { order_id } = await res.json();
  // Редирект на оплату
}
```

**Проверка:**
- Форма валидируется
- Заказ создается в БД
- Редирект работает

---

### Phase 9: Профиль (3-4 часа)
**Ответственный:** FRONTEND_AGENT + BACKEND_AGENT

**Задачи:**
- [ ] Profile.svelte
- [ ] История заказов
- [ ] Баланс/бонусы
- [ ] Избранное

**Проверка:**
- Профиль отображается
- Заказы видны
- Избранное работает

---

### Phase 10: Avo Admin (2-3 часа)
**Ответственный:** ADMIN_AGENT

**Задачи:**
- [ ] ProductResource
- [ ] CategoryResource
- [ ] ModifierGroupResource
- [ ] ModifierResource
- [ ] OrderResource
- [ ] PromoCodeResource

**Конфиг пример:**
```ruby
# app/avo/resources/product_resource.rb
class ProductResource < Avo::BaseResource
  self.title = :name
  
  field :id, as: :id
  field :name, as: :text, required: true
  field :price, as: :number
  field :stock, as: :number
  field :category, as: :belongs_to
  field :modifier_groups, as: :has_many
end
```

**Проверка:**
- http://localhost:3000/admin
- Все ресурсы доступны
- CRUD работает
- Можно добавить товар

---

### Phase 11: Telegram Integration (3-4 часа)
**Ответственный:** INTEGRATION_AGENT

**Задачи:**
- [ ] Telegram WebApp SDK
- [ ] Авторизация через telegram_id
- [ ] MainButton, BackButton
- [ ] HapticFeedback

**Код:**
```javascript
// app/frontend/lib/telegram.js
export function initTelegram() {
  if (window.Telegram?.WebApp) {
    const tg = window.Telegram.WebApp;
    tg.ready();
    tg.expand();
    return tg;
  }
  return null;
}
```

**Проверка:**
- Работает в Telegram
- Авторизация проходит
- Кнопки работают

---

### Phase 12: PWA (2-3 часа)
**Ответственный:** INTEGRATION_AGENT

**Задачи:**
- [ ] manifest.json
- [ ] Service Worker
- [ ] Icons (192x192, 512x512)
- [ ] Offline fallback

**Проверка:**
- Lighthouse PWA score > 90
- Можно добавить на главный экран
- Работает офлайн (базово)

---

### Phase 13: Deploy (2-3 часа)
**Ответственный:** DEVOPS_AGENT

**Задачи:**
- [ ] Fly.io / Render конфиг
- [ ] Environment variables
- [ ] PostgreSQL на продакшене
- [ ] Assets precompile
- [ ] Первый deploy

**Команды (Fly.io):**
```bash
fly launch
fly secrets set RAILS_MASTER_KEY=xxx
fly deploy
```

**Проверка:**
- Сайт доступен
- БД работает
- Админка работает

---

## GIT WORKFLOW

### Бранчи:
```
main           # Продакшн
develop        # Разработка
feature/*      # Фичи
fix/*          # Багфиксы
```

### Коммиты:
```bash
# Хорошие коммиты
git commit -m "feat: add Product model with validations"
git commit -m "fix: cart total calculation"
git commit -m "docs: update API.md"

# Плохие коммиты
git commit -m "update"
git commit -m "fixes"
git commit -m "wip"
```

### Pull Requests:
- Описание что сделано
- Скриншоты (для UI)
- Чеклист выполненных задач
- Линк на тестовый deploy

---

## ТЕСТИРОВАНИЕ

### Локальное тестирование:
```bash
# Setup
bundle install
cd app/frontend && npm install && cd ../..
rails db:create db:migrate db:seed

# Запуск
bin/dev

# Тесты (если есть)
rails test
npm test
```

### Тестирование на телефоне:
```bash
# IP адрес
ifconfig | grep "inet "

# Запуск
rails s -b 0.0.0.0

# Открыть на телефоне
http://192.168.x.x:3000
```

### Тестирование TG Mini App:
```bash
# Туннель
ngrok http 3000

# Взять https:// URL
# Настроить в @BotFather

# Открыть бота в Telegram
# Нажать на Web App
```

---

## DEBUGGING

### Backend:
```ruby
# Логи
Rails.logger.info "Product: #{@product.inspect}"

# Pry breakpoint
binding.pry

# Консоль
rails c
Product.first
```

### Frontend:
```javascript
// Console
console.log('Data:', data);

// Svelte reactive
$: console.log('Cart:', $cart);

// Network tab
// Смотри /api/* запросы
```

---

## ЧАСТО ЗАДАВАЕМЫЕ ВОПРОСЫ

### Q: Как добавить новый товар?
A: В админке `/admin` → Products → New Product

### Q: Как изменить промокод?
A: В админке `/admin` → Promo Codes → Edit

### Q: Как откатить миграцию?
A: `rails db:rollback`

### Q: Как очистить БД и пересидировать?
A: `rails db:reset`

### Q: Как посмотреть логи на продакшене?
A: `fly logs` (Fly.io) или в dashboard (Render)

### Q: Как обновить Svelte bundle?
A: `cd app/frontend && npm run build`

### Q: Как добавить новую страницу?
A: Создать `app/frontend/routes/NewPage.svelte` и добавить в роутер

---

## КОНТАКТЫ

Если вопросы - пиши, не импровизируй.

**Документация:**
- `/PROMPT.md` - главное ТЗ
- `/docs/DATABASE.md` - схема БД
- `/docs/API.md` - API endpoints
- `/docs/FRONTEND.md` - фронтенд архитектура
- `/docs/ADMIN.md` - Avo конфиги
- `/docs/INTEGRATIONS.md` - TG + PWA
- `/docs/DEPLOYMENT.md` - deploy

**Удачи!** 🚀
