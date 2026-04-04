# BAR SHOP - Telegram Mini App / Mobile Web

## КРИТИЧЕСКОЕ: Прочитай это ПЕРЕД началом работы

Это проект интернет-магазина кофе для бара CODE:BLACK (Самара, РФ).

**ВАЖНО:**
- 75% пользователей = переход по QR-коду (мобильный сайт)
- 25% пользователей = Telegram Mini App
- Интернет в РФ медленный (3G), скорость загрузки КРИТИЧНА
- Админы бара НЕ разработчики - админка должна быть ПРОСТОЙ
- Проект "отдал и ушел" - минимум багов, максимум стабильности

---

## ТЕХНОЛОГИЧЕСКИЙ СТЕК

```
Backend:     Rails 8 (API + Server-Side Rendering)
Frontend:    Svelte (через Vite-Rails)
Admin UI:    Avo Admin gem (готовая админка)
Database:    PostgreSQL
Queue:       Solid Queue
Payments:    ЮКасса (платежи + ОФД)
PWA:         @vite-pwa/sveltekit
Deploy:      Fly.io / Render
```

**ПОЧЕМУ ЭТОТ СТЕК:**
- Svelte = bundle 50-100KB (загрузка 0.4-0.6 сек на 3G) 
- Один репозиторий, один deploy
- Avo = готовая админка за 5 минут конфига
- Rails = стабильность 15+ лет

---

## СТРУКТУРА ПРОЕКТА

```
bar-shop/
├── app/
│   ├── models/              # Rails модели
│   ├── controllers/
│   │   ├── api/            # JSON API для Svelte
│   │   └── pages_controller.rb  # Рендерит Svelte entry point
│   ├── avo/                # Конфиги Avo Admin
│   └── frontend/           # Svelte приложение
│       ├── entrypoints/
│       │   └── app.js      # Entry point
│       ├── components/     # Svelte компоненты
│       ├── stores/         # Svelte stores (корзина, etc)
│       ├── lib/           # Утилиты
│       └── routes/        # Роутинг
├── db/
│   ├── migrate/           # Миграции
│   └── seeds.rb           # Тестовые данные
├── docs/
│   ├── DEVELOPMENT.md     # Процесс разработки
│   ├── DATABASE.md        # БД схема
│   ├── API.md             # API endpoints
│   ├── FRONTEND.md        # Фронтенд архитектура
│   └── DEPLOYMENT.md      # Инструкции по deploy
├── .cursorrules           # Правила для AI агентов
└── README.md
```

---

## БАЗА ДАННЫХ

### Схема таблиц:

