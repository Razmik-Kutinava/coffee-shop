class Category < ApplicationRecord
  has_many :products, dependent: :destroy

  validates :name, presence: true

  scope :active, -> { where(active: true) }
  scope :ordered, -> { order(:position) }
end
