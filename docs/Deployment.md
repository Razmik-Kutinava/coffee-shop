# DEPLOYMENT - Деплой на Fly.io / Render

## FLY.IO (РЕКОМЕНДУЕТСЯ)

### Установка Fly CLI

```bash
# macOS
brew install flyctl

# Linux
curl -L https://fly.io/install.sh | sh

# Авторизация
fly auth login
```

### Инициализация проекта

```bash
cd bar-shop
fly launch

# Ответить на вопросы:
# App name: bar-shop
# Region: Frankfurt (ближайший к РФ)
# PostgreSQL: Yes
# Redis: No (пока не нужен)
```

### Конфигурация

```toml
# fly.toml
app = "bar-shop"
primary_region = "fra"

[build]

[http_service]
  internal_port = 3000
  force_https = true
  auto_stop_machines = true
  auto_start_machines = true
  min_machines_running = 1

[[vm]]
  memory = '1gb'
  cpu_kind = 'shared'
  cpus = 1

[env]
  RAILS_ENV = "production"
  RAILS_LOG_TO_STDOUT = "true"
  RAILS_SERVE_STATIC_FILES = "true"
```

### Environment Variables

```bash
# Secrets
fly secrets set RAILS_MASTER_KEY=$(cat config/master.key)
fly secrets set DATABASE_URL=postgres://...

# Telegram Bot Token
fly secrets set TELEGRAM_BOT_TOKEN=your_token

# ЮКасса (когда настроишь)
fly secrets set YOOKASSA_SHOP_ID=...
fly secrets set YOOKASSA_SECRET_KEY=...
```

### Deploy

```bash
# Первый deploy
fly deploy

# Миграции
fly ssh console -C "rails db:migrate"

# Seeds (только первый раз!)
fly ssh console -C "rails db:seed"

# Логи
fly logs

# SSH в контейнер
fly ssh console
```

### Database

```bash
# Backup
fly postgres backup create -a bar-shop-db

# Restore
fly postgres backup restore -a bar-shop-db

# Console
fly postgres connect -a bar-shop-db
```

---

## RENDER (АЛЬТЕРНАТИВА)

### Web Service

1. Создать новый Web Service
2. Подключить GitHub репозиторий
3. Настроить:
   - **Build Command:** `bundle install && yarn install && rails assets:precompile`
   - **Start Command:** `bundle exec rails s -p $PORT -b 0.0.0.0`
   - **Environment:** Production

### Database

1. Создать PostgreSQL instance
2. Скопировать внутренний DATABASE_URL
3. Добавить в Environment Variables

### Environment Variables

```
RAILS_ENV=production
RAILS_MASTER_KEY=your_master_key
DATABASE_URL=internal_postgres_url
RAILS_LOG_TO_STDOUT=true
RAILS_SERVE_STATIC_FILES=true
```

### Auto-Deploy

Render автоматически деплоит при push в main.

```bash
git push origin main
# Render автоматом запустит deploy
```

---

## PRODUCTION CHECKLIST

### Перед первым deploy:

- [ ] `RAILS_ENV=production rails assets:precompile` работает
- [ ] `rails db:migrate` прошли
- [ ] `rails db:seed` (опционально)
- [ ] Environment variables настроены
- [ ] SSL сертификат (Fly.io/Render делают автоматом)
- [ ] Домен настроен (опционально)

### После deploy:

- [ ] Сайт открывается
- [ ] API endpoints работают
- [ ] Админка `/admin` доступна
- [ ] TG Mini App работает (если настроен)
- [ ] Создать тестовый заказ
- [ ] Проверить промокоды

---

## МОНИТОРИНГ

### Fly.io

```bash
# Метрики
fly dashboard

# Логи реального времени
fly logs

# Status
fly status
```

### Render

- Dashboard: https://dashboard.render.com
- Логи в реальном времени в UI

---

## ROLLBACK

### Fly.io

```bash
# Список релизов
fly releases

# Откатить к предыдущему
fly releases rollback
```

### Render

- В dashboard выбрать предыдущий deploy
- Нажать "Rollback"

---

## CI/CD (ОПЦИОНАЛЬНО)

### GitHub Actions

```yaml
# .github/workflows/deploy.yml
name: Deploy
on:
  push:
    branches: [main]

jobs:
  deploy:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - name: Deploy to Fly
        uses: superfly/flyctl-actions@master
        with:
          args: "deploy"
        env:
          FLY_API_TOKEN: ${{ secrets.FLY_API_TOKEN }}
```

---

Готово! Деплой настроен.