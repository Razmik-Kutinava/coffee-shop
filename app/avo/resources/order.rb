class Avo::Resources::Order < Avo::BaseResource
  # self.includes = []
  # self.attachments = []
  # self.search = {
  #   query: -> { query.ransack(id_eq: q, m: "or").result(distinct: false) }
  # }

  def fields
    field :id, as: :id
    field :user, as: :belongs_to
    field :total, as: :number
    field :status, as: :text
    field :payment_method, as: :text
    field :payment_id, as: :text
    field :pickup_time, as: :text
    field :is_car_pickup, as: :boolean
    field :car_number, as: :text
    field :comment, as: :textarea
    field :promo_code, as: :belongs_to
    field :discount_amount, as: :number
    field :order_items, as: :has_many
  end
end
