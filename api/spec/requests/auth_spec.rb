require "rails_helper"

RSpec.describe "autenticación" do
  let!(:user) { create(:user, email: "ana@ejemplo.cl") }

  it "POST /api/session con credenciales válidas devuelve token (201)" do
    post "/api/session", params: { email: "ANA@ejemplo.cl ", password: "demo1234" }
    expect(response).to have_http_status(:created)
    expect(json["token"]).to be_present
    expect(json["user"]).to include("email" => "ana@ejemplo.cl", "role" => "employee")
  end

  it "credenciales incorrectas → 401 con mensaje en español" do
    post "/api/session", params: { email: "ana@ejemplo.cl", password: "mala" }
    expect(response).to have_http_status(:unauthorized)
    expect(json["error"]).to include("code" => "invalid_credentials", "message" => "Correo o contraseña incorrectos.")
  end

  it "GET /api/me sin token → 401" do
    get "/api/me"
    expect(response).to have_http_status(:unauthorized)
    expect(json["error"]["code"]).to eq("unauthorized")
  end

  it "GET /api/me con token → 200" do
    get "/api/me", headers: auth_headers(user)
    expect(response).to have_http_status(:ok)
    expect(json["name"]).to eq(user.name)
  end

  it "DELETE /api/session cierra la sesión y el token deja de servir" do
    h = auth_headers(user)
    delete "/api/session", headers: h
    expect(response).to have_http_status(:no_content)
    get "/api/me", headers: h
    expect(response).to have_http_status(:unauthorized)
  end
end