```ruby
# users
id: bigint (PK)
telegram_id: bigint (unique, indexed)
telegram_username: string
name: string
phone: string
balance: decimal(10,2) default: 0
points: integer default: 0
discount_percent: decimal(5,2) default: 0
created_at: datetime
updated_at: datetime

# categories
id: bigint (PK)
name: string (not null)
position: integer (для сортировки)
active: boolean default: true
created_at: datetime
updated_at: datetime

# products
id: bigint (PK)
category_id: bigint (FK → categories)
name: string (not null)
description: text
price: decimal(10,2) (not null)
image_url: string
stock: integer default: 0  # ← ВАЖНО для "нет в наличии"
active: boolean default: true
nutrition_info: jsonb  # {"proteins": 0.04, "fats": 0, "carbs": 0.06}
allergens: text
volume_ml: integer
created_at: datetime
updated_at: datetime

# modifier_groups
id: bigint (PK)
product_id: bigint (FK → products)
name: string (not null)  # "Температура", "Вкус", "Сладость"
modifier_type: string    # "radio" (один выбор) или "checkbox" (много)
position: integer
created_at: datetime
updated_at: datetime

# modifiers
id: bigint (PK)
modifier_group_id: bigint (FK → modifier_groups)
name: string (not null)  # "Горячий", "Со льдом"
price_change: decimal(10,2) default: 0  # +30₽ или 0₽
position: integer
created_at: datetime
updated_at: datetime

# orders
id: bigint (PK)
user_id: bigint (FK → users)
total: decimal(10,2) (not null)
status: string  # "pending", "paid", "preparing", "ready", "completed", "cancelled"
payment_method: string  # "balance", "card"
payment_id: string  # ID платежа в ЮКассе
pickup_time: string  # "Готовим 5-7 мин"
is_car_pickup: boolean default: false
comment: text
promo_code_id: bigint (FK → promo_codes, nullable)
discount_amount: decimal(10,2) default: 0
created_at: datetime
updated_at: datetime

# order_items
id: bigint (PK)
order_id: bigint (FK → orders)
product_id: bigint (FK → products)
quantity: integer (not null)
price: decimal(10,2) (not null)  # цена товара на момент заказа
selected_modifiers: jsonb  # [{"name": "Со льдом", "price": 0}, {"name": "Сливки", "price": 30}]
created_at: datetime
updated_at: datetime

# promo_codes
id: bigint (PK)
code: string (unique, not null, indexed)
discount_type: string  # "percent" или "fixed"
discount_value: decimal(10,2)
usage_limit: integer  # сколько раз можно использовать всего (null = безлимит)
usage_count: integer default: 0  # сколько раз уже использован
active: boolean default: true
expires_at: datetime (nullable)
created_at: datetime
updated_at: datetime

# promo_code_usages
id: bigint (PK)
promo_code_id: bigint (FK → promo_codes)
user_id: bigint (FK → users)
order_id: bigint (FK → orders)
used_at: datetime
# UNIQUE INDEX на (promo_code_id, user_id) ← ВАЖНО: один промокод = один раз на юзера
```

---

## КАТАЛОГ ТОВАРОВ (из реальных данных)

### Категория 1: "Фильтр-кофе"

**1. Фильтр-кофе Гватемала, без кофеина**
- Цена: 295₽
- Остаток: 26 шт
- Описание: "Альтернативный кофе без кофемашины. Готовим фильтром и батч-брю — вкус мягче, чище, без горечи. Фильтр без кофеина — для паузы без стимуляции. Тот же насыщенный аромат и тело, что у классического фильтра, но без эффекта бодрости. Подходит для вечера или спокойного ритма дня. Арабика из Гватемалы декофеинизация водой и воздухом. Бережный метод сохраняет вкус. Вкус: черешня, карамель, зелёный чай с лимоном. Лёгкий и сбалансированный профиль."
- Состав: "заваренный кофе (декофеинизированная арабика 100%)"
- Аллергены: "-"
- Может содержать: "молоко (лактоза), глютен, орехи, злаки, соя, цитрусовые, какао, специи"
- Объем: 250 мл
- БЖУ: белки 0.04, жиры 0, углеводы 0.06
- Модификаторы:
  * Температура (radio): Горячий (+0₽), Со льдом (+0₽), Стандарт (+0₽)
  * Вкус (radio): Кардамон и корица (+0₽), Яблоко и корица (+30₽), Пряный (+30₽)
  * Сладость (radio): Сахар (+0₽), Топинамбур (+30₽), Мёд (+30₽)
  * Текстура (checkbox): Сливки (+30₽)
  * Получение (checkbox): В машине (+0₽)

**2. Фильтр-кофе Бразилия**
- Цена: 179₽
- Остаток: 8 шт
- Описание: "Альтернативный кофе без кофемашины. Готовим фильтром и батч-брю — вкус мягче, чище, без горечи. Классический чёрный кофе, но не американо. Фильтр раскрывает вкус глубже и мягче — можно пить сразу, без ожидания, пока остынет. Арабика из региона Серрадо (Бразилия). Низкая кислотность, округлое тело. Вкус: шоколад, орехи, карамель."
- Состав: "заваренный кофе"
- Аллергены: "-"
- Может содержать: "молоко (лактоза), глютен, орехи, злаки, соя, цитрусовые, какао, специи"
- Объем: 250 мл
- БЖУ: белки 0.04, жиры 0, углеводы 0.06
- Модификаторы:
  * Температура (radio): Горячий (+0₽), Со льдом (+0₽), Стандарт (+0₽)
  * Вкус (radio): Кардамон и корица (+0₽)
  * Сладость (radio): Сахар (+0₽), Топинамбур (+30₽), Мёд (+30₽)
  * Текстура (checkbox): Сливки (+30₽)
  * Получение (checkbox): В машине (+0₽)

