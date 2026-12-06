class Card < ApplicationRecord
  belongs_to :user
  has_many :card_transactions, dependent: :destroy

  validates :nickname, presence: true
  validates :last4, format: { with: /\A\d{4}\z/, message: "deben ser 4 dígitos" }
  validates :status, inclusion: { in: %w[active blocked] }
end
