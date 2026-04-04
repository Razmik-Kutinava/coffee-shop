class Order < ApplicationRecord
  belongs_to :user
  belongs_to :promo_code, optional: true
  has_many :order_items, dependent: :destroy

  validates :total, presence: true, numericality: { greater_than: 0 }
  validates :status, inclusion: {
    in: %w[pending paid preparing ready completed cancelled]
  }

  scope :recent, -> { order(created_at: :desc) }
  scope :by_status, ->(status) { where(status: status) }
  scope :paid, -> { where(status: [ "paid", "preparing", "ready", "completed" ]) }

  def mark_as_paid!
    update!(status: "paid")
  end

  def cancel!
    update!(status: "cancelled")
  end
end
