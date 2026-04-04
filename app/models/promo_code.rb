class PromoCode < ApplicationRecord
  has_many :orders
  has_many :promo_code_usages, dependent: :destroy

  validates :code, presence: true, uniqueness: true
  validates :discount_type, inclusion: { in: %w[percent fixed] }
  validates :discount_value, presence: true, numericality: { greater_than: 0 }

  before_validation :upcase_code

  scope :active, -> { where(active: true) }
  scope :not_expired, -> { where("expires_at IS NULL OR expires_at > ?", Time.current) }
  scope :available, -> { active.not_expired }

  def calculate_discount(order_total)
    case discount_type
    when "percent"
      order_total * (discount_value / 100)
    when "fixed"
      [ discount_value, order_total ].min
    end
  end

  def can_be_used?
    active && !expired? && !limit_reached?
  end

  def expired?
    expires_at && expires_at < Time.current
  end

  def limit_reached?
    usage_limit && usage_count >= usage_limit
  end

  private

  def upcase_code
    self.code = code.upcase if code.present?
  end
end
