# INTEGRATIONS - Telegram Mini App + PWA + ЮКасса

## TELEGRAM MINI APP

### SDK Integration

```javascript
// app/frontend/lib/telegram.js
export function initTelegram() {
  if (!window.Telegram?.WebApp) {
    console.warn('Not running in Telegram');
    return null;
  }
  
  const tg = window.Telegram.WebApp;
  tg.ready();
  tg.expand();
  tg.enableClosingConfirmation();
  
  return {
    tg,
    user: tg.initDataUnsafe?.user,
    isExpanded: tg.isExpanded,
    colorScheme: tg.colorScheme, // 'light' | 'dark'
    
    // Main Button
    showMainButton: (text, onClick) => {
      tg.MainButton.text = text;
      tg.MainButton.show();
      tg.MainButton.onClick(onClick);
    },
    hideMainButton: () => tg.MainButton.hide(),
    
    // Back Button
    showBackButton: (onClick) => {
      tg.BackButton.show();
      tg.BackButton.onClick(onClick);
    },
    hideBackButton: () => tg.BackButton.hide(),
    
    // Haptic Feedback
    haptic: (type = 'medium') => {
      tg.HapticFeedback.impactOccurred(type);
    },
    
    // Close
    close: () => tg.close()
  };
}
```

### Usage in Svelte

```svelte
<script>
  import { onMount } from 'svelte';
  import { initTelegram } from '$lib/telegram';
  
  let telegram;
  
  onMount(() => {
    telegram = initTelegram();
    
    if (telegram) {
      // Авторизация
      const { user } = telegram;
      if (user) {
        authenticateUser(user);
      }
      
      // Настройка кнопок
      telegram.showBackButton(() => {
        window.history.back();
      });
    }
  });
  
  async function authenticateUser(user) {
    const res = await fetch('/api/auth/telegram', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        telegram_id: user.id,
        username: user.username,
        first_name: user.first_name
      })
    });
    
    const data = await res.json();
    // Сохранить в store
  }
</script>
```

### Backend Auth

```ruby
# app/controllers/api/auth_controller.rb
class Api::AuthController < ApplicationController
  def telegram
    telegram_id = params[:telegram_id]
    
    user = User.find_or_create_by(telegram_id: telegram_id) do |u|
      u.telegram_username = params[:username]
      u.name = params[:first_name]
    end
    
    session[:user_id] = user.id
    
    render json: { user: user }
  end
end
```

---

## PWA (Progressive Web App)

### Manifest

```json
// public/manifest.json
{
  "name": "CODE:BLACK Bar",
  "short_name": "CODE:BLACK",
  "description": "Заказ кофе онлайн",
  "start_url": "/",
  "display": "standalone",
  "background_color": "#1a1a1a",
  "theme_color": "#1a1a1a",
  "orientation": "portrait",
  "icons": [
    {
      "src": "/icons/icon-192.png",
      "sizes": "192x192",
      "type": "image/png"
    },
    {
      "src": "/icons/icon-512.png",
      "sizes": "512x512",
      "type": "image/png"
    }
  ]
}
```

### Service Worker (базовый)

```javascript
// public/sw.js
const CACHE_NAME = 'bar-shop-v1';
const urlsToCache = [
  '/',
  '/app.css',
  '/app.js',
  '/offline.html'
];

self.addEventListener('install', (event) => {
  event.waitUntil(
    caches.open(CACHE_NAME)
      .then((cache) => cache.addAll(urlsToCache))
  );
});

self.addEventListener('fetch', (event) => {
  event.respondWith(
    caches.match(event.request)
      .then((response) => {
        if (response) return response;
        return fetch(event.request);
      })
      .catch(() => caches.match('/offline.html'))
  );
});
```

### Регистрация SW

```javascript
// app/frontend/entrypoints/app.js
if ('serviceWorker' in navigator) {
  window.addEventListener('load', () => {
    navigator.serviceWorker.register('/sw.js')
      .then(reg => console.log('SW registered', reg))
      .catch(err => console.log('SW error', err));
  });
}
```

---

## ЮКАССА (ЗАГЛУШКА)

**Важно:** Это ЗАГЛУШКА для MVP. Реальная интеграция - отдельная задача.

### Backend Service

```ruby
# app/services/yookassa_service.rb
class YookassaService
  def self.create_payment(order)
    # TODO: реальная интеграция
    # Пока возвращаем mock URL
    {
      payment_url: "https://pay.tbank.ru/mock?amount=#{order.total}",
      payment_id: SecureRandom.hex(16)
    }
  end
  
  def self.verify_payment(payment_id)
    # TODO: проверка статуса
    # Пока всегда успешно
    { status: 'succeeded' }
  end
end
```

### Controller

```ruby
# app/controllers/api/payments_controller.rb
class Api::PaymentsController < ApplicationController
  def create
    order = Order.find(params[:order_id])
    
    payment_data = YookassaService.create_payment(order)
    
    order.update(
      payment_id: payment_data[:payment_id],
      payment_method: 'card'
    )
    
    render json: { payment_url: payment_data[:payment_url] }
  end
  
  def webhook
    # TODO: обработка webhook от ЮКассы
    payment_id = params[:payment_id]
    
    verification = YookassaService.verify_payment(payment_id)
    
    if verification[:status] == 'succeeded'
      order = Order.find_by(payment_id: payment_id)
      order&.mark_as_paid!
    end
    
    head :ok
  end
end
```

---

## TESTING

### TG Mini App в браузере

Для тестирования без Telegram используй mock:

```javascript
// app/frontend/lib/telegram.js
export function initTelegram() {
  if (!window.Telegram?.WebApp) {
    // Mock для разработки
    return {
      tg: null,
      user: { id: 123456, username: 'testuser' },
      showMainButton: (text, onClick) => console.log('MainButton:', text),
      hideMainButton: () => {},
      showBackButton: (onClick) => console.log('BackButton shown'),
      hideBackButton: () => {},
      haptic: () => {},
      close: () => console.log('Close called')
    };
  }
  // ... реальный код
}
```

### Тестирование через ngrok

```bash
ngrok http 3000
# Получить https:// URL
# Настроить в @BotFather как Web App URL
```

---

Готово! Интеграции описаны.