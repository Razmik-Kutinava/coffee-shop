class Api::ProductsController < Api::BaseController
  def index
    scope = Product.active.includes(:category)
    scope = scope.by_category(params[:category_id]) if params[:category_id].present?
    scope = scope.in_stock if ActiveModel::Type::Boolean.new.cast(params[:in_stock])

    render json: scope.map { |p| product_list_json(p) }
  end

  def show
    product = Product.active.includes(modifier_groups: :modifiers).find(params[:id])
    render json: product_detail_json(product)
  rescue ActiveRecord::RecordNotFound
    render json: { error: "Product not found", status: 404 }, status: :not_found
  end

  private

  def product_list_json(product)
    {
      id: product.id,
      name: product.name,
      price: product.price.to_f,
      stock: product.stock,
      category: { id: product.category_id, name: product.category.name }
    }
  end

  def product_detail_json(product)
    {
      id: product.id,
      name: product.name,
      description: product.description,
      price: product.price.to_f,
      stock: product.stock,
      image_url: product.image_url,
      volume_ml: product.volume_ml,
      allergens: product.allergens,
      ingredients: product.ingredients,
      nutrition_info: product.nutrition_info,
      modifier_groups: product.modifier_groups.ordered.map { |g| modifier_group_json(g) }
    }
  end

  def modifier_group_json(group)
    {
      id: group.id,
      name: group.name,
      modifier_type: group.modifier_type,
      modifiers: group.modifiers.ordered.map do |m|
        { id: m.id, name: m.name, price_change: m.price_change.to_f }
      end
    }
  end
end
