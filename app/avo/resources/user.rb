class Avo::Resources::User < Avo::BaseResource
  # self.includes = []
  # self.attachments = []
  # self.search = {
  #   query: -> { query.ransack(id_eq: q, m: "or").result(distinct: false) }
  # }

  def fields
    field :id, as: :id
    field :telegram_id, as: :text
    field :telegram_username, as: :text
    field :name, as: :text
    field :phone, as: :text
    field :balance, as: :number
    field :points, as: :number
    field :discount_percent, as: :number
  end
end
