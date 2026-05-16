# ─────────────────────────────────────────────────────────────────────────────
# db/migrate/20240101000001_devise_create_users.rb
# ─────────────────────────────────────────────────────────────────────────────
class DeviseCreateUsers < ActiveRecord::Migration[7.1]
  def change
    create_table :users do |t|
      t.string :email,              null: false, default: ""
      t.string :encrypted_password, null: false, default: ""
      t.string :reset_password_token
      t.datetime :reset_password_sent_at
      t.datetime :remember_created_at
      t.string :full_name, null: false
      t.string :role, null: false, default: "staff"
      t.timestamps null: false
    end
    add_index :users, :email,                unique: true
    add_index :users, :reset_password_token, unique: true
  end
end

# ─────────────────────────────────────────────────────────────────────────────
# db/migrate/20240101000002_create_products.rb
# ─────────────────────────────────────────────────────────────────────────────
class CreateProducts < ActiveRecord::Migration[7.1]
  def change
    create_table :products do |t|
      t.string  :name,          null: false
      t.string  :unit_type,     null: false, default: "kg"
      t.decimal :current_stock, precision: 10, scale: 3, null: false, default: 0
      t.boolean :active,        null: false, default: true
      t.text    :description
      t.timestamps null: false
    end
    add_index :products, :name, unique: true
  end
end

# ─────────────────────────────────────────────────────────────────────────────
# db/migrate/20240101000003_create_stock_entries.rb
# ─────────────────────────────────────────────────────────────────────────────
class CreateStockEntries < ActiveRecord::Migration[7.1]
  def change
    create_table :stock_entries do |t|
      t.references :product, null: false, foreign_key: true
      t.references :user,    null: false, foreign_key: true
      t.decimal :quantity,              precision: 10, scale: 3, null: false
      t.decimal :cost_price_per_unit,   precision: 10, scale: 2, null: false
      t.decimal :total_cost,            precision: 10, scale: 2, null: false
      t.string  :supplier_name
      t.text    :notes
      t.date    :purchased_on, null: false, default: -> { "CURRENT_DATE" }
      t.timestamps null: false
    end
  end
end

# ─────────────────────────────────────────────────────────────────────────────
# db/migrate/20240101000004_create_invoices.rb
# ─────────────────────────────────────────────────────────────────────────────
class CreateInvoices < ActiveRecord::Migration[7.1]
  def change
    create_table :invoices do |t|
      t.references :user, null: false, foreign_key: true
      t.string  :invoice_number, null: false
      t.string  :customer_name
      t.string  :customer_phone
      t.string  :payment_type, null: false, default: "cash"
      t.string  :status,       null: false, default: "paid"
      t.decimal :subtotal,     precision: 10, scale: 2, null: false, default: 0
      t.decimal :discount,     precision: 10, scale: 2, null: false, default: 0
      t.decimal :total_amount, precision: 10, scale: 2, null: false, default: 0
      t.decimal :amount_paid,  precision: 10, scale: 2, null: false, default: 0
      t.decimal :balance_due,  precision: 10, scale: 2, null: false, default: 0
      t.text    :notes
      t.timestamps null: false
    end
    add_index :invoices, :invoice_number, unique: true
    add_index :invoices, :created_at
  end
end

# ─────────────────────────────────────────────────────────────────────────────
# db/migrate/20240101000005_create_line_items.rb
# ─────────────────────────────────────────────────────────────────────────────
class CreateLineItems < ActiveRecord::Migration[7.1]
  def change
    create_table :line_items do |t|
      t.references :invoice, null: false, foreign_key: true
      t.references :product, null: false, foreign_key: true
      t.decimal :quantity,                precision: 10, scale: 3, null: false
      t.decimal :selling_price_per_unit,  precision: 10, scale: 2, null: false
      t.decimal :cost_price_at_sale,      precision: 10, scale: 2, null: false
      t.decimal :subtotal,                precision: 10, scale: 2, null: false
      t.decimal :profit_on_item,          precision: 10, scale: 2, null: false, default: 0
      t.timestamps null: false
    end
  end
end

# ─────────────────────────────────────────────────────────────────────────────
# db/migrate/20240101000006_create_wastages.rb
# ─────────────────────────────────────────────────────────────────────────────
class CreateWastages < ActiveRecord::Migration[7.1]
  def change
    create_table :wastages do |t|
      t.references :product, null: false, foreign_key: true
      t.references :user,    null: false, foreign_key: true
      t.decimal :quantity,            precision: 10, scale: 3, null: false
      t.decimal :cost_price_at_waste, precision: 10, scale: 2, null: false
      t.decimal :total_loss,          precision: 10, scale: 2, null: false
      t.string  :reason
      t.date    :wasted_on, null: false, default: -> { "CURRENT_DATE" }
      t.timestamps null: false
    end
  end
end
