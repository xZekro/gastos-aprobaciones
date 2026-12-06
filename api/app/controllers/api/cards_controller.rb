module Api
  class CardsController < ApplicationController
    def index
      cards = current_user.cards.order(:id)
      render json: cards.map { |c| { id: c.id, nickname: c.nickname, last4: c.last4, status: c.status } }
    end
  end
end
