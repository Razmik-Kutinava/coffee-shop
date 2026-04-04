# BAR SHOP - Telegram Mini App / Mobile Web

Интернет-магазин кофе для бара CODE:BLACK (Самара, РФ).

**Демо:** (будет после deploy)

---

## СТЕК

- **Backend:** Rails 8 + PostgreSQL
- **Frontend:** Svelte 4 + Vite
- **Admin:** Avo Admin gem
- **Queue:** Solid Queue
- **Payments:** ЮКасса (заглушка в MVP)
- **Deploy:** Fly.io / Render

---

## БЫСТРЫЙ СТАРТ

### 1. Setup

```bash
# Clone
git clone https://github.com/yourname/bar-shop.git
cd bar-shop

# Install
bundle install
cd app/frontend && npm install && cd ../..

# Database
rails db:create db:migrate db:seed

# Запуск
bin/dev
```

### 2. Открыть

- **Сайт:** http://localhost:3000
- **Админка:** http://localhost:3000/admin
- **API:** http://localhost:3000/api/products

### 3. Тестирование на телефоне

```bash
# Узнать IP
ifconfig | grep "inet "

# Запустить с bind
rails s -b 0.0.0.0

# Открыть на телефоне
http://192.168.x.x:3000
```

---

## ДОКУМЕНТАЦИЯ

Перед началом работы ОБЯЗАТЕЛЬНО прочитай:

1. **[PROMPT.md](/PROMPT.md)** - полное ТЗ проекта
2. **[.cursorrules](/.cursorrules)** - правила для AI агентов
3. **[docs/DEVELOPMENT.md](/docs/DEVELOPMENT.md)** - процесс разработки

### Для каждого агента:

- **BACKEND_AGENT:** `/docs/DATABASE.md`, `/docs/API.md`
- **FRONTEND_AGENT:** `/docs/FRONTEND.md`
- **ADMIN_AGENT:** `/docs/ADMIN.md`
- **INTEGRATION_AGENT:** `/docs/INTEGRATIONS.md`
- **DEVOPS_AGENT:** `/docs/DEPLOYMENT.md`

---

## СТРУКТУРА ПРОЕКТА

```
bar-shop/
├── app/
│   ├── models/              # Rails модели
│   ├── controllers/
│   │   ├── api/            # JSON API
│   │   └── application_controller.rb
│   ├── avo/                # Avo Admin конфиги
│   └── frontend/           # Svelte приложение
│       ├── entrypoints/
│       ├── components/
│       ├── routes/
│       └── stores/
├── db/
│   ├── migrate/           # Миграции
│   └── seeds.rb           # Тестовые данные
├── docs/                  # Документация
│   ├── DEVELOPMENT.md
│   ├── DATABASE.md
│   ├── API.md
│   ├── FRONTEND.md
│   ├── ADMIN.md
│   ├── INTEGRATIONS.md
│   └── DEPLOYMENT.md
├── .cursorrules           # AI агенты правила
├── PROMPT.md              # Полное ТЗ
└── README.md              # Этот файл
```

---

## ФИЧИ

### MVP (реализовано):
- ✅ Каталог товаров с категориями
- ✅ Карточка товара с модификаторами
- ✅ Корзина с расчетом цены
- ✅ Промокоды (1 раз на пользователя)
- ✅ Создание заказа
- ✅ Avo админка (CRUD)
- ✅ Telegram авторизация
- ✅ PWA манифест
- ✅ Dark theme
- ✅ Мобильная верстка

### Будущие фичи:
- ⏳ Реальная интеграция ЮКассы
- ⏳ История заказов
- ⏳ Баланс/бонусы
- ⏳ Push уведомления
- ⏳ Отзывы

---

## КОМАНДЫ

### Development

```bash
# Запуск
bin/dev              # Rails + Vite одновременно

# Только Rails
rails s

# Только Vite
cd app/frontend && npm run dev

# Console
rails c

# Миграции
rails db:migrate
rails db:rollback

# Seeds
rails db:seed
rails db:reset       # drop + create + migrate + seed
```

### Testing

```bash
# Rails tests (если есть)
rails test

# Frontend tests (если есть)
cd app/frontend && npm test

# Lint
rubocop              # Ruby
cd app/frontend && npm run lint  # JS
```

### Deploy

```bash
# Fly.io
fly deploy

# Render
git push origin main  # Auto-deploy
```

---

## API ENDPOINTS

```
GET  /api/categories          # Категории с товарами
GET  /api/products            # Все товары
GET  /api/products/:id        # Товар с модификаторами
POST /api/cart/add            # Добавить в корзину
GET  /api/cart                # Получить корзину
POST /api/orders              # Создать заказ
POST /api/promo_codes/apply   # Применить промокод
POST /api/auth/telegram       # Авторизация через TG
```

---

## TROUBLESHOOTING

### БД не создается
```bash
# Проверить PostgreSQL
pg_isready

# Создать вручную
createdb bar_shop_development
```

### Vite не запускается
```bash
cd app/frontend
rm -rf node_modules package-lock.json
npm install
```

### Assets не компилируются
```bash
RAILS_ENV=production rails assets:precompile
```

### Миграции не применяются
```bash
rails db:migrate:status
rails db:migrate RAILS_ENV=development
```

---

## CONTRIBUTING

1. Прочитай `/PROMPT.md` и `/.cursorrules`
2. Определи свою роль агента
3. Читай свою документацию
4. Делай маленькими шагами
5. Тестируй после каждого изменения
6. Коммить часто

---

## LICENSE

MIT

---

## КОНТАКТЫ

**Проект:** Bar Shop для CODE:BLACK  
**Локация:** Самара, РФ  
**Telegram:** @codeblack_bar

---

**Удачи!** 🚀