# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_12_06_000001) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "approval_rules", force: :cascade do |t|
    t.string "name", null: false
    t.integer "priority", null: false
    t.string "category"
    t.bigint "min_amount_clp", default: 0, null: false
    t.bigint "max_amount_clp"
    t.string "steps", default: [], null: false, array: true
    t.boolean "active", default: true, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["priority"], name: "idx_rules_priority_active", unique: true, where: "active"
    t.check_constraint "cardinality(steps) > 0", name: "rules_steps_present"
    t.check_constraint "max_amount_clp IS NULL OR min_amount_clp < max_amount_clp", name: "rules_min_lt_max"
    t.check_constraint "steps <@ ARRAY['manager'::character varying, 'finance'::character varying]", name: "rules_steps_known"
  end

  create_table "approval_steps", force: :cascade do |t|
    t.bigint "expense_id", null: false
    t.integer "position", null: false
    t.string "approver_role", null: false
    t.bigint "approver_id"
    t.string "status", default: "pending", null: false
    t.bigint "decided_by_id"
    t.datetime "decided_at"
    t.text "comment"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["approver_id"], name: "index_approval_steps_on_approver_id"
    t.index ["decided_by_id"], name: "index_approval_steps_on_decided_by_id"
    t.index ["expense_id", "position"], name: "index_approval_steps_on_expense_id_and_position", unique: true
    t.index ["expense_id"], name: "index_approval_steps_on_expense_id"
    t.check_constraint "approver_role::text = ANY (ARRAY['manager'::character varying, 'finance'::character varying]::text[])", name: "steps_role_check"
    t.check_constraint "status::text = ANY (ARRAY['pending'::character varying, 'approved'::character varying, 'rejected'::character varying, 'info_requested'::character varying]::text[])", name: "steps_status_check"
  end

  create_table "audit_events", force: :cascade do |t|
    t.bigint "actor_id"
    t.string "action", null: false
    t.string "subject_type", null: false
    t.bigint "subject_id", null: false
    t.jsonb "data", default: {}, null: false
    t.datetime "created_at", null: false
    t.index ["actor_id"], name: "index_audit_events_on_actor_id"
    t.index ["subject_type", "subject_id", "created_at"], name: "idx_on_subject_type_subject_id_created_at_314bc2a748"
  end

  create_table "card_transactions", force: :cascade do |t|
    t.bigint "card_id", null: false
    t.string "merchant_name", null: false
    t.bigint "amount_clp", null: false
    t.datetime "occurred_at", null: false
    t.string "external_ref", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["card_id"], name: "index_card_transactions_on_card_id"
    t.index ["external_ref"], name: "index_card_transactions_on_external_ref", unique: true
    t.check_constraint "amount_clp > 0", name: "card_tx_amount_positive"
  end

  create_table "cards", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "nickname", null: false
    t.string "last4", null: false
    t.string "status", default: "active", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_cards_on_user_id"
    t.check_constraint "last4::text ~ '^[0-9]{4}$'::text", name: "cards_last4_check"
    t.check_constraint "status::text = ANY (ARRAY['active'::character varying, 'blocked'::character varying]::text[])", name: "cards_status_check"
  end

  create_table "expenses", force: :cascade do |t|
    t.bigint "card_transaction_id", null: false
    t.bigint "submitter_id", null: false
    t.string "category", null: false
    t.text "description", null: false
    t.string "state", default: "draft", null: false
    t.bigint "applied_rule_id"
    t.jsonb "rule_snapshot"
    t.datetime "submitted_at"
    t.datetime "decided_at"
    t.integer "lock_version", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["applied_rule_id"], name: "index_expenses_on_applied_rule_id"
    t.index ["card_transaction_id"], name: "idx_expenses_tx_live", unique: true, where: "((state)::text <> 'rejected'::text)"
    t.index ["card_transaction_id"], name: "index_expenses_on_card_transaction_id"
    t.index ["submitter_id"], name: "index_expenses_on_submitter_id"
    t.check_constraint "category::text = ANY (ARRAY['travel'::character varying, 'meals'::character varying, 'software'::character varying, 'supplies'::character varying, 'other'::character varying]::text[])", name: "expenses_category_check"
    t.check_constraint "state::text = ANY (ARRAY['draft'::character varying, 'pending_approval'::character varying, 'needs_info'::character varying, 'approved'::character varying, 'rejected'::character varying]::text[])", name: "expenses_state_check"
  end

  create_table "sessions", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "token", null: false
    t.string "ip_address"
    t.string "user_agent"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["token"], name: "index_sessions_on_token", unique: true
    t.index ["user_id"], name: "index_sessions_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "email", null: false
    t.string "name", null: false
    t.string "password_digest", null: false
    t.string "role", default: "employee", null: false
    t.bigint "manager_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["manager_id"], name: "index_users_on_manager_id"
    t.check_constraint "manager_id <> id", name: "users_manager_not_self"
    t.check_constraint "role::text = ANY (ARRAY['employee'::character varying, 'finance'::character varying, 'admin'::character varying]::text[])", name: "users_role_check"
  end

  add_foreign_key "approval_steps", "expenses"
  add_foreign_key "approval_steps", "users", column: "approver_id"
  add_foreign_key "approval_steps", "users", column: "decided_by_id"
  add_foreign_key "audit_events", "users", column: "actor_id"
  add_foreign_key "card_transactions", "cards"
  add_foreign_key "cards", "users"
  add_foreign_key "expenses", "approval_rules", column: "applied_rule_id"
  add_foreign_key "expenses", "card_transactions"
  add_foreign_key "expenses", "users", column: "submitter_id"
  add_foreign_key "sessions", "users"
  add_foreign_key "users", "users", column: "manager_id"
end
