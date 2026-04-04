class Api::OrdersController < Api::BaseController
  def create
    order = OrderCreator.new(session).call!(order_params.to_h.symbolize_keys)
    render json: {
      order_id: order.id,
      total: order.total.to_f,
      discount: order.discount_amount.to_f,
      status: order.status
    }
  rescue OrderCreator::Error => e
    render json: { error: e.message, status: 422 }, status: :unprocessable_entity
  end

  def show
    order = Order.includes(:order_items, :user).find(params[:id])
    render json: order_json(order)
  rescue ActiveRecord::RecordNotFound
    render json: { error: "Order not found", status: 404 }, status: :not_found
  end

  private

  def order_params
    params.permit(:name, :phone, :comment, :is_car_pickup, :car_number, :promo_code, :payment_method, :pickup_time)
  end

  def order_json(order)
    {
      id: order.id,
      total: order.total.to_f,
      status: order.status,
      discount_amount: order.discount_amount.to_f,
      items: order.order_items.map do |item|
        {
          product_name: item.product.name,
          quantity: item.quantity,
          price: item.price.to_f,
          selected_modifiers: item.selected_modifiers,
          line_total: item.total_price.to_f
        }
      end
    }
  end
end
