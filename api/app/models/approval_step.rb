class ApprovalStep < ApplicationRecord
  belongs_to :expense
  belongs_to :approver, class_name: "User", optional: true
  belongs_to :decided_by, class_name: "User", optional: true

  validates :position, numericality: { only_integer: true, greater_than: 0 }
  validates :approver_role, inclusion: { in: ApprovalRule::STEPS }
  validates :status, inclusion: { in: %w[pending approved rejected info_requested] }

  def pending? = status == "pending"
end
