module Api
  class ExpensesController < ApplicationController
    INCLUDES = [ :submitter, { card_transaction: :card } ].freeze

    def index
      scope = current_user.finance? ? Expense.all : Expense.where(submitter_id: current_user.id)
      scope = scope.where(state: params[:state]) if params[:state].present?
      render json: scope.includes(*INCLUDES).order(id: :desc).map { |e| ExpenseSerializer.summary(e) }
    end

    def show
      expense = load_expense
      raise ApiError.forbidden unless ExpensePolicy.new(current_user, expense).show?
      render json: ExpenseSerializer.detail(expense, current_user)
    end

    def create
      tx = CardTransaction.where(card_id: current_user.cards.select(:id)).find(params[:card_transaction_id])
      expense = Expense.new(card_transaction: tx, submitter: current_user, category: params[:category], description: params[:description].to_s.strip)
      expense.save!
      AuditEvent.record!(actor: current_user, action: "expense.created", subject: expense, data: { card_transaction_id: tx.id })
      render json: ExpenseSerializer.detail(load_expense(expense.id), current_user), status: :created
    rescue ActiveRecord::RecordNotUnique
      render_error("already_reported", "Esta compra ya fue rendida.", :unprocessable_entity)
    end

    def submit
      expense = Expenses::Submit.call(expense: Expense.find(params[:id]), actor: current_user)
      render json: ExpenseSerializer.detail(load_expense(expense.id), current_user)
    end

    %w[approve reject request_info].each do |event|
      define_method(event) do
        expense = Expense.find(params[:id])
        raise ApiError.forbidden unless ExpensePolicy.new(current_user, expense).show?
        Expenses::Decide.call(expense: expense, actor: current_user, event: event, lock_version: params[:lock_version], comment: params[:comment])
        render json: ExpenseSerializer.detail(load_expense(expense.id), current_user)
      end
    end

    private

    def load_expense(id = params[:id])
      Expense.includes(*INCLUDES, approval_steps: %i[approver decided_by]).find(id)
    end
  end
end
