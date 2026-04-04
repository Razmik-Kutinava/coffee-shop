class PromoCodeUsage < ApplicationRecord
  belongs_to :promo_code
  belongs_to :user
  belongs_to :order

  validates :user_id, uniqueness: { scope: :promo_code_id, message: "Промокод уже использован" }
end
