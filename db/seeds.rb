# frozen_string_literal: true

puts "Seeding Bar Shop..."

[ PromoCodeUsage, OrderItem, Order, Modifier, ModifierGroup, Product, Category, User, PromoCode ].each(&:delete_all)

User.create!(
  telegram_id: 1_000_000_000_001,
  telegram_username: "codeblack_demo",
  name: "CODE:BLACK Demo",
  phone: "+79990000000",
  balance: 500,
  points: 100,
  discount_percent: 0
)

PromoCode.create!(
  code: "CODEBLACK2025",
  discount_type: "percent",
  discount_value: 10,
  usage_limit: nil,
  usage_count: 0,
  active: true,
  expires_at: 1.year.from_now
)

Category.create!(name: "Фильтр-кофе", position: 1, active: true)
Category.create!(name: "Холодные", position: 2, active: true)

load Rails.root.join("db/seeds/catalog.rb")

puts "Done. Products: #{Product.count}, Users: #{User.count}"
