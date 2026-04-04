class Avo::Resources::Product < Avo::BaseResource
  # self.includes = []
  # self.attachments = []
  # self.search = {
  #   query: -> { query.ransack(id_eq: q, m: "or").result(distinct: false) }
  # }

  def fields
    field :id, as: :id
    field :category, as: :belongs_to
    field :name, as: :text
    field :description, as: :textarea
    field :price, as: :number
    field :image_url, as: :text
    field :stock, as: :number
    field :active, as: :boolean
    field :nutrition_info, as: :code
    field :allergens, as: :textarea
    field :ingredients, as: :textarea
    field :volume_ml, as: :number
    field :modifier_groups, as: :has_many
  end
end