### Категория 2: "Холодные"

**3. Бамбл**
- Цена: 315₽
- Остаток: 9 шт
- Описание: "Альтернативный кофе без кофемашины. Готовим cold brew — мягкий вкус, без горечи, с естественной сладостью. Кофе с ярким цитрусовым акцентом. Холодное заваривание подчёркивает сочные апельсиновые ноты, а карамель добавляет лёгкую сливочность и баланс. Фруктовый · освежающий · бодрящий. Отличный выбор, когда хочется кофе, но не классического вкуса."
- Состав: "cold brew кофе, апельсиновое пюре, карамельный сироп"
- Аллергены: "цитрусовые (апельсин), карамель (содержит сахар, возможно молочные компоненты)"
- Может содержать: "молоко (лактоза), глютен, орехи, злаки, соя, цитрусовые, какао, специи"
- Объем: 290 мл
- БЖУ: белки 0.2, жиры 0.1, углеводы 28.5
- Модификаторы:
  * Температура (radio): Убрать лёд (+0₽)
  * Сладость (radio): Сахар (+0₽), Топинамбур (+30₽), Мёд (+30₽)
  * Вкус (radio): Ярче кофе (+30₽)
  * Получение (checkbox): В машине (+0₽)

**4. Кофе-тоник**
- Цена: 295₽
- Остаток: 8 шт
- Описание: "Альтернативный кофе без кофемашины. Готовим на основе cold brew — без лишней горечи. Освежающий и лёгкий кофе-тоник. Лимонные ноты и хининовая горчинка тоника подчёркивают чистый кофейный вкус. Идеален для жаркого дня и быстрого перерыва."
- Состав: "cold brew кофе, тоник лимон"
- Аллергены: "цитрусовые (лимон)"
- Может содержать: "молоко (лактоза), глютен, орехи, злаки, соя, цитрусовые, какао, специи"
- Объем: 290 мл
- БЖУ: белки 0.108, жиры 0, углеводы 15.8
- Модификаторы:
  * Температура (radio): Убрать лёд (+0₽)
  * Сладость (radio): Сахар (+0₽), Топинамбур (+30₽), Мёд (+30₽)
  * Вкус (radio): Ярче кофе (+30₽)
  * Получение (checkbox): В машине (+0₽)

**5. Матча тоник**
- Цена: 195₽
- Остаток: 10 шт
- Описание: "Готовим вручную, без автоматики. Контролируем вкус на каждом этапе — напиток получается чистым и лёгким. Освежающий матча с лимонной яркостью. Цитрусовая свежесть тоника подчёркивает травянистые ноты зелёного чая и добавляет лёгкую горчинку. Лёгкий · цитрусовый · бодрящий. Идеален для жаркой погоды и быстрого перерыва."
- Состав: "матча, лимонный тоник"
- Аллергены: "лимон (цитрусовые)"
- Может содержать: "молоко (лактоза), глютен, орехи, злаки, соя, цитрусовые, какао, специи"
- Объем: 290 мл
- БЖУ: белки 0.6, жиры 0.1, углеводы 9.5
- Модификаторы:
  * Температура (radio): Убрать лёд (+0₽)
  * Сладость (radio): Сахар (+0₽), Топинамбур (+30₽), Мёд (+30₽)
  * Вкус (radio): Ярче матча (+30₽)
  * Получение (checkbox): В машине (+0₽)

