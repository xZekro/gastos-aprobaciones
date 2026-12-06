require "rails_helper"

RSpec.describe ExpensePolicy do
  before { standard_world; ApprovalRule.create!(name: "Altos", priority: 1, steps: %w[manager finance]) }
  let(:expense) { Expenses::Submit.call(expense: create(:expense, card_transaction: make_tx(10), submitter: @emp), actor: @emp) }

  it "solo la jefatura decide el paso de jefatura" do
    expect(described_class.new(@boss, expense).decide?).to be true
    expect(described_class.new(@fin, expense).decide?).to be false
    expect(described_class.new(@emp, expense).decide?).to be false
  end

  it "quien rinde no decide, aunque sea jefatura de otra persona" do
    expect(described_class.new(@emp, expense).can.values).to all(be(false))
  end

  it "ven el gasto: quien rinde, su jefatura y finanzas; no un tercero" do
    expect([ @emp, @boss, @fin ].map { |u| described_class.new(u, expense).show? }).to all(be true)
    expect(described_class.new(create(:user), expense).show?).to be false
  end
end
