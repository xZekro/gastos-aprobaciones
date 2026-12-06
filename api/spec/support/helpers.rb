module ApiHelpers
  def auth_headers(user)
    { "Authorization" => "Bearer #{user.sessions.create!.token}" }
  end

  def json = JSON.parse(response.body)

  # Escenario estándar: Diego rinde, Camila es su jefatura, Paula es de finanzas.
  def standard_world
    @boss = create(:user, name: "Camila")
    @emp = create(:user, name: "Diego", manager: @boss)
    @fin = create(:user, :finance, name: "Paula")
    @card = create(:card, user: @emp)
  end

  def make_tx(amount, card: @card) = create(:card_transaction, card: card, amount_clp: amount)
end
RSpec.configure do |c|
  c.include FactoryBot::Syntax::Methods
  c.include ApiHelpers
  c.include ActiveSupport::Testing::TimeHelpers
end