**6. Cold Brew + пивной кордиал + сливки + лед**
- Цена: 385₽
- Остаток: 110 шт
- Описание: "Необычный пряный колд брю с пивным кордиалом и нежными сливками."
- Объем: 290 мл

**7. Cold Brew + сливки + лед**
- Цена: 0₽ ← ВНИМАНИЕ: бесплатный товар (возможно ошибка в данных, проверить)
- Остаток: 110 шт
- Описание: "Классический колд брю с бархатистыми сливками с лёгкой шоколадно-ореховой горчинкой."
- Объем: 270 мл

**8. Cold Brew + пряный манго + сливки + лед**
- Цена: 375₽
- Остаток: 110 шт
- Описание: "Тропический колд брю с пряным манго и нежными сливками."
- Объем: 270 мл

**9. Cold brew + клюква + имбирь + лед**
- Цена: 335₽
- Остаток: 110 шт
- Описание: "Освежающий колд брю с терпкой клюквой и имбирем."
- Объем: 290 мл

---

## ПРОМОКОДЫ

### Тестовый промокод для всех:
```
Код: CODEBLACK2025
Тип: percent
Скидка: 10%
Лимит использования: без лимита
Лимит на пользователя: 1 раз
```

**КРИТИЧЕСКИ ВАЖНО:**
- Промокод можно использовать ОДИН РАЗ на одного telegram_id
- Таблица promo_code_usages имеет UNIQUE INDEX на (promo_code_id, user_id)
- При попытке повторного использования → ошибка "Промокод уже использован"

---

## ДИЗАЙН И UI/UX

### Цветовая схема (Dark Theme):
```css
--bg-primary: #1a1a1a      /* Основной фон */
--bg-secondary: #2a2a2a    /* Карточки, формы */
--text-primary: #ffffff    /* Основной текст */
--text-secondary: #a0a0a0  /* Второстепенный текст */
--accent: #ff8c42          /* Кнопки, акценты (оранжевый) */
--accent-hover: #ff7028    /* Hover состояния */
--border: #3a3a3a          /* Рамки */
--success: #4caf50         /* Успех */
--error: #f44336           /* Ошибки */
```

### Главная страница (Каталог):
```
┌─────────────────────────────────┐
│ [🔍 Поиск...] [⇅] [☰]          │ ← Header фиксированный
├─────────────────────────────────┤
│ Фильтр-кофе      [Смотреть все→]│ ← Категория
│ ┌──────┐ ┌──────┐              │
│ │ [img]│ │ [img]│ → → →        │ ← Горизонтальный скролл
│ │ 295₽ │ │ 179₽ │              │
│ │ ♡ 🛒 │ │ ♡ 🛒 │              │
│ └──────┘ └──────┘              │
├─────────────────────────────────┤
│ Холодные         [Смотреть все→]│
│ ┌──────┐ ┌──────┐ ┌──────┐     │
│ │ [img]│ │ [img]│ │ [img]│ → → │
│ │ 315₽ │ │ 295₽ │ │ 195₽ │     │
│ │ ♡ 🛒 │ │ ♡ 🛒 │ │ ♡ 🛒 │     │
│ └──────┘ └──────┘ └──────┘     │
└─────────────────────────────────┘
│ [🛒 Корзина] [♡ Избранное] [👤]│ ← Bottom nav
└─────────────────────────────────┘
```

### Карточка товара:
```
┌─────────────────────────────────┐
│        [Большое фото]           │
│                                 │
├─────────────────────────────────┤
│ Фильтр-кофе Гватемала          │
│ без кофеина                     │
│                                 │
│ Температура:                    │
│ ○ Горячий  ○ Со льдом  ● Стд   │ ← Radio buttons
│                                 │
│ Вкус:                           │
│ ● Кардамон  ○ Яблоко (+30₽)    │
│                                 │
│ Сладость:                       │
│ ● Сахар  ○ Топинамбур (+30₽)   │
│                                 │
│ Текстура:                       │
│ ☐ Сливки (+30₽)                │ ← Checkbox
│                                 │
│ Получение:                      │
│ ☐ В машине                     │
│                                 │
│ [Описание]                      │
│ Альтернативный кофе без...      │
│                                 │
│ [Состав, БЖУ, аллергены]        │
├─────────────────────────────────┤
│ [✈️ Написать] [🔗 Поделиться] [♡]│ ← Кнопки справа внизу
├─────────────────────────────────┤
│ [  В корзину 295₽  ]           │ ← Большая кнопка
└─────────────────────────────────┘
```

