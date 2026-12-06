module ApprovalRules
  # Función pura: elige la regla que aplica a un monto y categoría. No toca la base de datos.
  # Primera regla activa según prioridad. Rango: mínimo inclusivo, máximo exclusivo.
  # Si ninguna calza devuelve nil y quien llama deriva a finanzas.
  class Match
    def self.call(amount:, category:, rules:)
      rules.select { |r| r.active }.sort_by(&:priority).find { |r| applies?(r, amount, category) }
    end

    def self.applies?(rule, amount, category)
      (rule.category.nil? || rule.category == category) &&
        amount >= rule.min_amount_clp &&
        (rule.max_amount_clp.nil? || amount < rule.max_amount_clp)
    end
  end
end
