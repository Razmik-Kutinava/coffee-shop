# Bar Shop (CODE:BLACK)

Интернет-магазин кофе для бара **CODE:BLACK** (Самара): Rails 8 API + Svelte (Vite) + Avo Admin + PostgreSQL.

## Требования

- **Ruby 3.2.3–3.4.x** (в `Gemfile` задан диапазон). Один и тот же Ruby должен выполнять `bundle install` и `bundle exec` (см. ниже про `./bin/dev`)
- Node.js 18+ (для Vite/npm)
- PostgreSQL 14+

**WSL / mise + rbenv:** не включайте оба в одном шелле для этого проекта — смешение даёт Ruby из **mise** и Bundler из **rbenv** (ошибки «can't find bundler», «Could not find rails»). `./bin/dev` активирует **только один** менеджер: сначала **mise** (если есть `~/.local/bin/mise` или `mise` в PATH), иначе rbenv, иначе asdf; запуск идёт через **`ruby -S bundle`**. После смены Ruby: `bundle install` или `rm -rf vendor/bundle && bundle install`.

## Быстрый старт (Windows PowerShell)

```powershell
bundle install
npm install
copy .env.example .env
# Укажите PGPASSWORD в .env (пароль пользователя postgres в PostgreSQL)
rails db:create db:migrate db:seed
bin\dev
```

## Быстрый старт (WSL / Linux / macOS)

Гемы ставятся в **`vendor/bundle`** (уже задано в `.bundle/config`), без `sudo`:

```bash
cd /mnt/c/Tools/workarea/coffee-shop   # или ваш путь
bundle install
npm install
cp .env.example .env
# Укажите PGPASSWORD — пароль пользователя postgres в PostgreSQL (см. ниже)
rails db:create db:migrate db:seed
./bin/dev
```

**PostgreSQL в WSL:** запустите сервис (`sudo service postgresql start`), задайте пароль роли `postgres`, если его ещё нет: `sudo -u postgres psql -c "ALTER USER postgres PASSWORD 'ваш_пароль';"` — тот же пароль впишите в `.env` как `PGPASSWORD=...`.

**Если в WSL появляется** `Could not find rails-... in locally installed gems` **сразу после успешного** `bundle install`: проверьте **`ruby -v`** — она должна совпадать с **`.ruby-version`**. Иначе Bundler ищет гемы в другом подкаталоге `vendor/bundle/ruby/…`. Выровняйте Ruby (rbenv/local) и снова `bundle install`.

**Если** `Could not find pg-...-aarch64-linux` **или** `missing extensions`: гемы не собраны под вашу ОС. Выполните `bundle install`; при необходимости `rm -rf vendor/bundle && bundle install` в той же среде, откуда запускаете приложение.

Не используйте **`bin\dev`** в bash — обратный слэш даёт ошибку вроде `bindev: command not found`. Нужно **`./bin/dev`** или **`bash bin/dev`**.

Запуск только Rails: `bundle exec rails s -p 3000`  
Запуск только Vite: `bundle exec vite dev`

Откройте: [http://localhost:3000](http://localhost:3000) — витрина SPA, [http://localhost:3000/admin](http://localhost:3000/admin) — Avo.

## Фронтенд (Svelte)

**Rails здесь — обвязка:** отдаёт страницу входа в SPA и проксирует dev-сервер Vite (`vite-plugin-ruby`). Код интерфейса — в **`app/frontend/`** (Svelte 5, маршрутизация `svelte-spa-router`).

- Полный дев (API + сессии + HMR): **`./bin/dev`** — открывайте сайт с **порта 3000** (не 3036 напрямую, если нужны запросы к Rails).
- Только Vite (быстрее перезапуск, но без бэкенда на 3000): `bundle exec vite dev` или **`npm run vite:dev`** (порт по умолчанию **3036**, см. `config/vite.json`).
- Сборка ассетов для продакшена: **`npm run vite:build`**.

## Документация

Файлы ТЗ и спецификаций лежат в каталоге [`docs/`](docs/).

## Переменные БД

Обязательно скопируйте `cp .env.example .env` и задайте **`PGPASSWORD`** (пароль роли PostgreSQL). Подключение по `127.0.0.1` без пароля чаще всего даёт `fe_sendauth: no password supplied`.

- `PGHOST=127.0.0.1`, `PGUSER=postgres`, `PGPASSWORD=...`
- либо одна строка `DATABASE_URL=postgres://user:pass@127.0.0.1:5432/coffee_shop_development`

В WSL: `sudo service postgresql start` или контейнер Docker с тем же хостом/портом.

## Тестовые данные

После `db:seed`: 2 категории, 9 товаров, промокод `CODEBLACK2025` (10%).

## Стек

- Rails 8, Solid Queue/Cache/Cable
- Vite + Svelte 5 + Tailwind CSS 4
- Avo 3 (community)
- PostgreSQL
