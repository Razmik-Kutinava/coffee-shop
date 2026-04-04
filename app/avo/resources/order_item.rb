class Avo::Resources::OrderItem < Avo::BaseResource
  # self.includes = []
  # self.attachments = []
  # self.search = {
  #   query: -> { query.ransack(id_eq: q, m: "or").result(distinct: false) }
  # }

  def fields
    field :id, as: :id
    field :order, as: :belongs_to
    field :product, as: :belongs_to
    field :quantity, as: :number
    field :price, as: :number
    field :selected_modifiers, as: :code
  end
end
