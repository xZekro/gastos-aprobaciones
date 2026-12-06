require "rails_helper"

RSpec.describe Expense do
  EVENTS = %w[submit approve reject request_info].freeze

  # Matriz completa estado × evento: solo las transiciones declaradas son posibles.
  VALID = {
    [ "draft", "submit" ] => "pending_approval",
    [ "needs_info", "submit" ] => "pending_approval",
    [ "pending_approval", "reject" ] => "rejected",
    [ "pending_approval", "request_info" ] => "needs_info"
  }.freeze

  Expense::STATES.product(EVENTS).each do |state, event|
    next if state == "pending_approval" && event == "approve"
    expected = VALID[[ state, event ]]
    it "#{state} + #{event} → #{expected || 'imposible'}" do
      expect(described_class.next_state(state, event)).to eq(expected)
    end
  end

  it "approve con pasos pendientes sigue en pending_approval; si es el último queda approved" do
    expect(described_class.next_state("pending_approval", "approve", last_step: false)).to eq("pending_approval")
    expect(described_class.next_state("pending_approval", "approve", last_step: true)).to eq("approved")
  end

  it "los estados finales no aceptan ningún evento" do
    %w[approved rejected].each { |s| EVENTS.each { |e| expect(described_class.next_state(s, e)).to be_nil } }
  end
end
