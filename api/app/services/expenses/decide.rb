module Expenses
  # Aprueba, rechaza o pide información sobre el paso actual de un gasto.
  # lock! evita la carrera dentro del servidor; lock_version detecta que quien decide miraba una pantalla vieja.
  class Decide
    EVENTS = %w[approve reject request_info].freeze
    STEP_STATUS = { "approve" => "approved", "reject" => "rejected", "request_info" => "info_requested" }.freeze

    def self.call(**args) = new(**args).call

    def initialize(expense:, actor:, event:, lock_version:, comment: nil)
      @expense, @actor, @event, @lock_version, @comment = expense, actor, event.to_s, lock_version, comment.to_s.strip
    end

    def call
      raise ApiError.invalid("Falta la versión del gasto (lock_version).", code: "lock_version_required") if @lock_version.nil?
      raise ApiError.invalid_transition unless EVENTS.include?(@event)

      Expense.transaction do
        @expense.lock!
        raise ApiError.stale if @expense.lock_version != @lock_version.to_i
        raise ApiError.invalid_transition unless Expense.next_state(@expense.state, @event)
        raise ApiError.forbidden unless ExpensePolicy.new(@actor, @expense).decide?
        if @event != "approve" && @comment.empty?
          raise ApiError.invalid("Debes escribir un comentario.", code: "comment_required")
        end

        step = @expense.current_step
        step.update!(status: STEP_STATUS.fetch(@event), decided_by: @actor, decided_at: Time.current, comment: @comment.presence)
        last = @expense.approval_steps.reload.none?(&:pending?)
        new_state = Expense.next_state(@expense.state, @event, last_step: last)
        # updated_at siempre cambia: así lock_version sube aunque el estado se mantenga (aprobación intermedia).
        @expense.update!(state: new_state, updated_at: Time.current, decided_at: (new_state.in?(%w[approved rejected]) ? Time.current : nil))
        AuditEvent.record!(actor: @actor, action: "expense.#{@event}", subject: @expense,
                           data: { step_position: step.position, approver_role: step.approver_role, comment: @comment.presence, from: "pending_approval", to: new_state })
        @expense.reload
      end
    end
  end
end
