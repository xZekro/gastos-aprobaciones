class User < ApplicationRecord
  ROLES = %w[employee finance admin].freeze

  has_secure_password
  belongs_to :manager, class_name: "User", optional: true
  has_many :reports, class_name: "User", foreign_key: :manager_id, inverse_of: :manager, dependent: :nullify
  has_many :cards, dependent: :destroy
  has_many :sessions, dependent: :destroy

  normalizes :email, with: ->(e) { e.strip.downcase }

  validates :email, presence: true, uniqueness: true
  validates :name, presence: true
  validates :role, inclusion: { in: ROLES }
  validate :manager_is_not_self

  # Finanzas y administración pueden decidir los pasos de finanzas.
  def finance? = role.in?(%w[finance admin])

  private

  def manager_is_not_self
    errors.add(:manager_id, "no puede ser la misma persona") if manager_id.present? && manager_id == id
  end
end
