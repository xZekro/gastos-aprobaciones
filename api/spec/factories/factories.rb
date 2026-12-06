FactoryBot.define do
  factory :user do
    sequence(:email) { |n| "usuario#{n}@ejemplo.cl" }
    name { "Usuario Ficticio" }
    password { "demo1234" }
    role { "employee" }
    trait(:finance) { role { "finance" } }
    trait(:admin) { role { "admin" } }
  end

  factory :card do
    user
    nickname { "Ventas" }
    sequence(:last4) { |n| format("%04d", n) }
  end

  factory :card_transaction do
    card
    merchant_name { "Comercio Ficticio" }
    amount_clp { 30_000 }
    occurred_at { Time.current }
    sequence(:external_ref) { |n| "ref-#{n}" }
  end

  factory :approval_rule do
    sequence(:name) { |n| "Regla #{n}" }
    sequence(:priority)
    steps { %w[manager] }
  end

  factory :expense do
    card_transaction
    submitter { card_transaction.card.user }
    category { "other" }
    description { "Compra de prueba" }
  end
end
