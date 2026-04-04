# DATABASE - Схема базы данных Bar Shop

## ОБЗОР

PostgreSQL база данных с 9 основными таблицами.

**Основные сущности:**
- Users (пользователи через Telegram)
- Categories (категории товаров)
- Products (товары)
- ModifierGroups + Modifiers (модификаторы товаров)
- Orders + OrderItems (заказы)
- PromoCodes + PromoCodeUsages (промокоды)

---

## ТАБЛИЦЫ

### 1. users

Пользователи, авторизованные через Telegram.

```ruby
create_table :users do |t|
  t.bigint :telegram_id, null: false, index: { unique: true }
  t.string :telegram_username
  t.string :name
  t.string :phone
  t.decimal :balance, precision: 10, scale: 2, default: 0
  t.integer :points, default: 0
  t.decimal :discount_percent, precision: 5, scale: 2, default: 0
  
  t.timestamps
end

add_index :users, :telegram_id, unique: true
```

**Поля:**
- `telegram_id` - уникальный ID из Telegram (используется как primary key для авторизации)
- `telegram_username` - username в Telegram (@username)
- `name` - имя пользователя
- `phone` - телефон (опционально)
- `balance` - внутренний баланс для оплаты (₽)
- `points` - бонусные баллы
- `discount_percent` - персональная скидка (%)

**Связи:**
- `has_many :orders`
- `has_many :promo_code_usages`

**Validations:**
```ruby
class User < ApplicationRecord
  validates :telegram_id, presence: true, uniqueness: true
  validates :balance, numericality: { greater_than_or_equal_to: 0 }
  validates :points, numericality: { greater_than_or_equal_to: 0 }
  validates :discount_percent, numericality: { 
    greater_than_or_equal_to: 0, 
    less_than_or_equal_to: 100 
  }
  
  has_many :orders, dependent: :destroy
  has_many :promo_code_usages, dependent: :destroy
end
```

---

### 2. categories

Категории товаров ("Фильтр-кофе", "Холодные").

```ruby
create_table :categories do |t|
  t.string :name, null: false
  t.integer :position, default: 0
  t.boolean :active, default: true
  
  t.timestamps
end

add_index :categories, :position
```

**Поля:**
- `name` - название категории
- `position` - порядок отображения (меньше = выше)
- `active` - активна ли категория

**Связи:**
- `has_many :products`

**Validations:**
```ruby
class Category < ApplicationRecord
  validates :name, presence: true
  
  has_many :products, dependent: :destroy
  
  scope :active, -> { where(active: true) }
  scope :ordered, -> { order(:position) }
end
```

---

### 3. products

Товары (кофе, напитки).

```ruby
create_table :products do |t|
  t.references :category, null: false, foreign_key: true
  t.string :name, null: false
  t.text :description
  t.decimal :price, precision: 10, scale: 2, null: false
  t.string :image_url
  t.integer :stock, default: 0
  t.boolean :active, default: true
  t.jsonb :nutrition_info  # {"proteins": 0.04, "fats": 0, "carbs": 0.06}
  t.text :allergens
  t.text :ingredients
  t.integer :volume_ml
  
  t.timestamps
end

add_index :products, :category_id
add_index :products, :active
add_index :products, :stock
```

**Поля:**
- `name` - название товара
- `description` - полное описание
- `price` - базовая цена (без модификаторов)
- `image_url` - URL картинки
- `stock` - количество в наличии (0 = нет в наличии)
- `active` - активен ли товар
- `nutrition_info` - БЖУ в JSON формате
- `allergens` - список аллергенов
- `ingredients` - состав
- `volume_ml` - объем в мл

**Связи:**
- `belongs_to :category`
- `has_many :modifier_groups`
- `has_many :order_items`

**Validations:**
```ruby
class Product < ApplicationRecord
  belongs_to :category
  has_many :modifier_groups, dependent: :destroy
  has_many :order_items, dependent: :restrict_with_error
  
  validates :name, presence: true
  validates :price, presence: true, numericality: { greater_than: 0 }
  validates :stock, numericality: { greater_than_or_equal_to: 0 }
  
  scope :active, -> { where(active: true) }
  scope :in_stock, -> { where('stock > ?', 0) }
  scope :by_category, ->(category_id) { where(category_id: category_id) }
  
  def available?
    active && stock > 0
  end
end
```

