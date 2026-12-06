module Api
  class ApprovalsController < ApplicationController
    def inbox
      expenses = Expense.where(state: "pending_approval").includes(:submitter, { card_transaction: :card }, :approval_steps)
                        .order(:submitted_at).select { |e| ExpensePolicy.new(current_user, e).decide? }
      render json: expenses.map { |e| ExpenseSerializer.summary(e) }
    end
  end
end
