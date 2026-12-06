require "rails_helper"

RSpec.describe ApprovalRules::Match do
  R = Struct.new(:priority, :category, :min_amount_clp, :max_amount_clp, :active, :name, keyword_init: true)

  let(:rules) do
    [ R.new(name: "viajes", priority: 1, category: "travel", min_amount_clp: 150_000, max_amount_clp: nil, active: true),
     R.new(name: "menores", priority: 2, category: nil, min_amount_clp: 0, max_amount_clp: 50_000, active: true),
     R.new(name: "medios", priority: 3, category: nil, min_amount_clp: 50_000, max_amount_clp: 500_000, active: true),
     R.new(name: "altos", priority: 4, category: nil, min_amount_clp: 500_000, max_amount_clp: nil, active: true),
     R.new(name: "inactiva", priority: 0, category: nil, min_amount_clp: 0, max_amount_clp: nil, active: false) ]
  end

  # [monto, categoría, nombre esperado]
  [
    [ 0, "other", "menores" ],
    [ 49_999, "other", "menores" ],
    [ 50_000, "other", "medios" ],          # mínimo inclusivo
    [ 499_999, "other", "medios" ],
    [ 500_000, "other", "altos" ],          # el máximo de la anterior es exclusivo
    [ 9_000_000, "meals", "altos" ],
    [ 149_999, "travel", "medios" ],
    [ 150_000, "travel", "viajes" ],        # borde exacto del mínimo
    [ 150_000, "meals", "medios" ],         # la regla de viajes no aplica a otra categoría
    [ 600_000, "travel", "viajes" ],        # gana la de menor número de prioridad
    [ 1, "software", "menores" ],
    [ 75_000, "supplies", "medios" ]
  ].each do |amount, cat, expected|
    it "$#{amount} en #{cat} → #{expected}" do
      expect(described_class.call(amount: amount, category: cat, rules: rules).name).to eq(expected)
    end
  end

  it "ignora reglas inactivas aunque tengan mejor prioridad" do
    expect(described_class.call(amount: 10, category: "other", rules: rules).name).not_to eq("inactiva")
  end

  it "devuelve nil si ninguna calza" do
    expect(described_class.call(amount: 10, category: "other", rules: [ rules[0] ])).to be_nil
  end

  it "con las reglas de seed siempre hay una regla para cualquier monto y categoría" do
    load Rails.root.join("db/seeds.rb") if ApprovalRule.count.zero?
    seeded = ApprovalRule.active.to_a
    Expense::CATEGORIES.each do |cat|
      [ 0, 1, 49_999, 50_000, 149_999, 150_000, 499_999, 500_000, 10**9 ].each do |amt|
        expect(described_class.call(amount: amt, category: cat, rules: seeded)).not_to be_nil, "sin regla para #{amt} #{cat}"
      end
    end
  end
end