---

### 4. modifier_groups

Группы модификаторов ("Температура", "Вкус", "Сладость").

```ruby
create_table :modifier_groups do |t|
  t.references :product, null: false, foreign_key: true
  t.string :name, null: false
  t.string :modifier_type, null: false  # 'radio' или 'checkbox'
  t.integer :position, default: 0
  
  t.timestamps
end

add_index :modifier_groups, :product_id
add_index :modifier_groups, :position
```

**Поля:**
- `name` - название группы ("Температура")
- `modifier_type` - тип выбора:
  * `radio` - выбрать ОДИН (температура, вкус, сладость)
  * `checkbox` - выбрать НЕСКОЛЬКО (текстура, получение)
- `position` - порядок отображения

**Связи:**
- `belongs_to :product`
- `has_many :modifiers`

**Validations:**
```ruby
class ModifierGroup < ApplicationRecord
  belongs_to :product
  has_many :modifiers, dependent: :destroy
  
  validates :name, presence: true
  validates :modifier_type, inclusion: { in: %w[radio checkbox] }
  
  scope :ordered, -> { order(:position) }
end
```

---

### 5. modifiers

Конкретные модификаторы ("Горячий", "Со льдом", "Сливки").

```ruby
create_table :modifiers do |t|
  t.references :modifier_group, null: false, foreign_key: true
  t.string :name, null: false
  t.decimal :price_change, precision: 10, scale: 2, default: 0
  t.integer :position, default: 0
  
  t.timestamps
end

add_index :modifiers, :modifier_group_id
add_index :modifiers, :position
```

**Поля:**
- `name` - название модификатора
- `price_change` - изменение цены (0₽, +30₽, +50₽)
- `position` - порядок отображения

**Связи:**
- `belongs_to :modifier_group`

**Validations:**
```ruby
class Modifier < ApplicationRecord
  belongs_to :modifier_group
  
  validates :name, presence: true
  validates :price_change, numericality: true
  
  scope :ordered, -> { order(:position) }
  
  def free?
    price_change.zero?
  end
end
```

---

### 6. orders

Заказы.

```ruby
create_table :orders do |t|
  t.references :user, null: false, foreign_key: true
  t.decimal :total, precision: 10, scale: 2, null: false
  t.string :status, default: 'pending'
  t.string :payment_method
  t.string :payment_id
  t.string :pickup_time
  t.boolean :is_car_pickup, default: false
  t.string :car_number
  t.text :comment
  t.references :promo_code, foreign_key: true
  t.decimal :discount_amount, precision: 10, scale: 2, default: 0
  
  t.timestamps
end

add_index :orders, :user_id
add_index :orders, :status
add_index :orders, :created_at
```

**Поля:**
- `total` - итоговая сумма
- `status` - статус заказа:
  * `pending` - создан, ждет оплаты
  * `paid` - оплачен
  * `preparing` - готовится
  * `ready` - готов к выдаче
  * `completed` - выдан
  * `cancelled` - отменен
- `payment_method` - способ оплаты (`balance`, `card`)
- `payment_id` - ID платежа в ЮКассе
- `pickup_time` - время готовности ("Готовим 5-7 мин")
- `is_car_pickup` - выдача в машину
- `car_number` - номер машины (если is_car_pickup)
- `comment` - комментарий клиента
- `discount_amount` - сумма скидки

**Связи:**
- `belongs_to :user`
- `belongs_to :promo_code, optional: true`
- `has_many :order_items`

**Validations:**
```ruby
class Order < ApplicationRecord
  belongs_to :user
  belongs_to :promo_code, optional: true
  has_many :order_items, dependent: :destroy
  
  validates :total, presence: true, numericality: { greater_than: 0 }
  validates :status, inclusion: { 
    in: %w[pending paid preparing ready completed cancelled] 
  }
  
  scope :recent, -> { order(created_at: :desc) }
  scope :by_status, ->(status) { where(status: status) }
  scope :paid, -> { where(status: ['paid', 'preparing', 'ready', 'completed']) }
  
  def mark_as_paid!
    update!(status: 'paid')
  end
  
  def cancel!
    update!(status: 'cancelled')
  end
end
```

