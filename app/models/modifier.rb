class Modifier < ApplicationRecord
  belongs_to :modifier_group

  validates :name, presence: true
  validates :price_change, numericality: true

  scope :ordered, -> { order(:position) }

  def free?
    price_change.zero?
  end
end
