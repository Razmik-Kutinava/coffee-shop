class Api::CategoriesController < Api::BaseController
  def index
    categories = Category.active.ordered.includes(products: [ :modifier_groups ])
    data = categories.map { |c| category_json(c) }
    render json: data
  end

  private

  def category_json(category)
    {
      id: category.id,
      name: category.name,
      position: category.position,
      products: category.products.active.order(:id).map { |p| product_summary_json(p) }
    }
  end

  def product_summary_json(product)
    {
      id: product.id,
      name: product.name,
      price: product.price.to_f,
      image_url: product.image_url,
      stock: product.stock
    }
  end
end