---

### 7. order_items

Позиции в заказе (связь Order <-> Product).

```ruby
create_table :order_items do |t|
  t.references :order, null: false, foreign_key: true
  t.references :product, null: false, foreign_key: true
  t.integer :quantity, null: false, default: 1
  t.decimal :price, precision: 10, scale: 2, null: false
  t.jsonb :selected_modifiers, default: []
  
  t.timestamps
end

add_index :order_items, :order_id
add_index :order_items, :product_id
```

**Поля:**
- `quantity` - количество товара
- `price` - цена товара на момент заказа (frozen)
- `selected_modifiers` - выбранные модификаторы в JSON:
  ```json
  [
    {"name": "Со льдом", "price": 0},
    {"name": "Сливки", "price": 30}
  ]
  ```

**Связи:**
- `belongs_to :order`
- `belongs_to :product`

**Validations:**
```ruby
class OrderItem < ApplicationRecord
  belongs_to :order
  belongs_to :product
  
  validates :quantity, presence: true, numericality: { 
    greater_than: 0, 
    only_integer: true 
  }
  validates :price, presence: true, numericality: { greater_than: 0 }
  
  def total_price
    base = price * quantity
    modifier_total = (selected_modifiers || []).sum { |m| m['price'] }
    base + (modifier_total * quantity)
  end
end
```

---

### 8. promo_codes

Промокоды.

```ruby
create_table :promo_codes do |t|
  t.string :code, null: false, index: { unique: true }
  t.string :discount_type, null: false  # 'percent' или 'fixed'
  t.decimal :discount_value, precision: 10, scale: 2, null: false
  t.integer :usage_limit
  t.integer :usage_count, default: 0
  t.boolean :active, default: true
  t.datetime :expires_at
  
  t.timestamps
end

add_index :promo_codes, :code, unique: true
add_index :promo_codes, :active
```

**Поля:**
- `code` - код промокода (уникальный, uppercase)
- `discount_type` - тип скидки:
  * `percent` - процент от суммы (10%, 20%)
  * `fixed` - фиксированная сумма (50₽, 100₽)
- `discount_value` - значение скидки
- `usage_limit` - сколько раз можно использовать всего (null = безлимит)
- `usage_count` - сколько раз уже использован
- `active` - активен ли промокод
- `expires_at` - дата истечения (nullable)

**Связи:**
- `has_many :orders`
- `has_many :promo_code_usages`

**Validations:**
```ruby
class PromoCode < ApplicationRecord
  has_many :orders
  has_many :promo_code_usages, dependent: :destroy
  
  validates :code, presence: true, uniqueness: true
  validates :discount_type, inclusion: { in: %w[percent fixed] }
  validates :discount_value, presence: true, numericality: { greater_than: 0 }
  
  before_validation :upcase_code
  
  scope :active, -> { where(active: true) }
  scope :not_expired, -> { where('expires_at IS NULL OR expires_at > ?', Time.current) }
  scope :available, -> { active.not_expired }
  
  def calculate_discount(order_total)
    case discount_type
    when 'percent'
      order_total * (discount_value / 100)
    when 'fixed'
      [discount_value, order_total].min
    end
  end
  
  def can_be_used?
    active && !expired? && !limit_reached?
  end
  
  def expired?
    expires_at && expires_at < Time.current
  end
  
  def limit_reached?
    usage_limit && usage_count >= usage_limit
  end
  
  private
  
  def upcase_code
    self.code = code.upcase if code.present?
  end
end
```

---

### 9. promo_code_usages

История использования промокодов (для ограничения "1 раз на юзера").

```ruby
create_table :promo_code_usages do |t|
  t.references :promo_code, null: false, foreign_key: true
  t.references :user, null: false, foreign_key: true
  t.references :order, null: false, foreign_key: true
  t.datetime :used_at, null: false
  
  t.timestamps
end

add_index :promo_code_usages, [:promo_code_id, :user_id], unique: true
add_index :promo_code_usages, :user_id
add_index :promo_code_usages, :order_id
```

