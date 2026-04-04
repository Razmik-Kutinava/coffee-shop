# ADMIN - Avo Admin конфигурация

## ЧТО ТАКОЕ AVO

Avo - современная админка для Rails (замена ActiveAdmin).

**Особенности:**
- Декларативная конфигурация
- Красивый UI
- Встроенные field types
- Легкое кастомизирование

**URL:** `http://localhost:3000/admin`

---

## УСТАНОВКА

```ruby
# Gemfile
gem 'avo'

# Install
bundle install
rails generate avo:install

# Routes
mount Avo::Engine, at: '/admin'
```

---

## RESOURCES

### ProductResource

```ruby
# app/avo/resources/product_resource.rb
class Avo::Resources::Product < Avo::BaseResource
  self.title = :name
  self.includes = [:category, :modifier_groups]
  
  def fields
    field :id, as: :id
    field :name, as: :text, required: true
    field :description, as: :textarea, rows: 5
    field :price, as: :number, required: true, 
          help: "Базовая цена без модификаторов"
    field :stock, as: :number, default: 0,
          help: "0 = нет в наличии"
    field :active, as: :boolean, default: true
    field :image_url, as: :text,
          help: "URL картинки товара"
    field :volume_ml, as: :number
    field :ingredients, as: :textarea
    field :allergens, as: :textarea
    
    field :category, as: :belongs_to
    field :modifier_groups, as: :has_many
    
    field :created_at, as: :date_time, readonly: true
    field :updated_at, as: :date_time, readonly: true
  end
  
  def filters
    filter :by_category, Category
    filter :in_stock, type: :boolean
    filter :active, type: :boolean
  end
end
```

---

### CategoryResource

```ruby
# app/avo/resources/category_resource.rb
class Avo::Resources::Category < Avo::BaseResource
  self.title = :name
  
  def fields
    field :id, as: :id
    field :name, as: :text, required: true
    field :position, as: :number, default: 0,
          help: "Порядок отображения (меньше = выше)"
    field :active, as: :boolean, default: true
    
    field :products, as: :has_many
  end
end
```

---

### ModifierGroupResource

```ruby
# app/avo/resources/modifier_group_resource.rb
class Avo::Resources::ModifierGroup < Avo::BaseResource
  self.title = :name
  
  def fields
    field :id, as: :id
    field :product, as: :belongs_to
    field :name, as: :text, required: true
    field :modifier_type, as: :select, required: true,
          enum: {
            radio: 'Один выбор (radio)',
            checkbox: 'Несколько (checkbox)'
          },
          help: "radio = выбрать один, checkbox = выбрать несколько"
    field :position, as: :number, default: 0
    
    field :modifiers, as: :has_many
  end
end
```

---

### ModifierResource

```ruby
# app/avo/resources/modifier_resource.rb
class Avo::Resources::Modifier < Avo::BaseResource
  self.title = :name
  
  def fields
    field :id, as: :id
    field :modifier_group, as: :belongs_to
    field :name, as: :text, required: true
    field :price_change, as: :number, default: 0,
          help: "0 = бесплатно, 30 = +30₽"
    field :position, as: :number, default: 0
  end
end
```

---

### OrderResource

```ruby
# app/avo/resources/order_resource.rb
class Avo::Resources::Order < Avo::BaseResource
  self.title = :id
  self.includes = [:user, :order_items]
  
  def fields
    field :id, as: :id
    field :user, as: :belongs_to
    field :total, as: :number, readonly: true
    field :status, as: :badge, 
          enum: {
            pending: { label: 'Ожидает оплаты', color: :warning },
            paid: { label: 'Оплачен', color: :success },
            preparing: { label: 'Готовится', color: :info },
            ready: { label: 'Готов', color: :success },
            completed: { label: 'Выдан', color: :neutral },
            cancelled: { label: 'Отменен', color: :danger }
          }
    field :payment_method, as: :text
    field :pickup_time, as: :text
    field :is_car_pickup, as: :boolean
    field :car_number, as: :text
    field :comment, as: :textarea
    
    field :order_items, as: :has_many
    
    field :created_at, as: :date_time
  end
  
  def filters
    filter :by_status, Order::STATUS_OPTIONS
    filter :by_date, type: :date_range
  end
end
```

---

### PromoCodeResource

```ruby
# app/avo/resources/promo_code_resource.rb
class Avo::Resources::PromoCode < Avo::BaseResource
  self.title = :code
  
  def fields
    field :id, as: :id
    field :code, as: :text, required: true,
          help: "Будет автоматически переведен в UPPERCASE"
    field :discount_type, as: :select, required: true,
          enum: {
            percent: 'Процент (%)',
            fixed: 'Фиксированная сумма (₽)'
          }
    field :discount_value, as: :number, required: true
    field :usage_limit, as: :number,
          help: "null = безлимит, число = макс использований"
    field :usage_count, as: :number, readonly: true
    field :active, as: :boolean, default: true
    field :expires_at, as: :date_time,
          help: "null = не истекает"
    
    field :orders, as: :has_many
  end
end
```

---

## КАСТОМНЫЕ ACTIONS

Пример: массовая активация товаров

```ruby
# app/avo/resources/product_resource.rb
class Avo::Resources::Product < Avo::BaseResource
  # ... fields
  
  def actions
    action Avo::Actions::ActivateProducts
    action Avo::Actions::DeactivateProducts
  end
end

# app/avo/actions/activate_products.rb
class Avo::Actions::ActivateProducts < Avo::BaseAction
  self.name = 'Активировать'
  
  def handle(**args)
    args[:models].each { |product| product.update(active: true) }
    succeed 'Товары активированы'
  end
end
```

---

## НАВИГАЦИЯ

```ruby
# config/initializers/avo.rb
Avo.configure do |config|
  config.root_path = '/admin'
  
  config.main_menu = lambda do
    section 'Каталог', icon: 'heroicons/outline/shopping-bag' do
      link 'Категории', path: avo.resources_categories_path
      link 'Товары', path: avo.resources_products_path
      link 'Модификаторы', path: avo.resources_modifier_groups_path
    end
    
    section 'Заказы', icon: 'heroicons/outline/shopping-cart' do
      link 'Все заказы', path: avo.resources_orders_path
      link 'Промокоды', path: avo.resources_promo_codes_path
    end
    
    section 'Пользователи', icon: 'heroicons/outline/users' do
      link 'Пользователи', path: avo.resources_users_path
    end
  end
end
```

---

## АВТОРИЗАЦИЯ

```ruby
# app/controllers/application_controller.rb
class ApplicationController < ActionController::Base
  before_action :authenticate_admin!, if: :avo_request?
  
  private
  
  def avo_request?
    request.path.start_with?('/admin')
  end
  
  def authenticate_admin!
    # TODO: реализовать авторизацию
    # Временно: всем доступ
  end
end
```

---

## ПОЛЕЗНЫЕ СОВЕТЫ

### 1. Eager loading
```ruby
self.includes = [:category, :modifier_groups]
```

### 2. Custom display
```ruby
self.title = -> { "#{name} (#{price}₽)" }
```

### 3. Help text
```ruby
field :stock, as: :number, help: "0 = нет в наличии"
```

### 4. Computed fields
```ruby
field :available, as: :boolean do
  model.stock > 0 && model.active
end
```

---

Готово! Админка Avo настроена и готова к работе.