### Корзина (пустая):
```
┌─────────────────────────────────┐
│         Корзина                 │
├─────────────────────────────────┤
│                                 │
│         🛒                      │
│    Корзина пуста                │
│                                 │
│  [Перейти в каталог]            │
│                                 │
└─────────────────────────────────┘
```

### Корзина (с товарами):
```
┌─────────────────────────────────┐
│ Корзина  [Активировать промокод]│
├─────────────────────────────────┤
│ ┌─────────────────────────────┐ │
│ │[img] Фильтр-кофе Гватемала  │ │
│ │     Цена/шт: 295₽           │ │
│ │     [- 1 +] [🗑]  295₽      │ │
│ └─────────────────────────────┘ │
│ ┌─────────────────────────────┐ │
│ │[img] Бамбл                  │ │
│ │     Цена/шт: 315₽           │ │
│ │     [- 1 +] [🗑]  315₽      │ │
│ └─────────────────────────────┘ │
├─────────────────────────────────┤
│ Товары:              610₽       │
│ Итого:               610₽       │
├─────────────────────────────────┤
│     [Оформить заказ]            │
└─────────────────────────────────┘
```

### Чекаут:
```
┌─────────────────────────────────┐
│ [Доставки нет] [●Самовывоз]    │ ← Табы
├─────────────────────────────────┤
│ ○ NAPI:BAR                     │ ← Точка выдачи
│   г Самара, ул Куйбышева, д 78 │
├─────────────────────────────────┤
│ 👤 Имя                          │
│ [_____________________]         │
│                                 │
│ 💬 Комментарий                  │
│ [_____________________]         │
│                                 │
│ 🚗 Я в автомобиле, можно сюда? │
│ [_____________________]         │ ← Номер машины (опционально)
│                                 │
│ ⏰ Время получения              │
│ Выдача: ул. Куйбышева, 78       │
│ Готовим 5-7 мин                 │
├─────────────────────────────────┤
│      [Продолжить]               │
└─────────────────────────────────┘
```

### Оплата:
```
┌─────────────────────────────────┐
│           295₽                  │
│      осталось 29:55             │ ← Таймер (30 мин)
├─────────────────────────────────┤
│ ○ Внутренний баланс             │
│   Мой счёт: 0₽                  │
│                                 │
│ ● Т-Банк                        │
│   Карта, СБП                    │
├─────────────────────────────────┤
│       [Оплатить] 🔒             │
└─────────────────────────────────┘
```

### Профиль:
```
┌─────────────────────────────────┐
│  [👤 фото]  Razmik              │
│  Баланс: 0₽                     │
│  Баллы: 0 🔥                    │
│  Персональная скидка: 0%        │
├─────────────────────────────────┤
│  ♡  Избранное              →   │
│  💬  Отзывы                 →   │
│  📦  Мои заказы             →   │
│  💰  Депозиты               →   │
│  🎁  Бонусы                 →   │
│  ➕  Пополнить счёт         →   │
│  🎫  Сертификат             →   │
├─────────────────────────────────┤
│  📄  Политика конфиденциальности│
│  📄  Пользовательское соглашение│
└─────────────────────────────────┘
```

---

## ФУНКЦИОНАЛЬНЫЕ ТРЕБОВАНИЯ

