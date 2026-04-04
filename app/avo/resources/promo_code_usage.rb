class Avo::Resources::PromoCodeUsage < Avo::BaseResource
  # self.includes = []
  # self.attachments = []
  # self.search = {
  #   query: -> { query.ransack(id_eq: q, m: "or").result(distinct: false) }
  # }

  def fields
    field :id, as: :id
    field :promo_code, as: :belongs_to
    field :user, as: :belongs_to
    field :order, as: :belongs_to
    field :used_at, as: :date_time
  end
end
