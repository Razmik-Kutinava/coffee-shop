# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_04_03_143512) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "categories", force: :cascade do |t|
    t.boolean "active", default: true
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.integer "position", default: 0
    t.datetime "updated_at", null: false
    t.index ["position"], name: "index_categories_on_position"
  end

  create_table "modifier_groups", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "modifier_type", null: false
    t.string "name", null: false
    t.integer "position", default: 0
    t.bigint "product_id", null: false
    t.datetime "updated_at", null: false
    t.index ["product_id"], name: "index_modifier_groups_on_product_id"
  end

  create_table "modifiers", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "modifier_group_id", null: false
    t.string "name", null: false
    t.integer "position", default: 0
    t.decimal "price_change", precision: 10, scale: 2, default: "0.0"
    t.datetime "updated_at", null: false
    t.index ["modifier_group_id"], name: "index_modifiers_on_modifier_group_id"
  end

  create_table "order_items", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "order_id", null: false
    t.decimal "price", precision: 10, scale: 2, null: false
    t.bigint "product_id", null: false
    t.integer "quantity", default: 1, null: false
    t.jsonb "selected_modifiers", default: []
    t.datetime "updated_at", null: false
    t.index ["order_id"], name: "index_order_items_on_order_id"
    t.index ["product_id"], name: "index_order_items_on_product_id"
  end

  create_table "orders", force: :cascade do |t|
    t.string "car_number"
    t.text "comment"
    t.datetime "created_at", null: false
    t.decimal "discount_amount", precision: 10, scale: 2, default: "0.0"
    t.boolean "is_car_pickup", default: false
    t.string "payment_id"
    t.string "payment_method"
    t.string "pickup_time"
    t.bigint "promo_code_id"
    t.string "status", default: "pending", null: false
    t.decimal "total", precision: 10, scale: 2, null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["created_at"], name: "index_orders_on_created_at"
    t.index ["promo_code_id"], name: "index_orders_on_promo_code_id"
    t.index ["status"], name: "index_orders_on_status"
    t.index ["user_id"], name: "index_orders_on_user_id"
  end

  create_table "products", force: :cascade do |t|
    t.boolean "active", default: true
    t.text "allergens"
    t.bigint "category_id", null: false
    t.datetime "created_at", null: false
    t.text "description"
    t.string "image_url"
    t.text "ingredients"
    t.string "name", null: false
    t.jsonb "nutrition_info", default: {}
    t.decimal "price", precision: 10, scale: 2, null: false
    t.integer "stock", default: 0
    t.datetime "updated_at", null: false
    t.integer "volume_ml"
    t.index ["active"], name: "index_products_on_active"
    t.index ["category_id"], name: "index_products_on_category_id"
  end

  create_table "promo_code_usages", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "order_id", null: false
    t.bigint "promo_code_id", null: false
    t.datetime "updated_at", null: false
    t.datetime "used_at", null: false
    t.bigint "user_id", null: false
    t.index ["order_id"], name: "index_promo_code_usages_on_order_id"
    t.index ["promo_code_id", "user_id"], name: "index_promo_code_usages_on_promo_code_id_and_user_id", unique: true
    t.index ["promo_code_id"], name: "index_promo_code_usages_on_promo_code_id"
    t.index ["user_id"], name: "index_promo_code_usages_on_user_id"
  end

  create_table "promo_codes", force: :cascade do |t|
    t.boolean "active", default: true
    t.string "code", null: false
    t.datetime "created_at", null: false
    t.string "discount_type", null: false
    t.decimal "discount_value", precision: 10, scale: 2, null: false
    t.datetime "expires_at"
    t.datetime "updated_at", null: false
    t.integer "usage_count", default: 0
    t.integer "usage_limit"
    t.index ["active"], name: "index_promo_codes_on_active"
    t.index ["code"], name: "index_promo_codes_on_code", unique: true
  end

  create_table "users", force: :cascade do |t|
    t.decimal "balance", precision: 10, scale: 2, default: "0.0"
    t.datetime "created_at", null: false
    t.decimal "discount_percent", precision: 5, scale: 2, default: "0.0"
    t.string "name"
    t.string "phone"
    t.integer "points", default: 0
    t.bigint "telegram_id", null: false
    t.string "telegram_username"
    t.datetime "updated_at", null: false
    t.index ["telegram_id"], name: "index_users_on_telegram_id", unique: true
  end

  add_foreign_key "modifier_groups", "products"
  add_foreign_key "modifiers", "modifier_groups"
  add_foreign_key "order_items", "orders"
  add_foreign_key "order_items", "products"
  add_foreign_key "orders", "promo_codes"
  add_foreign_key "orders", "users"
  add_foreign_key "products", "categories"
  add_foreign_key "promo_code_usages", "orders"
  add_foreign_key "promo_code_usages", "promo_codes"
  add_foreign_key "promo_code_usages", "users"
end