### 1. Telegram Mini App интеграция
```javascript
// Инициализация в Svelte
import { onMount } from 'svelte';

onMount(() => {
  if (window.Telegram?.WebApp) {
    const tg = window.Telegram.WebApp;
    tg.ready();
    tg.expand();
    
    // Получить данные пользователя
    const user = tg.initDataUnsafe?.user;
    if (user) {
      // Отправить на бэкенд для авторизации
      fetch('/api/auth/telegram', {
        method: 'POST',
        body: JSON.stringify({
          telegram_id: user.id,
          username: user.username,
          first_name: user.first_name
        })
      });
    }
    
    // Кнопка "Назад"
    tg.BackButton.onClick(() => {
      // Навигация назад
    });
  }
});
```

### 2. PWA для мобильного сайта
```javascript
// vite.config.js
import { VitePWA } from 'vite-plugin-pwa';

export default {
  plugins: [
    VitePWA({
      registerType: 'autoUpdate',
      manifest: {
        name: 'CODE:BLACK Bar',
        short_name: 'CODE:BLACK',
        theme_color: '#1a1a1a',
        background_color: '#1a1a1a',
        display: 'standalone',
        icons: [...]
      },
      workbox: {
        // Кешировать товары, картинки
        runtimeCaching: [...]
      }
    })
  ]
};
```

### 3. Логика остатков
- Если `product.stock = 0` → карточка серая + текст "Нет в наличии"
- Кнопка "В корзину" неактивна
- При добавлении в корзину проверка: `if stock < quantity → error`

### 4. Логика промокодов
```ruby
# app/services/promo_code_service.rb
class PromoCodeService
  def apply(code, user_id, order_total)
    promo = PromoCode.active.find_by(code: code.upcase)
    raise "Промокод не найден" unless promo
    
    # Проверка: уже использован этим юзером?
    if PromoCodeUsage.exists?(promo_code: promo, user_id: user_id)
      raise "Промокод уже использован"
    end
    
    # Проверка: исчерпан лимит?
    if promo.usage_limit && promo.usage_count >= promo.usage_limit
      raise "Промокод исчерпан"
    end
    
    # Расчет скидки
    discount = case promo.discount_type
    when 'percent'
      order_total * promo.discount_value / 100
    when 'fixed'
      promo.discount_value
    end
    
    { promo_code: promo, discount: discount }
  end
end
```

### 5. Интеграция ЮКасса (без реализации, только схема)
```ruby
# app/controllers/api/payments_controller.rb
class Api::PaymentsController < ApplicationController
  def create
    order = Order.find(params[:order_id])
    
    # Создать платеж в ЮКассе
    payment = YooKassa.create_payment(
      amount: order.total,
      order_id: order.id,
      receipt: {
        items: order.order_items.map { |item| ... }
      }
    )
    
    render json: { 
      payment_url: payment.confirmation.confirmation_url 
    }
  end
  
  def webhook
    # Обработка webhook от ЮКассы
    # if event == 'payment.succeeded'
    #   order.update(status: 'paid')
    # end
  end
end
```

---

## AVO ADMIN КОНФИГУРАЦИЯ

