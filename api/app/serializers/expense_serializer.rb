class ExpenseSerializer
  def self.summary(e)
    tx = e.card_transaction
    { id: e.id, state: e.state, lock_version: e.lock_version, category: e.category, description: e.description,
      amount_clp: tx.amount_clp, merchant_name: tx.merchant_name, occurred_at: tx.occurred_at,
      card: { nickname: tx.card.nickname, last4: tx.card.last4 },
      submitter: { id: e.submitter_id, name: e.submitter.name }, submitted_at: e.submitted_at }
  end

  def self.detail(e, user)
    summary(e).merge(
      rule: e.rule_snapshot && { name: e.rule_snapshot["name"], steps: e.rule_snapshot["steps"] },
      steps: e.approval_steps.map { |s| step(s) },
      timeline: timeline(e),
      can: ExpensePolicy.new(user, e).can
    )
  end

  def self.step(s)
    { position: s.position, approver_role: s.approver_role, approver: s.approver&.name,
      status: s.status, decided_by: s.decided_by&.name, decided_at: s.decided_at, comment: s.comment }
  end

  def self.timeline(e)
    AuditEvent.where(subject_type: "Expense", subject_id: e.id).includes(:actor).order(:created_at, :id).map do |ev|
      { at: ev.created_at, action: ev.action, actor: ev.actor&.name, comment: ev.data["comment"] }
    end
  end
end
