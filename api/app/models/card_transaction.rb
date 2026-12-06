class CardTransaction < ApplicationRecord
  belongs_to :card
  has_many :expenses, dependent: :restrict_with_error

  validates :merchant_name, :external_ref, :occurred_at, presence: true
  validates :external_ref, uniqueness: true
  validates :amount_clp, numericality: { only_integer: true, greater_than: 0 }

  # Sin rendir: no tiene ningún gasto vigente (un gasto rechazado la libera).
  scope :unreported, -> { where.not(id: Expense.where.not(state: "rejected").select(:card_transaction_id)) }
end
