require "rails_helper"

RSpec.describe "flujo de aprobación (servicios)" do
  before do
    standard_world
    ApprovalRule.create!(name: "Menores", priority: 1, max_amount_clp: 100_000, steps: %w[manager])
    ApprovalRule.create!(name: "Altos", priority: 2, min_amount_clp: 100_000, steps: %w[manager finance])
  end

  def draft(amount, category: "other", submitter: @emp, card: @card)
    create(:expense, card_transaction: make_tx(amount, card: card), submitter: submitter, category: category)
  end
  def submit(e, actor = e.submitter) = Expenses::Submit.call(expense: e, actor: actor)
  def decide(e, actor, event, comment: nil, lv: nil)
    Expenses::Decide.call(expense: Expense.find(e.id), actor: actor, event: event, lock_version: lv || Expense.find(e.id).lock_version, comment: comment)
  end

  describe Expenses::Submit do
    it "crea los pasos según la regla y guarda una copia de ella" do
      e = submit(draft(150_000))
      expect(e.state).to eq("pending_approval")
      expect(e.approval_steps.map { |s| [ s.position, s.approver_role ] }).to eq([ [ 1, "manager" ], [ 2, "finance" ] ])
      expect(e.approval_steps.first.approver).to eq(@boss)
      expect(e.rule_snapshot["name"]).to eq("Altos")
      expect(AuditEvent.where(action: "expense.submitted", subject_id: e.id).count).to eq(1)
    end

    it "sin regla aplicable va a finanzas" do
      ApprovalRule.delete_all
      e = submit(draft(10))
      expect(e.approval_steps.map(&:approver_role)).to eq(%w[finance])
    end

    it "si quien rinde no tiene jefatura, el paso de jefatura pasa a finanzas (y se funden los consecutivos)" do
      loner = create(:user)
      e = submit(draft(150_000, submitter: loner, card: create(:card, user: loner)))
      expect(e.approval_steps.map(&:approver_role)).to eq(%w[finance])
    end

    it "no deja que otra persona envíe el gasto" do
      expect { submit(draft(10), @fin) }.to raise_error(ApiError) { |err| expect(err.code).to eq("forbidden") }
    end

    it "no deja enviar dos veces" do
      e = submit(draft(10))
      expect { submit(e) }.to raise_error(ApiError) { |err| expect(err.code).to eq("invalid_transition") }
    end

    it "los cambios de reglas posteriores no afectan a un gasto en curso (snapshot)" do
      e = submit(draft(150_000))
      ApprovalRule.update_all(steps: %w[finance])
      expect(e.reload.rule_snapshot["steps"]).to eq(%w[manager finance])
      expect(e.approval_steps.count).to eq(2)
    end
  end

  describe Expenses::Decide do
    it "avanza paso a paso y cierra en el último" do
      e = submit(draft(150_000))
      e = decide(e, @boss, "approve")
      expect(e.state).to eq("pending_approval")
      e = decide(e, @fin, "approve")
      expect(e.state).to eq("approved")
      expect(e.decided_at).to be_present
      expect(AuditEvent.where(subject_id: e.id).pluck(:action)).to eq(%w[expense.submitted expense.approve expense.approve])
    end

    it "rechaza con comentario y deja un evento" do
      e = decide(submit(draft(10)), @boss, "reject", comment: "No corresponde")
      expect(e.state).to eq("rejected")
      expect(e.approval_steps.first.comment).to eq("No corresponde")
    end

    %w[reject request_info].each do |ev|
      it "#{ev} sin comentario es 422" do
        e = submit(draft(10))
        expect { decide(e, @boss, ev, comment: "  ") }.to raise_error(ApiError) { |err|
          expect([ err.code, err.status ]).to eq([ "comment_required", :unprocessable_entity ]) }
        expect(e.reload.state).to eq("pending_approval")
      end
    end

    it "tras pedir información, quien rinde reenvía y los pasos parten de cero" do
      e = submit(draft(150_000))
      e = decide(e, @boss, "approve")
      e = decide(e, @fin, "request_info", comment: "Falta detalle")
      expect(e.state).to eq("needs_info")
      e = submit(e)
      expect(e.state).to eq("pending_approval")
      expect(e.approval_steps.map(&:status)).to eq(%w[pending pending])
      ev = AuditEvent.where(action: "expense.submitted", subject_id: e.id).order(:id).last
      expect(ev.data["previous_steps"].size).to eq(2)  # lo anterior queda en la bitácora
    end

    it "nadie aprueba su propio gasto, ni siquiera finanzas" do
      fin_card = create(:card, user: @fin)
      e = submit(draft(10, submitter: @fin, card: fin_card))
      expect(e.approval_steps.map(&:approver_role)).to eq(%w[finance])
      expect { decide(e, @fin, "approve") }.to raise_error(ApiError) { |err| expect(err.code).to eq("forbidden") }
      other = create(:user, :finance)
      expect(decide(e, other, "approve").state).to eq("approved")  # otra persona de finanzas sí puede
    end

    it "administración puede decidir pasos de finanzas (respaldo)" do
      admin = create(:user, :admin)
      e = decide(submit(draft(150_000)), @boss, "approve")
      expect(decide(e, admin, "approve").state).to eq("approved")
    end

    it "un empleado sin relación o la jefatura equivocada no decide" do
      e = submit(draft(10))
      stranger = create(:user)
      expect { decide(e, stranger, "approve") }.to raise_error(ApiError) { |err| expect(err.code).to eq("forbidden") }
      expect { decide(e, @fin, "approve") }.to raise_error(ApiError) { |err| expect(err.code).to eq("forbidden") }  # el paso es de jefatura
    end

    it "con lock_version vieja responde 409 y no cambia nada" do
      e = submit(draft(150_000))
      old = e.lock_version
      decide(e, @boss, "approve")
      expect { decide(e, @fin, "approve", lv: old) }.to raise_error(ApiError) { |err|
        expect([ err.code, err.status ]).to eq([ "stale_record", :conflict ]) }
      expect(Expense.find(e.id).state).to eq("pending_approval")
    end

    it "no se puede decidir un gasto ya cerrado" do
      e = decide(submit(draft(10)), @boss, "approve")
      expect { decide(e, @boss, "approve") }.to raise_error(ApiError) { |err| expect(err.code).to eq("invalid_transition") }
    end
  end
end
