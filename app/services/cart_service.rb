class CartService
  def initialize(session)
    @session = session
    @session[:cart] ||= []
  end

  def add!(product_id:, quantity:, selected_modifiers:)
    product = Product.find(product_id)
    raise ActiveRecord::RecordNotFound, "Товар не найден" unless product.available?

    line = {
      "product_id" => product.id,
      "quantity" => quantity.to_i.clamp(1, 99),
      "selected_modifiers" => normalize_modifiers(selected_modifiers)
    }
    key = line_key(line)
    existing = @session[:cart].find_index { |l| line_key(l) == key }
    if existing
      @session[:cart][existing]["quantity"] += line["quantity"]
    else
      @session[:cart] << line
    end
    self
  end

  def remove!(index)
    @session[:cart].delete_at(index.to_i)
  end

  def update_quantity!(index, delta)
    i = index.to_i
    return unless @session[:cart][i]

    @session[:cart][i]["quantity"] += delta.to_i
    @session[:cart].delete_at(i) if @session[:cart][i]["quantity"] < 1
  end

  def clear!
    @session[:cart] = []
  end

  def json_lines
    lines = @session[:cart].map.with_index do |line, idx|
      product = Product.find(line["product_id"])
      unit_price = line_unit_price(product, line)
      qty = line["quantity"]
      {
        index: idx,
        product_id: product.id,
        product_name: product.name,
        quantity: qty,
        price: product.price.to_f,
        image_url: product.image_url,
        selected_modifiers: line["selected_modifiers"],
        unit_total: unit_price.to_f,
        line_total: (unit_price * qty).to_f
      }
    end
    { items: lines, total: lines.sum { |l| l[:line_total] } }
  end

  private

  def line_key(line)
    [ line["product_id"], (line["selected_modifiers"] || []).to_json ]
  end

  def normalize_modifiers(mods)
    Array(mods).map do |m|
      h = ActiveSupport::HashWithIndifferentAccess.new(m.respond_to?(:to_unsafe_h) ? m.to_unsafe_h : m)
      {
        "id" => h[:id],
        "name" => h[:name],
        "price" => BigDecimal(h[:price].to_s).to_f
      }
    end
  end

  def line_unit_price(product, line)
    base = product.price
    mods = line["selected_modifiers"] || []
    base + mods.sum { |m| BigDecimal(m["price"].to_s) }
  end
end
