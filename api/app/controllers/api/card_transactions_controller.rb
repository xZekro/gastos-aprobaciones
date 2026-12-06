module Api
  class CardTransactionsController < ApplicationController
    MERCHANTS = [ "Aerolínea Cielo Austral (ficticia)", "Restaurante La Pérgola (ficticio)", "Software Nube Chica SpA (ficticia)",
                 "Librería El Cuaderno (ficticia)", "Hotel Los Aromos (ficticio)" ].freeze

    def index
      scope = CardTransaction.where(card_id: current_user.cards.select(:id)).includes(:card).order(occurred_at: :desc, id: :desc)
      scope = scope.unreported if params[:unreported] == "true"
      render json: scope.map { |t| serialize(t) }
    end

    # Solo en modo demo: crea una compra ficticia en la primera tarjeta activa.
    def simulate
      return render_error("demo_disabled", "El modo demo está desactivado.", :forbidden) unless Rails.configuration.x.demo_mode
      card = current_user.cards.find_by!(status: "active")
      amount = params[:amount_clp].present? ? params[:amount_clp].to_i : [ 45_000, 89_900, 184_500, 520_000, 1_250_000 ].sample
      tx = card.card_transactions.create!(merchant_name: params[:merchant_name].presence || MERCHANTS.sample, amount_clp: amount,
                                          occurred_at: Time.current, external_ref: "demo-#{SecureRandom.hex(6)}")
      render json: serialize(tx), status: :created
    end

    private

    def serialize(t)
      { id: t.id, merchant_name: t.merchant_name, amount_clp: t.amount_clp, occurred_at: t.occurred_at,
        card: { nickname: t.card.nickname, last4: t.card.last4 } }
    end
  end
end
