class User < ApplicationRecord
  has_many :orders, dependent: :destroy
  has_many :promo_code_usages, dependent: :destroy

  validates :telegram_id, presence: true, uniqueness: true
  validates :balance, numericality: { greater_than_or_equal_to: 0 }
  validates :points, numericality: { greater_than_or_equal_to: 0 }
  validates :discount_percent, numericality: { greater_than_or_equal_to: 0, less_than_or_equal_to: 100 }

  def self.find_or_create_for_web!(phone:, name:)
    normalized = phone.to_s.gsub(/\s/, "")
    find_by(phone: normalized) || create!(
      telegram_id: unique_guest_telegram_id,
      name: name.presence || "Гость",
      phone: normalized
    )
  end

  def self.unique_guest_telegram_id
    loop do
      id = SecureRandom.random_number(9_000_000_000_000_000..9_999_999_999_999_999)
      break id unless exists?(telegram_id: id)
    end
  end
end
