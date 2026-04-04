class Avo::Resources::PromoCode < Avo::BaseResource
  # self.includes = []
  # self.attachments = []
  # self.search = {
  #   query: -> { query.ransack(id_eq: q, m: "or").result(distinct: false) }
  # }

  def fields
    field :id, as: :id
    field :code, as: :text
    field :discount_type, as: :text
    field :discount_value, as: :number
    field :usage_limit, as: :number
    field :usage_count, as: :number
    field :active, as: :boolean
    field :expires_at, as: :date_time
  end
end
