class OrderItem < ApplicationRecord
  belongs_to :order
  belongs_to :product

  validates :quantity, presence: true, numericality: { greater_than: 0, only_integer: true }
  validates :price, presence: true, numericality: { greater_than: 0 }

  def total_price
    base = price * quantity
    mods = selected_modifiers || []
    modifier_total = mods.sum { |m| m["price"].to_d }
    base + (modifier_total * quantity)
  end
end
