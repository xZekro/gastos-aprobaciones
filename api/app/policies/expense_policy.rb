# Quién puede hacer qué con un gasto. Una sola clase, legible completa.
class ExpensePolicy
  def initialize(user, expense)
    @user, @expense = user, expense
  end

  def show?
    return false unless @user
    @user.finance? || own? || @expense.submitter.manager_id == @user.id || approver_of_any_step?
  end

  # Quien rinde (o un borrador / pedido de información propio) puede enviar.
  def submit?
    own? && @expense.state.in?(%w[draft needs_info])
  end

  # Decide el paso actual: nunca el propio gasto.
  def decide?
    return false unless @user && @expense.state == "pending_approval" && !own?
    step = @expense.current_step
    return false unless step
    step.approver_role == "finance" ? @user.finance? : step.approver_id == @user.id
  end

  def can
    { submit: submit?, approve: decide?, reject: decide?, request_info: decide? }
  end

  private

  def own? = @expense.submitter_id == @user&.id
  def approver_of_any_step? = @expense.approval_steps.any? { |s| s.approver_id == @user.id }
end
