class Avo::Resources::Modifier < Avo::BaseResource
  # self.includes = []
  # self.attachments = []
  # self.search = {
  #   query: -> { query.ransack(id_eq: q, m: "or").result(distinct: false) }
  # }

  def fields
    field :id, as: :id
    field :modifier_group, as: :belongs_to
    field :name, as: :text
    field :price_change, as: :number
    field :position, as: :number
  end
end
