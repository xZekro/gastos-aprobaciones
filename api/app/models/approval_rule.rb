class ApprovalRule < ApplicationRecord
  STEPS = %w[manager finance].freeze

  validates :name, presence: true
  validates :priority, numericality: { only_integer: true }
  validates :min_amount_clp, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validates :max_amount_clp, numericality: { only_integer: true }, allow_nil: true
  validate :steps_valid
  validate :range_valid

  scope :active, -> { where(active: true) }

  def snapshot
    attributes.slice("id", "name", "category", "min_amount_clp", "max_amount_clp", "steps")
  end

  private

  def steps_valid
    errors.add(:steps, "debe tener al menos un paso") if steps.blank?
    errors.add(:steps, "solo admite: #{STEPS.join(', ')}") unless Array(steps).all? { |s| STEPS.include?(s) }
  end

  def range_valid
    errors.add(:max_amount_clp, "debe ser mayor que el mínimo") if max_amount_clp && min_amount_clp && min_amount_clp >= max_amount_clp
  end
end
