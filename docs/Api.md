# API - Endpoints документация

## BASE URL

**Development:** `http://localhost:3000/api`
**Production:** `https://yourapp.fly.dev/api`

Все endpoints возвращают JSON.

---

## AUTHENTICATION

Авторизация через Telegram WebApp.

```javascript
// Frontend отправляет initData
const initData = window.Telegram.WebApp.initData;

fetch('/api/auth/telegram', {
  method: 'POST',
  headers: { 'Content-Type': 'application/json' },
  body: JSON.stringify({ initData })
});
```

**Backend валидирует** и создает/находит пользователя.

---

## ENDPOINTS

### 1. GET /api/categories

Получить все категории с товарами.

**Response:**
```json
[
  {
    "id": 1,
    "name": "Фильтр-кофе",
    "position": 1,
    "products": [
      {
        "id": 1,
        "name": "Фильтр-кофе Гватемала",
        "price": 295,
        "image_url": "...",
        "stock": 26
      }
    ]
  }
]
```

---

### 2. GET /api/products

Получить все товары.

**Query params:**
- `category_id` - фильтр по категории
- `in_stock` - только в наличии (true/false)

**Response:**
```json
[
  {
    "id": 1,
    "name": "Фильтр-кофе Гватемала",
    "price": 295,
    "stock": 26,
    "category": { "id": 1, "name": "Фильтр-кофе" }
  }
]
```

---

### 3. GET /api/products/:id

Получить товар с модификаторами.

**Response:**
```json
{
  "id": 1,
  "name": "Фильтр-кофе Гватемала",
  "description": "...",
  "price": 295,
  "stock": 26,
  "modifier_groups": [
    {
      "id": 1,
      "name": "Температура",
      "modifier_type": "radio",
      "modifiers": [
        { "id": 1, "name": "Горячий", "price_change": 0 },
        { "id": 2, "name": "Со льдом", "price_change": 0 }
      ]
    }
  ]
}
```

---

### 4. POST /api/cart/add

Добавить товар в корзину (session).

**Request:**
```json
{
  "product_id": 1,
  "quantity": 1,
  "selected_modifiers": [
    { "id": 2, "name": "Со льдом", "price": 0 },
    { "id": 5, "name": "Сливки", "price": 30 }
  ]
}
```

**Response:**
```json
{
  "cart": [...],
  "total": 325
}
```

---

### 5. GET /api/cart

Получить корзину.

**Response:**
```json
{
  "items": [
    {
      "product_id": 1,
      "product_name": "Фильтр-кофе Гватемала",
      "quantity": 1,
      "price": 295,
      "selected_modifiers": [...],
      "total": 325
    }
  ],
  "total": 325
}
```

---

### 6. POST /api/orders

Создать заказ.

**Request:**
```json
{
  "name": "Иван",
  "phone": "+79991234567",
  "comment": "Без сахара",
  "is_car_pickup": true,
  "car_number": "А123БВ",
  "promo_code": "CODEBLACK2025"
}
```

**Response:**
```json
{
  "order_id": 42,
  "total": 585,
  "discount": 58.5,
  "status": "pending"
}
```

---

### 7. POST /api/promo_codes/apply

Применить промокод.

**Request:**
```json
{
  "code": "CODEBLACK2025",
  "order_total": 650
}
```

**Response:**
```json
{
  "valid": true,
  "discount": 65,
  "final_total": 585
}
```

**Error (уже использован):**
```json
{
  "error": "Промокод уже использован"
}
```

---

## ERRORS

Стандартный формат ошибок:

```json
{
  "error": "Product not found",
  "status": 404
}
```

**Коды:**
- 400 - Bad Request
- 401 - Unauthorized
- 404 - Not Found
- 422 - Unprocessable Entity
- 500 - Internal Server Error