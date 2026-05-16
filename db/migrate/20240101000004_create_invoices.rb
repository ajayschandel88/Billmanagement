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