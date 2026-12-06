module Expenses
  # Envía (o reenvía tras un pedido de información) un gasto: elige la regla,
  # guarda una copia de ella y crea los pasos desde cero. Todo en una transacción.
  class Submit
    FALLBACK_STEPS = %w[finance].freeze

    def self.call(**args) = new(**args).call

    def initialize(expense:, actor:)
      @expense, @actor = expense, actor
    end

    def call
      Expense.transaction do
        @expense.lock!
        raise ApiError.forbidden unless @expense.submitter_id == @actor.id
        raise ApiError.invalid_transition unless Expense.next_state(@expense.state, "submit")

        previous = @expense.approval_steps.map { |s| step_data(s) }
        @expense.approval_steps.destroy_all
        rule = ApprovalRules::Match.call(amount: @expense.amount_clp, category: @expense.category, rules: ApprovalRule.active.to_a)
        roles = rule ? rule.steps : FALLBACK_STEPS
        steps = build_steps(roles)

        @expense.update!(state: Expense.next_state(@expense.state, "submit"), applied_rule: rule,
                         rule_snapshot: rule&.snapshot || { "name" => "Sin regla: va a finanzas", "steps" => FALLBACK_STEPS },
                         submitted_at: Time.current, decided_at: nil)
        AuditEvent.record!(actor: @actor, action: "expense.submitted", subject: @expense,
                           data: { rule: @expense.rule_snapshot, steps: steps.map { |s| step_data(s) }, previous_steps: previous })
        @expense.reload
      end
    end

    private

    # La jefatura no existe o es quien rinde → el paso pasa a finanzas. Pasos de finanzas consecutivos se funden en uno.
    def build_steps(roles)
      resolved = roles.map do |role|
        manager = @expense.submitter.manager
        role == "manager" && manager && manager.id != @expense.submitter_id ? [ "manager", manager ] : [ "finance", nil ]
      end
      resolved = resolved.each_with_object([]) { |r, acc| acc << r unless acc.last && acc.last[0] == "finance" && r[0] == "finance" }
      resolved.each_with_index.map do |(role, approver), i|
        @expense.approval_steps.create!(position: i + 1, approver_role: role, approver: approver)
      end
    end

    def step_data(s) = s.slice(:position, :approver_role, :approver_id, :status, :comment)
  end
end