### Быстрый старт Avo:
```ruby
# Gemfile
gem 'avo'
gem 'avo-advanced' # для расширенных фич (опционально)

# config/routes.rb
authenticate :user, ->(user) { user.admin? } do
  mount Avo::Engine, at: '/admin'
end

# app/avo/resources/product_resource.rb
class ProductResource < Avo::BaseResource
  self.title = :name
  self.includes = [:category]
  
  field :id, as: :id
  field :name, as: :text, required: true
  field :description, as: :textarea
  field :price, as: :number, required: true
  field :stock, as: :number, help: "0 = нет в наличии"
  field :active, as: :boolean
  field :image_url, as: :text
  field :category, as: :belongs_to
  
  field :modifier_groups, as: :has_many
end

# app/avo/resources/category_resource.rb
class CategoryResource < Avo::BaseResource
  self.title = :name
  
  field :id, as: :id
  field :name, as: :text, required: true
  field :position, as: :number
  field :active, as: :boolean
  field :products, as: :has_many
end

# app/avo/resources/modifier_group_resource.rb
class ModifierGroupResource < Avo::BaseResource
  self.title = :name
  
  field :id, as: :id
  field :product, as: :belongs_to
  field :name, as: :text, required: true
  field :modifier_type, as: :select, 
        enum: { radio: 'Один выбор', checkbox: 'Несколько' }
  field :position, as: :number
  field :modifiers, as: :has_many
end

# app/avo/resources/modifier_resource.rb
class ModifierResource < Avo::BaseResource
  self.title = :name
  
  field :id, as: :id
  field :modifier_group, as: :belongs_to
  field :name, as: :text, required: true
  field :price_change, as: :number, help: "0 если бесплатно"
  field :position, as: :number
end

# app/avo/resources/order_resource.rb
class OrderResource < Avo::BaseResource
  self.title = :id
  
  field :id, as: :id
  field :user, as: :belongs_to
  field :total, as: :number
  field :status, as: :badge, enum: {
    pending: 'warning',
    paid: 'success',
    preparing: 'info',
    ready: 'success',
    completed: 'neutral',
    cancelled: 'danger'
  }
  field :payment_method, as: :text
  field :created_at, as: :date_time
  field :order_items, as: :has_many
end

# app/avo/resources/promo_code_resource.rb
class PromoCodeResource < Avo::BaseResource
  self.title = :code
  
  field :id, as: :id
  field :code, as: :text, required: true
  field :discount_type, as: :select, 
        enum: { percent: 'Процент', fixed: 'Фикс. сумма' }
  field :discount_value, as: :number
  field :usage_limit, as: :number, help: "null = безлимит"
  field :usage_count, as: :number, readonly: true
  field :active, as: :boolean
  field :expires_at, as: :date_time
end
```

**Результат:** Админ заходит на `/admin` и видит готовый интерфейс с таблицами, формами, поиском, фильтрами.

---

## API ENDPOINTS (для Svelte)

```
GET  /api/categories          # Список категорий с товарами
GET  /api/products            # Все товары
GET  /api/products/:id        # Товар с модификаторами
POST /api/cart/add            # Добавить в корзину (session)
GET  /api/cart                # Получить корзину
POST /api/orders              # Создать заказ
POST /api/promo_codes/apply   # Применить промокод
POST /api/payments/create     # Создать платеж
POST /api/auth/telegram       # Авторизация через TG
GET  /api/user/profile        # Профиль юзера
```

---

## ПРОЦЕСС РАЗРАБОТКИ

### Роли агентов (5 агентов):

**1. Backend Agent** (Rails API, модели, миграции)
- Создание БД схемы
- Rails models
- API controllers
- Бизнес-логика (промокоды, заказы)

**2. Frontend Agent** (Svelte UI)
- Компоненты Svelte
- Stores (корзина, юзер)
- Роутинг
- UI/UX по макетам

**3. Admin Agent** (Avo конфигурация)
- Настройка Avo resources
- Кастомизация админки
- Права доступа

**4. Integration Agent** (TG Mini App, PWA, платежи)
- Telegram SDK интеграция
- PWA манифест
- Service Worker
- ЮКасса API (заглушка)

**5. DevOps Agent** (Deploy, окружение)
- Настройка Fly.io / Render
- CI/CD
- Переменные окружения
- Мониторинг

### Этапы разработки:

**Phase 1: Setup (2-3 часа)**
- Rails проект + Vite + Svelte
- PostgreSQL подключение
- Миграции БД
- Seeds с тестовыми данными

**Phase 2: Backend (4-6 часов)**
- Models + validations
- API controllers
- Логика корзины (session)
- Логика промокодов

**Phase 3: Frontend Core (6-8 часов)**
- Layout + роутинг
- Каталог товаров
- Карточка товара
- Корзина

