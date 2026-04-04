class ModifierGroup < ApplicationRecord
  belongs_to :product
  has_many :modifiers, dependent: :destroy

  validates :name, presence: true
  validates :modifier_type, inclusion: { in: %w[radio checkbox] }

  scope :ordered, -> { order(:position) }
end
