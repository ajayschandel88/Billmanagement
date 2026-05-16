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

ActiveRecord::Schema[8.1].define(version: 2026_05_16_084657) do
  create_table "invoices", force: :cascade do |t|
    t.decimal "amount_paid", precision: 10, scale: 2, default: "0.0", null: false
    t.decimal "balance_due", precision: 10, scale: 2, default: "0.0", null: false
    t.datetime "created_at", null: false
    t.string "customer_name"
    t.string "customer_phone"
    t.decimal "discount", precision: 10, scale: 2, default: "0.0", null: false
    t.string "invoice_number", null: false
    t.text "notes"
    t.string "payment_type", default: "cash", null: false
    t.string "status", default: "paid", null: false
    t.decimal "subtotal", precision: 10, scale: 2, default: "0.0", null: false
    t.decimal "total_amount", precision: 10, scale: 2, default: "0.0", null: false
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["created_at"], name: "index_invoices_on_created_at"
    t.index ["invoice_number"], name: "index_invoices_on_invoice_number", unique: true
    t.index ["user_id"], name: "index_invoices_on_user_id"
  end

  create_table "line_items", force: :cascade do |t|
    t.decimal "cost_price_at_sale", precision: 10, scale: 2, null: false
    t.datetime "created_at", null: false
    t.integer "invoice_id", null: false
    t.integer "product_id", null: false
    t.decimal "profit_on_item", precision: 10, scale: 2, default: "0.0", null: false
    t.decimal "quantity", precision: 10, scale: 3, null: false
    t.decimal "selling_price_per_unit", precision: 10, scale: 2, null: false
    t.decimal "subtotal", precision: 10, scale: 2, null: false
    t.datetime "updated_at", null: false
    t.index ["invoice_id"], name: "index_line_items_on_invoice_id"
    t.index ["product_id"], name: "index_line_items_on_product_id"
  end

  create_table "products", force: :cascade do |t|
    t.boolean "active", default: true, null: false
    t.datetime "created_at", null: false
    t.decimal "current_stock", precision: 10, scale: 3, default: "0.0", null: false
    t.text "description"
    t.string "name", null: false
    t.string "unit_type", default: "kg", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_products_on_name", unique: true
  end

  create_table "stock_entries", force: :cascade do |t|
    t.decimal "cost_price_per_unit", precision: 10, scale: 2, null: false
    t.datetime "created_at", null: false
    t.text "notes"
    t.integer "product_id", null: false
    t.date "purchased_on", default: -> { "CURRENT_DATE" }, null: false
    t.decimal "quantity", precision: 10, scale: 3, null: false
    t.string "supplier_name"
    t.decimal "total_cost", precision: 10, scale: 2, null: false
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["product_id"], name: "index_stock_entries_on_product_id"
    t.index ["user_id"], name: "index_stock_entries_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "full_name", null: false
    t.datetime "remember_created_at"
    t.datetime "reset_password_sent_at"
    t.string "reset_password_token"
    t.string "role", default: "staff", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
  end

  create_table "wastages", force: :cascade do |t|
    t.decimal "cost_price_at_waste", precision: 10, scale: 2, null: false
    t.datetime "created_at", null: false
    t.integer "product_id", null: false
    t.decimal "quantity", precision: 10, scale: 3, null: false
    t.string "reason"
    t.decimal "total_loss", precision: 10, scale: 2, null: false
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.date "wasted_on", default: -> { "CURRENT_DATE" }, null: false
    t.index ["product_id"], name: "index_wastages_on_product_id"
    t.index ["user_id"], name: "index_wastages_on_user_id"
  end

  add_foreign_key "invoices", "users"
  add_foreign_key "line_items", "invoices"
  add_foreign_key "line_items", "products"
  add_foreign_key "stock_entries", "products"
  add_foreign_key "stock_entries", "users"
  add_foreign_key "wastages", "products"
  add_foreign_key "wastages", "users"
end