**Phase 4: Checkout + Оплата (4-6 часов)**
- Форма чекаута
- Создание заказа
- Заглушка оплаты (редирект на mock URL)

**Phase 5: Профиль + Доп функции (3-4 часа)**
- Избранное
- История заказов
- Баланс/бонусы

**Phase 6: Admin (2-3 часа)**
- Avo resources
- Тестирование CRUD
- Загрузка картинок

**Phase 7: TG + PWA (3-4 часа)**
- Telegram SDK
- PWA манифест
- Service Worker

**Phase 8: Deploy (2-3 часа)**
- Fly.io / Render конфиг
- Environment variables
- Production build

**ИТОГО: 26-37 часов чистой работы**

---

## ВАЖНЫЕ ЗАМЕЧАНИЯ

### Для успешной работы AI агентов:

1. **НЕ УХОДИТЬ В БОК** - следовать только этому ТЗ
2. **НЕ ДОБАВЛЯТЬ "УЛУЧШЕНИЯ"** - делать строго по требованиям
3. **СПРАШИВАТЬ ПЕРЕД БОЛЬШИМИ ИЗМЕНЕНИЯМИ**
4. **ТЕСТИРОВАТЬ ПОСЛЕ КАЖДОГО ЭТАПА**
5. **КОММИТИТЬ ЧАСТО** - маленькие коммиты лучше больших

### Приоритеты:
1. ✅ РАБОТОСПОСОБНОСТЬ (главное - чтобы работало)
2. ✅ СТАБИЛЬНОСТЬ (без багов)
3. ✅ СКОРОСТЬ ЗАГРУЗКИ (Svelte bundle < 100KB)
4. ✅ ПРОСТОТА АДМИНКИ (админы не техники)
5. ⚠️ Красота UI (хорошо, но не критично)

### Что можно пропустить для MVP:
- ❌ Реальная интеграция ЮКассы (заглушка ОК)
- ❌ Email уведомления
- ❌ SMS коды
- ❌ Отзывы/рейтинги
- ❌ История изменений заказа
- ❌ Чат с поддержкой

### Что ОБЯЗАТЕЛЬНО:
- ✅ Каталог + карточки товаров
- ✅ Корзина с модификаторами
- ✅ Промокоды (с проверкой на повтор)
- ✅ Создание заказа
- ✅ Avo админка (CRUD товаров/категорий)
- ✅ Telegram авторизация (telegram_id)
- ✅ PWA манифест
- ✅ Работает локально на мобилке

---

## ТЕСТИРОВАНИЕ

### Локальный запуск:
```bash
# 1. Setup
bundle install
yarn install
rails db:create db:migrate db:seed

# 2. Запуск
bin/dev  # Foreman запускает Rails + Vite одновременно

# 3. Открыть
http://localhost:3000         # Основной сайт
http://localhost:3000/admin   # Avo админка
```

### Тестирование на телефоне:
```bash
# Узнать локальный IP
ifconfig | grep "inet "

# Запустить с bind на 0.0.0.0
rails s -b 0.0.0.0

# Открыть на телефоне
http://192.168.x.x:3000
```

### Telegram Mini App тестирование:
1. Создать бота в @BotFather
2. Получить токен
3. Настроить Web App URL через @BotFather
4. Использовать ngrok для туннеля:
   ```bash
   ngrok http 3000
   # Получить https:// URL
   # Указать в настройках бота
   ```

---

## ГОТОВО К СТАРТУ

**Следующие шаги:**
1. Backend Agent: создать миграции + models
2. Backend Agent: seeds.rb с 9 товарами
3. Frontend Agent: базовый layout + роутинг
4. Frontend Agent: страница каталога
5. ... (продолжать по фазам)

**ВАЖНО:** Читай `/docs/*.md` для деталей по каждому модулю.

---

## КОНТАКТЫ И ВОПРОСЫ

Если что-то неясно или нужно уточнение - пиши СРАЗУ, не импровизируй.

Удачи! 🚀
