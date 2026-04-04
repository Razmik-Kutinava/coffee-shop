# frozen_string_literal: true

def add_group(product, name, modifier_type, position, modifiers)
  g = product.modifier_groups.create!(name: name, modifier_type: modifier_type, position: position)
  modifiers.each_with_index do |(n, price), i|
    g.modifiers.create!(name: n, price_change: price, position: i)
  end
end

def filter_coffee_modifiers(product)
  add_group(product, "Температура", "radio", 0, [
    [ "Горячий", 0 ], [ "Со льдом", 0 ], [ "Стандарт", 0 ]
  ])
  add_group(product, "Вкус", "radio", 1, [
    [ "Кардамон и корица", 0 ], [ "Яблоко и корица", 30 ], [ "Пряный", 30 ]
  ])
  add_group(product, "Сладость", "radio", 2, [
    [ "Сахар", 0 ], [ "Топинамбур", 30 ], [ "Мёд", 30 ]
  ])
  add_group(product, "Текстура", "checkbox", 3, [ [ "Сливки", 30 ] ])
  add_group(product, "Получение", "checkbox", 4, [ [ "В машине", 0 ] ])
end

def filter_brazil_modifiers(product)
  add_group(product, "Температура", "radio", 0, [
    [ "Горячий", 0 ], [ "Со льдом", 0 ], [ "Стандарт", 0 ]
  ])
  add_group(product, "Вкус", "radio", 1, [ [ "Кардамон и корица", 0 ] ])
  add_group(product, "Сладость", "radio", 2, [
    [ "Сахар", 0 ], [ "Топинамбур", 30 ], [ "Мёд", 30 ]
  ])
  add_group(product, "Текстура", "checkbox", 3, [ [ "Сливки", 30 ] ])
  add_group(product, "Получение", "checkbox", 4, [ [ "В машине", 0 ] ])
end

def cold_drink_modifiers(product)
  add_group(product, "Температура", "radio", 0, [ [ "Убрать лёд", 0 ] ])
  add_group(product, "Сладость", "radio", 1, [
    [ "Сахар", 0 ], [ "Топинамбур", 30 ], [ "Мёд", 30 ]
  ])
  add_group(product, "Вкус", "radio", 2, [ [ "Ярче кофе", 30 ] ])
  add_group(product, "Получение", "checkbox", 3, [ [ "В машине", 0 ] ])
end

def cold_drink_modifiers_matcha(product)
  add_group(product, "Температура", "radio", 0, [ [ "Убрать лёд", 0 ] ])
  add_group(product, "Сладость", "radio", 1, [
    [ "Сахар", 0 ], [ "Топинамбур", 30 ], [ "Мёд", 30 ]
  ])
  add_group(product, "Вкус", "radio", 2, [ [ "Ярче матча", 30 ] ])
  add_group(product, "Получение", "checkbox", 3, [ [ "В машине", 0 ] ])
end

def cold_brew_simple(product)
  add_group(product, "Получение", "checkbox", 0, [ [ "В машине", 0 ] ])
end

cat_filter = Category.find_by!(name: "Фильтр-кофе")
cat_cold = Category.find_by!(name: "Холодные")

img = ->(seed) { "https://picsum.photos/seed/#{seed}/400/300" }

p1 = cat_filter.products.create!(
  name: "Фильтр-кофе Гватемала, без кофеина",
  description: "Альтернативный кофе без кофемашины. Фильтр без кофеина — для паузы без стимуляции. Вкус: черешня, карамель, зелёный чай с лимоном.",
  price: 295,
  stock: 26,
  image_url: img.call("guatemala"),
  nutrition_info: { "proteins" => 0.04, "fats" => 0, "carbs" => 0.06 },
  allergens: "-",
  ingredients: "заваренный кофе (декофеинизированная арабика 100%)",
  volume_ml: 250
)
filter_coffee_modifiers(p1)

p2 = cat_filter.products.create!(
  name: "Фильтр-кофе Бразилия",
  description: "Классический чёрный кофе через фильтр. Арабика Серрадо. Вкус: шоколад, орехи, карамель.",
  price: 179,
  stock: 8,
  image_url: img.call("brazil"),
  nutrition_info: { "proteins" => 0.04, "fats" => 0, "carbs" => 0.06 },
  allergens: "-",
  ingredients: "заваренный кофе",
  volume_ml: 250
)
filter_brazil_modifiers(p2)

p3 = cat_cold.products.create!(
  name: "Бамбл",
  description: "Cold brew с апельсиновым пюре и карамельным сиропом. Фруктовый, освежающий.",
  price: 315,
  stock: 9,
  image_url: img.call("bamble"),
  nutrition_info: { "proteins" => 0.2, "fats" => 0.1, "carbs" => 28.5 },
  allergens: "цитрусовые (апельсин)",
  ingredients: "cold brew кофе, апельсиновое пюре, карамельный сироп",
  volume_ml: 290
)
cold_drink_modifiers(p3)

p4 = cat_cold.products.create!(
  name: "Кофе-тоник",
  description: "Cold brew с тоником и лимоном. Освежающий и лёгкий.",
  price: 295,
  stock: 8,
  image_url: img.call("tonic"),
  nutrition_info: { "proteins" => 0.108, "fats" => 0, "carbs" => 15.8 },
  allergens: "цитрусовые (лимон)",
  ingredients: "cold brew кофе, тоник лимон",
  volume_ml: 290
)
cold_drink_modifiers(p4)

p5 = cat_cold.products.create!(
  name: "Матча тоник",
  description: "Матча с лимонным тоником. Лёгкий, цитрусовый, бодрящий.",
  price: 195,
  stock: 10,
  image_url: img.call("matcha"),
  nutrition_info: { "proteins" => 0.6, "fats" => 0.1, "carbs" => 9.5 },
  allergens: "лимон (цитрусовые)",
  ingredients: "матча, лимонный тоник",
  volume_ml: 290
)
cold_drink_modifiers_matcha(p5)

p6 = cat_cold.products.create!(
  name: "Cold Brew + пивной кордиал + сливки + лед",
  description: "Необычный пряный колд брю с пивным кордиалом и нежными сливками.",
  price: 385,
  stock: 110,
  image_url: img.call("cordial"),
  volume_ml: 290
)
cold_brew_simple(p6)

p7 = cat_cold.products.create!(
  name: "Cold Brew + сливки + лед",
  description: "Классический колд брю с бархатистыми сливками (цена в каталоге уточняется).",
  price: 199,
  stock: 110,
  image_url: img.call("cream"),
  volume_ml: 270
)
cold_brew_simple(p7)

p8 = cat_cold.products.create!(
  name: "Cold Brew + пряный манго + сливки + лед",
  description: "Тропический колд брю с пряным манго и нежными сливками.",
  price: 375,
  stock: 110,
  image_url: img.call("mango"),
  volume_ml: 270
)
cold_brew_simple(p8)

p9 = cat_cold.products.create!(
  name: "Cold brew + клюква + имбирь + лед",
  description: "Освежающий колд брю с терпкой клюквой и имбирем.",
  price: 335,
  stock: 110,
  image_url: img.call("cranberry"),
  volume_ml: 290
)
cold_brew_simple(p9)

[ p1, p2, p3, p4, p5, p6, p7, p8, p9 ].each { |p| puts "  product ##{p.id} #{p.name}" }
