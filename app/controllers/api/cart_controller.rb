class Api::CartController < Api::BaseController
  def add
    CartService.new(session).add!(
      product_id: params.require(:product_id),
      quantity: (params[:quantity] || 1).to_i,
      selected_modifiers: params[:selected_modifiers] || []
    )
    data = CartService.new(session).json_lines
    render json: { cart: data[:items], total: data[:total] }
  rescue ActiveRecord::RecordNotFound => e
    render json: { error: e.message }, status: :not_found
  end

  def show
    data = CartService.new(session).json_lines
    render json: { items: data[:items], total: data[:total] }
  end

  def destroy
    CartService.new(session).remove!(params[:index])
    data = CartService.new(session).json_lines
    render json: { items: data[:items], total: data[:total] }
  end

  def update
    CartService.new(session).update_quantity!(params[:index], params.require(:delta))
    data = CartService.new(session).json_lines
    render json: { items: data[:items], total: data[:total] }
  end
end