**Поля:**
- `used_at` - когда использован

**КРИТИЧЕСКИ ВАЖНО:**
- UNIQUE INDEX на `(promo_code_id, user_id)` - один промокод = один раз на юзера
- При попытке повторного использования → ошибка

**Связи:**
- `belongs_to :promo_code`
- `belongs_to :user`
- `belongs_to :order`

**Validations:**
```ruby
class PromoCodeUsage < ApplicationRecord
  belongs_to :promo_code
  belongs_to :user
  belongs_to :order
  
  validates :user_id, uniqueness: { 
    scope: :promo_code_id, 
    message: "Промокод уже использован" 
  }
end
```

---

## МИГРАЦИИ

### Создание всех таблиц:

```bash
# Users
rails g migration CreateUsers telegram_id:bigint:uniq telegram_username:string name:string phone:string balance:decimal points:integer discount_percent:decimal

# Categories
rails g migration CreateCategories name:string position:integer active:boolean

# Products
rails g migration CreateProducts category:references name:string description:text price:decimal image_url:string stock:integer active:boolean nutrition_info:jsonb allergens:text ingredients:text volume_ml:integer

# ModifierGroups
rails g migration CreateModifierGroups product:references name:string modifier_type:string position:integer

# Modifiers
rails g migration CreateModifiers modifier_group:references name:string price_change:decimal position:integer

# Orders
rails g migration CreateOrders user:references total:decimal status:string payment_method:string payment_id:string pickup_time:string is_car_pickup:boolean car_number:string comment:text promo_code:references discount_amount:decimal

# OrderItems
rails g migration CreateOrderItems order:references product:references quantity:integer price:decimal selected_modifiers:jsonb

# PromoCodes
rails g migration CreatePromoCodes code:string:uniq discount_type:string discount_value:decimal usage_limit:integer usage_count:integer active:boolean expires_at:datetime

# PromoCodeUsages
rails g migration CreatePromoCodeUsages promo_code:references user:references order:references used_at:datetime

# Запустить
rails db:migrate
```

---

## SEEDS

### Тестовые данные:

```ruby
# db/seeds.rb

# Очистка
PromoCodeUsage.destroy_all
OrderItem.destroy_all
Order.destroy_all
Modifier.destroy_all
ModifierGroup.destroy_all
Product.destroy_all
Category.destroy_all
User.destroy_all
PromoCode.destroy_all

puts "Создаю категории..."
filter_coffee = Category.create!(name: "Фильтр-кофе", position: 1)
cold_drinks = Category.create!(name: "Холодные", position: 2)

puts "Создаю товары..."

# 1. Фильтр-кофе Гватемала
guatemala = Product.create!(
  category: filter_coffee,
  name: "Фильтр-кофе Гватемала, без кофеина",
  description: "Альтернативный кофе без кофемашины. Готовим фильтром и батч-брю — вкус мягче, чище, без горечи. Фильтр без кофеина — для паузы без стимуляции. Тот же насыщенный аромат и тело, что у классического фильтра, но без эффекта бодрости. Подходит для вечера или спокойного ритма дня. Арабика из Гватемалы декофеинизация водой и воздухом. Бережный метод сохраняет вкус. Вкус: черешня, карамель, зелёный чай с лимоном. Лёгкий и сбалансированный профиль.",
  price: 295,
  stock: 26,
  ingredients: "заваренный кофе (декофеинизированная арабика 100%)",
  allergens: "-",
  volume_ml: 250,
  nutrition_info: { proteins: 0.04, fats: 0, carbs: 0.06 }
)

# Модификаторы для Гватемалы
temp_group = guatemala.modifier_groups.create!(name: "Температура", modifier_type: "radio", position: 1)
temp_group.modifiers.create!([
  { name: "Горячий, как американо (вкус станет мягче)", price_change: 0, position: 1 },
  { name: "Со льдом", price_change: 0, position: 2 },
  { name: "Стандарт", price_change: 0, position: 3 }
])

taste_group = guatemala.modifier_groups.create!(name: "Вкус", modifier_type: "radio", position: 2)
taste_group.modifiers.create!([
  { name: "Кардамон и корица", price_change: 0, position: 1 },
  { name: "Яблоко и корица", price_change: 30, position: 2 },
  { name: "Пряный", price_change: 30, position: 3 }
])

sweet_group = guatemala.modifier_groups.create!(name: "Сладость", modifier_type: "radio", position: 3)
sweet_group.modifiers.create!([
  { name: "Сахар - умеренно сладко", price_change: 0, position: 1 },
  { name: "Топинамбур - умеренно сладко", price_change: 30, position: 2 },
  { name: "Мёд - умеренно сладко", price_change: 30, position: 3 }
])

texture_group = guatemala.modifier_groups.create!(name: "Текстура", modifier_type: "checkbox", position: 4)
texture_group.modifiers.create!({ name: "Сливки", price_change: 30, position: 1 })

pickup_group = guatemala.modifier_groups.create!(name: "Как получить", modifier_type: "checkbox", position: 5)
pickup_group.modifiers.create!({ name: "В машине", price_change: 0, position: 1 })

# 2. Фильтр-кофе Бразилия
brazil = Product.create!(
  category: filter_coffee,
  name: "Фильтр-кофе Бразилия",
  description: "Альтернативный кофе без кофемашины. Готовим фильтром и батч-брю — вкус мягче, чище, без горечи. Классический чёрный кофе, но не американо. Фильтр раскрывает вкус глубже и мягче — можно пить сразу, без ожидания, пока остынет. Арабика из региона Серрадо (Бразилия). Низкая кислотность, округлое тело. Вкус: шоколад, орехи, карамель.",
  price: 179,
  stock: 8,
  ingredients: "заваренный кофе",
  allergens: "-",
  volume_ml: 250,
  nutrition_info: { proteins: 0.04, fats: 0, carbs: 0.06 }
)

# Модификаторы для Бразилии (аналогично, но меньше вкусов)
temp_group2 = brazil.modifier_groups.create!(name: "Температура", modifier_type: "radio", position: 1)
temp_group2.modifiers.create!([
  { name: "Горячий, как американо (вкус станет мягче)", price_change: 0, position: 1 },
  { name: "Со льдом", price_change: 0, position: 2 },
  { name: "Стандарт", price_change: 0, position: 3 }
])

taste_group2 = brazil.modifier_groups.create!(name: "Вкус", modifier_type: "radio", position: 2)
taste_group2.modifiers.create!({ name: "Кардамон и корица", price_change: 0, position: 1 })

sweet_group2 = brazil.modifier_groups.create!(name: "Сладость", modifier_type: "radio", position: 3)
sweet_group2.modifiers.create!([
  { name: "Сахар - умеренно сладко", price_change: 0, position: 1 },
  { name: "Топинамбур - умеренно сладко", price_change: 30, position: 2 },
  { name: "Мёд - умеренно сладко", price_change: 30, position: 3 }
])

texture_group2 = brazil.modifier_groups.create!(name: "Текстура", modifier_type: "checkbox", position: 4)
texture_group2.modifiers.create!({ name: "Сливки", price_change: 30, position: 1 })

pickup_group2 = brazil.modifier_groups.create!(name: "Как получить", modifier_type: "checkbox", position: 5)
pickup_group2.modifiers.create!({ name: "В машине", price_change: 0, position: 1 })

# 3-9. Холодные напитки (упрощенные модификаторы)
[
  { name: "Бамбл", price: 315, stock: 9, volume: 290, desc: "Альтернативный кофе без кофемашины. Готовим cold brew — мягкий вкус, без горечи, с естественной сладостью. Кофе с ярким цитрусовым акцентом...", nutrition: { proteins: 0.2, fats: 0.1, carbs: 28.5 } },
  { name: "Кофе-тоник", price: 295, stock: 8, volume: 290, desc: "Альтернативный кофе без кофемашины. Готовим на основе cold brew...", nutrition: { proteins: 0.108, fats: 0, carbs: 15.8 } },
  { name: "Матча тоник", price: 195, stock: 10, volume: 290, desc: "Готовим вручную, без автоматики...", nutrition: { proteins: 0.6, fats: 0.1, carbs: 9.5 } },
  { name: "Cold Brew + пивной кордиал + сливки + лед", price: 385, stock: 110, volume: 290, desc: "Необычный пряный колд брю...", nutrition: {} },
  { name: "Cold Brew + сливки + лед", price: 275, stock: 110, volume: 270, desc: "Классический колд брю...", nutrition: {} },
  { name: "Cold Brew + пряный манго + сливки + лед", price: 375, stock: 110, volume: 270, desc: "Тропический колд брю...", nutrition: {} },
  { name: "Cold brew + клюква + имбирь + лед", price: 335, stock: 110, volume: 290, desc: "Освежающий колд брю...", nutrition: {} }
].each do |cold|
  product = Product.create!(
    category: cold_drinks,
    name: cold[:name],
    description: cold[:desc],
    price: cold[:price],
    stock: cold[:stock],
    volume_ml: cold[:volume],
    nutrition_info: cold[:nutrition]
  )
  
  # Базовые модификаторы для холодных
  temp = product.modifier_groups.create!(name: "Температура", modifier_type: "radio", position: 1)
  temp.modifiers.create!({ name: "Убрать лёд", price_change: 0, position: 1 })
  
  sweet = product.modifier_groups.create!(name: "Сладость", modifier_type: "radio", position: 2)
  sweet.modifiers.create!([
    { name: "Сахар - умеренно сладко", price_change: 0, position: 1 },
    { name: "Топинамбур - умеренно сладко", price_change: 30, position: 2 },
    { name: "Мёд - умеренно сладко", price_change: 30, position: 3 }
  ])
  
  taste = product.modifier_groups.create!(name: "Вкус", modifier_type: "radio", position: 3)
  taste.modifiers.create!({ name: "Ярче #{cold[:name].include?('Матча') ? 'матча' : 'кофе'}", price_change: 30, position: 1 })
  
  pickup = product.modifier_groups.create!(name: "Как получить", modifier_type: "checkbox", position: 4)
  pickup.modifiers.create!({ name: "В машине", price_change: 0, position: 1 })
end

puts "Создаю промокод..."
PromoCode.create!(
  code: "CODEBLACK2025",
  discount_type: "percent",
  discount_value: 10,
  active: true
)

puts "Создаю тестового пользователя..."
User.create!(
  telegram_id: 123456789,
  telegram_username: "testuser",
  name: "Test User",
  balance: 1000,
  points: 100,
  discount_percent: 5
)

puts "✅ Seeds готовы!"
puts "Категорий: #{Category.count}"
puts "Товаров: #{Product.count}"
puts "Модификаторов: #{Modifier.count}"
puts "Промокодов: #{PromoCode.count}"
```

---

## ПОЛЕЗНЫЕ ЗАПРОСЫ

### Получить товар с модификаторами:
```ruby
product = Product.includes(modifier_groups: :modifiers).find(1)
```

### Получить категорию с товарами:
```ruby
category = Category.includes(:products).find(1)
```

### Проверить промокод:
```ruby
promo = PromoCode.available.find_by(code: "CODEBLACK2025")
promo.can_be_used?
```

### Создать заказ:
```ruby
order = Order.create!(
  user: user,
  total: 295,
  status: 'pending',
  payment_method: 'card'
)

order.order_items.create!(
  product: product,
  quantity: 1,
  price: product.price,
  selected_modifiers: [
    { name: "Со льдом", price: 0 },
    { name: "Сливки", price: 30 }
  ]
)
```

---

## ЗАКЛЮЧЕНИЕ

Схема БД готова к работе. Все связи настроены, validations на месте, seeds готовы.

**Следующие шаги:**
1. Запустить миграции: `rails db:migrate`
2. Сидировать БД: `rails db:seed`
3. Проверить в консоли: `rails c`

**Читай далее:** `/docs/API.md` для API endpoints.