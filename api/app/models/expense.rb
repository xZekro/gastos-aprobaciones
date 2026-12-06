class Expense < ApplicationRecord
  CATEGORIES = %w[travel meals software supplies other].freeze
  STATES = %w[draft pending_approval needs_info approved rejected].freeze

  # Única fuente de verdad de las transiciones. Lo que no está aquí es imposible.
  # "approve" tiene dos destinos: sigue pendiente si quedan pasos, o queda aprobado si era el último.
  TRANSITIONS = {
    "draft"            => { "submit" => "pending_approval" },
    "needs_info"       => { "submit" => "pending_approval" },
    "pending_approval" => { "approve" => %w[pending_approval approved],
                            "reject" => "rejected",
                            "request_info" => "needs_info" },
    "approved"         => {},
    "rejected"         => {}
  }.freeze

  belongs_to :card_transaction
  belongs_to :submitter, class_name: "User"
  belongs_to :applied_rule, class_name: "ApprovalRule", optional: true
  has_many :approval_steps, -> { order(:position) }, dependent: :destroy

  validates :category, inclusion: { in: CATEGORIES }
  validates :description, presence: true
  validates :state, inclusion: { in: STATES }

  delegate :amount_clp, to: :card_transaction

  # Estado siguiente, o nil si la transición no existe. `last_step` solo importa para "approve".
  def self.next_state(state, event, last_step: false)
    target = TRANSITIONS.fetch(state, {})[event]
    return target unless target.is_a?(Array)
    last_step ? target.last : target.first
  end

  def current_step = approval_steps.find(&:pending?)
  def final? = state.in?(%w[approved rejected])
end
