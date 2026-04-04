class Avo::Resources::ModifierGroup < Avo::BaseResource
  # self.includes = []
  # self.attachments = []
  # self.search = {
  #   query: -> { query.ransack(id_eq: q, m: "or").result(distinct: false) }
  # }

  def fields
    field :id, as: :id
    field :product, as: :belongs_to
    field :name, as: :text
    field :modifier_type, as: :text
    field :position, as: :number
  end
end
