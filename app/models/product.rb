class Product < ApplicationRecord
  belongs_to :category
  has_many :modifier_groups, dependent: :destroy
  has_many :order_items, dependent: :restrict_with_error

  validates :name, presence: true
  validates :price, presence: true, numericality: { greater_than: 0 }
  validates :stock, numericality: { greater_than_or_equal_to: 0 }

  scope :active, -> { where(active: true) }
  scope :in_stock, -> { where("stock > ?", 0) }
  scope :by_category, ->(category_id) { where(category_id: category_id) }

  def available?
    active && stock > 0
  end
end
