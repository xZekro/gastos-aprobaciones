# Datos ficticios y deterministas. Contraseña de todos los usuarios de prueba: demo1234
pw = "demo1234"
mk = ->(email, name, role, manager = nil) {
  User.find_or_create_by!(email: email) { |u| u.name = name; u.role = role; u.manager = manager; u.password = pw }
}

camila  = mk.("camila.rojas@ejemplo.cl", "Camila Rojas (ficticia)", "employee")
joaquin = mk.("joaquin.perez@ejemplo.cl", "Joaquín Pérez (ficticio)", "employee")
diego   = mk.("diego.soto@ejemplo.cl", "Diego Soto (ficticio)", "employee", camila)
valen   = mk.("valentina.mora@ejemplo.cl", "Valentina Mora (ficticia)", "employee", joaquin)
mk.("paula.finanzas@ejemplo.cl", "Paula Vega (finanzas, ficticia)", "finance")
mk.("marcos.finanzas@ejemplo.cl", "Marcos Díaz (finanzas, ficticio)", "finance")
mk.("admin@ejemplo.cl", "Admin Demo (ficticio)", "admin")

[
  [ 1, "Viajes sobre $150.000", "travel", 150_000, nil, %w[manager finance] ],
  [ 2, "Gastos menores a $50.000", nil, 0, 50_000, %w[manager] ],
  [ 3, "Gastos de $50.000 a $499.999", nil, 50_000, 500_000, %w[manager] ],
  [ 4, "Gastos desde $500.000", nil, 500_000, nil, %w[manager finance] ]
].each do |prio, name, cat, min, max, steps|
  ApprovalRule.find_or_create_by!(priority: prio) { |r| r.name = name; r.category = cat; r.min_amount_clp = min; r.max_amount_clp = max; r.steps = steps }
end

cards = {
  diego => [ [ "Ventas", "4821" ], [ "Gastos menores", "1034" ] ],
  valen => [ [ "Marketing", "7710" ], [ "Eventos", "2299" ] ]
}
cards.each { |u, list| list.each { |nick, l4| Card.find_or_create_by!(user: u, last4: l4) { |c| c.nickname = nick } } }

txs = [
  [ "Aerolínea Cielo Austral (ficticia)", 184_500 ], [ "Restaurante La Pérgola (ficticio)", 32_900 ],
  [ "Software Nube Chica SpA (ficticia)", 89_990 ], [ "Hotel Los Aromos (ficticio)", 520_000 ],
  [ "Librería El Cuaderno (ficticia)", 14_500 ], [ "Taxi Rápido Ltda. (ficticia)", 22_000 ],
  [ "Imprenta Del Sur (ficticia)", 275_000 ], [ "Café Plaza (ficticio)", 8_900 ],
  [ "Agencia de Eventos Brújula (ficticia)", 1_250_000 ], [ "Estacionamiento Centro (ficticio)", 6_500 ]
]
all_cards = Card.order(:id).to_a
txs.each_with_index do |(merchant, amount), i|
  card = all_cards[i % all_cards.size]
  CardTransaction.find_or_create_by!(external_ref: "seed-%03d" % (i + 1)) do |t|
    t.card = card; t.merchant_name = merchant; t.amount_clp = amount; t.occurred_at = Time.zone.local(2026, 11, 1 + i, 12, 0)
  end
end
puts "Seed listo: #{User.count} usuarios, #{Card.count} tarjetas, #{CardTransaction.count} transacciones, #{ApprovalRule.count} reglas."
