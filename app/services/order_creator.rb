class OrderCreator
  class Error < StandardError; end

  def initialize(session)
    @session = session
  end

  def call!(params)
    cart_data = CartService.new(@session).json_lines
    raise Error, "Корзина пуста" if cart_data[:items].empty?

    subtotal = cart_data[:total]
    user = User.find_or_create_for_web!(phone: params[:phone], name: params[:name])

    promo = nil
    discount = 0.0
    code = params[:promo_code].to_s.upcase.strip
    if code.present?
      promo = PromoCode.available.find_by(code: code)
      raise Error, "Промокод недействителен" unless promo&.can_be_used?
      raise Error, "Промокод уже использован" if PromoCodeUsage.exists?(user_id: user.id, promo_code_id: promo.id)

      discount = promo.calculate_discount(subtotal).to_f
    end

    total = [ subtotal - discount, 0.01 ].max

    Order.transaction do
      order = user.orders.create!(
        total: total,
        status: "pending",
        payment_method: params[:payment_method].presence || "card",
        pickup_time: params[:pickup_time].presence || "Готовим 5-7 мин",
        is_car_pickup: ActiveModel::Type::Boolean.new.cast(params[:is_car_pickup]),
        car_number: params[:car_number],
        comment: params[:comment],
        promo_code: promo,
        discount_amount: discount
      )

      cart_data[:items].each do |line|
        product = Product.find(line[:product_id])
        order.order_items.create!(
          product: product,
          quantity: line[:quantity],
          price: product.price,
          selected_modifiers: line[:selected_modifiers]
        )
      end

      if promo
        promo.increment!(:usage_count)
        PromoCodeUsage.create!(promo_code: promo, user: user, order: order, used_at: Time.current)
      end

      @session[:cart] = []
      order
    end
  end
end
