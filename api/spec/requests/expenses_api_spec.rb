require "rails_helper"

RSpec.describe "API de gastos" do
  before do
    standard_world
    ApprovalRule.create!(name: "Menores", priority: 1, max_amount_clp: 100_000, steps: %w[manager])
    ApprovalRule.create!(name: "Altos", priority: 2, min_amount_clp: 100_000, steps: %w[manager finance])
  end
  let(:emp_h) { auth_headers(@emp) }
  let(:boss_h) { auth_headers(@boss) }
  let(:fin_h) { auth_headers(@fin) }

  def create_and_submit(amount)
    tx = make_tx(amount)
    post "/api/expenses", params: { card_transaction_id: tx.id, category: "travel", description: "Viaje" }, headers: emp_h
    id = json["id"]
    post "/api/expenses/#{id}/submit", headers: emp_h
    id
  end

  describe "tarjetas y transacciones" do
    it "GET /api/cards lista solo mis tarjetas" do
      create(:card)  # de otra persona
      get "/api/cards", headers: emp_h
      expect(json.map { |c| c["last4"] }).to eq([ @card.last4 ])
    end

    it "GET /api/card_transactions?unreported=true excluye las ya rendidas" do
      a, b = make_tx(1000), make_tx(2000)
      create(:expense, card_transaction: a, submitter: @emp)
      get "/api/card_transactions?unreported=true", headers: emp_h
      expect(json.map { |t| t["id"] }).to eq([ b.id ])
    end

    it "POST simulate crea una compra ficticia (modo demo)" do
      post "/api/card_transactions/simulate", params: { amount_clp: 12_345 }, headers: emp_h
      expect(response).to have_http_status(:created)
      expect(json["amount_clp"]).to eq(12_345)
    end

    it "POST simulate está prohibido si el modo demo está apagado" do
      allow(Rails.configuration.x).to receive(:demo_mode).and_return(false)
      post "/api/card_transactions/simulate", headers: emp_h
      expect(response).to have_http_status(:forbidden)
    end
  end

  describe "POST /api/expenses" do
    it "crea un borrador (201)" do
      tx = make_tx(30_000)
      post "/api/expenses", params: { card_transaction_id: tx.id, category: "meals", description: "Almuerzo" }, headers: emp_h
      expect(response).to have_http_status(:created)
      expect(json).to include("state" => "draft", "amount_clp" => 30_000)
      expect(json["can"]).to include("submit" => true, "approve" => false)
    end

    it "categoría inválida → 422" do
      post "/api/expenses", params: { card_transaction_id: make_tx(1).id, category: "yates", description: "x" }, headers: emp_h
      expect(response).to have_http_status(:unprocessable_entity)
    end

    it "no se puede rendir la transacción de otra persona (404)" do
      other_tx = create(:card_transaction)
      post "/api/expenses", params: { card_transaction_id: other_tx.id, category: "meals", description: "x" }, headers: emp_h
      expect(response).to have_http_status(:not_found)
    end

    it "no se puede rendir dos veces la misma compra (422)" do
      tx = make_tx(5000)
      2.times { post "/api/expenses", params: { card_transaction_id: tx.id, category: "meals", description: "x" }, headers: emp_h }
      expect(response).to have_http_status(:unprocessable_entity)
      expect(json["error"]["code"]).to eq("already_reported")
    end
  end

  describe "flujo completo" do
    it "colaborador rinde → jefatura aprueba → finanzas aprueba → aprobado" do
      id = create_and_submit(150_000)
      get "/api/approvals/inbox", headers: boss_h
      expect(json.map { |e| e["id"] }).to eq([ id ])
      get "/api/approvals/inbox", headers: fin_h
      expect(json).to be_empty                       # aún no es su turno

      get "/api/expenses/#{id}", headers: boss_h
      lv = json["lock_version"]
      expect(json["can"]).to include("approve" => true)
      post "/api/expenses/#{id}/approve", params: { lock_version: lv }, headers: boss_h
      expect(response).to have_http_status(:ok)
      expect(json["state"]).to eq("pending_approval")

      get "/api/approvals/inbox", headers: fin_h
      expect(json.map { |e| e["id"] }).to eq([ id ])
      post "/api/expenses/#{id}/approve", params: { lock_version: json.first["lock_version"] }, headers: fin_h
      expect(json["state"]).to eq("approved")
      expect(json["timeline"].map { |t| t["action"] }).to eq(%w[expense.created expense.submitted expense.approve expense.approve])
      expect(json["steps"].map { |s| s["status"] }).to eq(%w[approved approved])
    end

    it "GET /api/expenses/:id incluye regla, pasos y 'can'" do
      id = create_and_submit(150_000)
      get "/api/expenses/#{id}", headers: emp_h
      expect(json["rule"]).to eq("name" => "Altos", "steps" => %w[manager finance])
      expect(json["can"]).to eq("submit" => false, "approve" => false, "reject" => false, "request_info" => false)
    end

    it "el colaborador no puede aprobar su propio gasto (403)" do
      id = create_and_submit(10_000)
      post "/api/expenses/#{id}/approve", params: { lock_version: 99 }, headers: emp_h
      expect(response).to have_http_status(:conflict).or have_http_status(:forbidden)
      get "/api/expenses/#{id}", headers: emp_h
      post "/api/expenses/#{id}/approve", params: { lock_version: json["lock_version"] }, headers: emp_h
      expect(response).to have_http_status(:forbidden)
    end

    it "reject sin comentario → 422 con mensaje en español" do
      id = create_and_submit(10_000)
      get "/api/expenses/#{id}", headers: boss_h
      post "/api/expenses/#{id}/reject", params: { lock_version: json["lock_version"] }, headers: boss_h
      expect(response).to have_http_status(:unprocessable_entity)
      expect(json["error"]).to include("code" => "comment_required", "message" => "Debes escribir un comentario.")
    end

    it "lock_version vieja → 409 con mensaje claro" do
      id = create_and_submit(150_000)
      get "/api/expenses/#{id}", headers: boss_h
      old = json["lock_version"]
      post "/api/expenses/#{id}/approve", params: { lock_version: old }, headers: boss_h
      post "/api/expenses/#{id}/approve", params: { lock_version: old }, headers: fin_h
      expect(response).to have_http_status(:conflict)
      expect(json["error"]["message"]).to eq("Este gasto ya fue decidido por otra persona. Recarga para ver el estado actual.")
    end

    it "un tercero no ve el gasto (403)" do
      id = create_and_submit(10_000)
      get "/api/expenses/#{id}", headers: auth_headers(create(:user))
      expect(response).to have_http_status(:forbidden)
    end

    it "GET /api/expenses: colaborador ve los suyos, finanzas todos; filtra por estado" do
      id = create_and_submit(10_000)
      get "/api/expenses", headers: emp_h
      expect(json.map { |e| e["id"] }).to eq([ id ])
      get "/api/expenses?state=approved", headers: fin_h
      expect(json).to be_empty
      get "/api/expenses", headers: fin_h
      expect(json.size).to eq(1)
    end

    it "una compra rechazada vuelve a quedar sin rendir" do
      id = create_and_submit(10_000)
      get "/api/expenses/#{id}", headers: boss_h
      post "/api/expenses/#{id}/reject", params: { lock_version: json["lock_version"], comment: "No" }, headers: boss_h
      get "/api/card_transactions?unreported=true", headers: emp_h
      expect(json.size).to eq(1)
    end

    it "enviar dos veces → 409 invalid_transition" do
      id = create_and_submit(10_000)
      post "/api/expenses/#{id}/submit", headers: emp_h
      expect(response).to have_http_status(:conflict)
      expect(json["error"]["code"]).to eq("invalid_transition")
    end
  end
end
