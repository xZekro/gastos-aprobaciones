class CreateCore < ActiveRecord::Migration[8.1]
  def change
    create_table :users do |t|
      t.string :email, null: false
      t.string :name, null: false
      t.string :password_digest, null: false
      t.string :role, null: false, default: "employee"
      t.references :manager, foreign_key: { to_table: :users }
      t.timestamps
    end
    add_index :users, :email, unique: true
    add_check_constraint :users, "role IN ('employee','finance','admin')", name: "users_role_check"
    add_check_constraint :users, "manager_id <> id", name: "users_manager_not_self"

    create_table :sessions do |t|
      t.references :user, null: false, foreign_key: true
      t.string :token, null: false
      t.string :ip_address
      t.string :user_agent
      t.timestamps
    end
    add_index :sessions, :token, unique: true

    create_table :cards do |t|
      t.references :user, null: false, foreign_key: true
      t.string :nickname, null: false
      t.string :last4, null: false
      t.string :status, null: false, default: "active"
      t.timestamps
    end
    add_check_constraint :cards, "last4 ~ '^[0-9]{4}$'", name: "cards_last4_check"
    add_check_constraint :cards, "status IN ('active','blocked')", name: "cards_status_check"

    create_table :card_transactions do |t|
      t.references :card, null: false, foreign_key: true
      t.string :merchant_name, null: false
      t.bigint :amount_clp, null: false
      t.datetime :occurred_at, null: false
      t.string :external_ref, null: false
      t.timestamps
    end
    add_index :card_transactions, :external_ref, unique: true
    add_check_constraint :card_transactions, "amount_clp > 0", name: "card_tx_amount_positive"

    create_table :approval_rules do |t|
      t.string :name, null: false
      t.integer :priority, null: false
      t.string :category
      t.bigint :min_amount_clp, null: false, default: 0
      t.bigint :max_amount_clp
      t.string :steps, array: true, null: false, default: []
      t.boolean :active, null: false, default: true
      t.timestamps
    end
    add_index :approval_rules, :priority, unique: true, where: "active", name: "idx_rules_priority_active"
    add_check_constraint :approval_rules, "max_amount_clp IS NULL OR min_amount_clp < max_amount_clp", name: "rules_min_lt_max"
    add_check_constraint :approval_rules, "cardinality(steps) > 0", name: "rules_steps_present"
    add_check_constraint :approval_rules, "steps <@ ARRAY['manager','finance']::varchar[]", name: "rules_steps_known"

    create_table :expenses do |t|
      t.references :card_transaction, null: false, foreign_key: true
      t.references :submitter, null: false, foreign_key: { to_table: :users }
      t.string :category, null: false
      t.text :description, null: false
      t.string :state, null: false, default: "draft"
      t.references :applied_rule, foreign_key: { to_table: :approval_rules }
      t.jsonb :rule_snapshot
      t.datetime :submitted_at
      t.datetime :decided_at
      t.integer :lock_version, null: false, default: 0
      t.timestamps
    end
    # Una transacción tiene a lo sumo un gasto vigente; uno rechazado la libera para rendirla de nuevo.
    add_index :expenses, :card_transaction_id, unique: true, where: "state <> 'rejected'", name: "idx_expenses_tx_live"
    add_check_constraint :expenses, "state IN ('draft','pending_approval','needs_info','approved','rejected')", name: "expenses_state_check"
    add_check_constraint :expenses, "category IN ('travel','meals','software','supplies','other')", name: "expenses_category_check"

    create_table :approval_steps do |t|
      t.references :expense, null: false, foreign_key: true
      t.integer :position, null: false
      t.string :approver_role, null: false
      t.references :approver, foreign_key: { to_table: :users }
      t.string :status, null: false, default: "pending"
      t.references :decided_by, foreign_key: { to_table: :users }
      t.datetime :decided_at
      t.text :comment
      t.timestamps
    end
    add_index :approval_steps, [ :expense_id, :position ], unique: true
    add_check_constraint :approval_steps, "status IN ('pending','approved','rejected','info_requested')", name: "steps_status_check"
    add_check_constraint :approval_steps, "approver_role IN ('manager','finance')", name: "steps_role_check"

    create_table :audit_events do |t|
      t.references :actor, foreign_key: { to_table: :users }
      t.string :action, null: false
      t.string :subject_type, null: false
      t.bigint :subject_id, null: false
      t.jsonb :data, null: false, default: {}
      t.datetime :created_at, null: false
    end
    add_index :audit_events, [ :subject_type, :subject_id, :created_at ]
  end
end
