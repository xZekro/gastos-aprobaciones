require "rails_helper"

# La base de datos debe rechazar datos malos aunque falle la aplicación.
RSpec.describe "restricciones de la base de datos" do
  def insert_fails(&blk) = expect(&blk).to raise_error(ActiveRecord::StatementInvalid)

  it "rechaza last4 que no son 4 dígitos" do
    card = create(:card)
    insert_fails { card.update_column(:last4, "12a4") }
  end

  it "rechaza external_ref repetido" do
    tx = create(:card_transaction)
    dup = build(:card_transaction, card: tx.card, external_ref: tx.external_ref)
    expect(dup).not_to be_valid
    expect { dup.save!(validate: false) }.to raise_error(ActiveRecord::RecordNotUnique)
  end

  it "rechaza monto no positivo" do
    tx = create(:card_transaction)
    insert_fails { tx.update_column(:amount_clp, 0) }
  end

  it "rechaza regla con mínimo igual al máximo (rango vacío)" do
    r = create(:approval_rule)
    insert_fails { r.update_columns(min_amount_clp: 100, max_amount_clp: 100) }
  end

  it "rechaza dos reglas activas con la misma prioridad, pero no una inactiva" do
    create(:approval_rule, priority: 5)
    dup = build(:approval_rule, priority: 5)
    expect { dup.save!(validate: false) }.to raise_error(ActiveRecord::RecordNotUnique)
    expect(create(:approval_rule, priority: 5, active: false)).to be_persisted
  end

  it "rechaza pasos de regla desconocidos" do
    r = create(:approval_rule)
    insert_fails { r.update_column(:steps, %w[ceo]) }
  end

  it "rechaza un usuario que es su propia jefatura" do
    u = create(:user)
    insert_fails { u.update_column(:manager_id, u.id) }
  end

  it "no permite dos gastos vigentes de la misma transacción, pero sí tras un rechazo" do
    tx = make_expense_tx = create(:card_transaction)
    first = create(:expense, card_transaction: tx)
    expect { build(:expense, card_transaction: tx).save!(validate: false) }.to raise_error(ActiveRecord::RecordNotUnique)
    first.update_column(:state, "rejected")
    expect(create(:expense, card_transaction: tx)).to be_persisted
  end

  describe AuditEvent do
    it "no se edita ni se borra" do
      ev = AuditEvent.record!(actor: nil, action: "x", subject: create(:user))
      expect { ev.update!(action: "y") }.to raise_error(ActiveRecord::ReadOnlyRecord)
      expect { ev.destroy }.to raise_error(ActiveRecord::ReadOnlyRecord)
    end
  end
end
