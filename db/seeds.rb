# db/seeds.rb
# Run: rails db:seed
# Creates demo data for a working vegetable business manager.

puts "🌱 Seeding VegBiz database..."

# ── Users ─────────────────────────────────────────────────────────────────────
owner = User.find_or_create_by!(email: "owner@vegbiz.com") do |u|
  u.full_name          = "Ramesh Patel"
  u.password           = "password123"
  u.password_confirmation = "password123"
  u.role               = "owner"
end
puts "  ✅ Owner: #{owner.email} / password123"

staff = User.find_or_create_by!(email: "staff@vegbiz.com") do |u|
  u.full_name          = "Suresh Kumar"
  u.password           = "password123"
  u.password_confirmation = "password123"
  u.role               = "staff"
end
puts "  ✅ Staff: #{staff.email} / password123"

# ── Products ──────────────────────────────────────────────────────────────────
vegetables = [
  { name: "Tomato",       unit_type: "kg"     },
  { name: "Potato",       unit_type: "kg"     },
  { name: "Onion",        unit_type: "kg"     },
  { name: "Carrot",       unit_type: "kg"     },
  { name: "Cabbage",      unit_type: "piece"  },
  { name: "Cauliflower",  unit_type: "piece"  },
  { name: "Spinach",      unit_type: "bunch"  },
  { name: "Coriander",    unit_type: "bunch"  },
  { name: "Green Chilli", unit_type: "kg"     },
  { name: "Brinjal",      unit_type: "kg"     },
  { name: "Ladyfinger",   unit_type: "kg"     },
  { name: "Peas",         unit_type: "kg"     },
  { name: "Cucumber",     unit_type: "kg"     },
  { name: "Bitter Gourd", unit_type: "kg"     },
  { name: "Garlic",       unit_type: "kg"     },
]

products = vegetables.map do |veg|
  p = Product.find_or_create_by!(name: veg[:name]) do |prod|
    prod.unit_type = veg[:unit_type]
    prod.active    = true
  end
  puts "  ✅ Product: #{p.name} (#{p.unit_type})"
  p
end

# ── Stock Entries (simulate 7 days of purchases) ───────────────────────────
puts "\n🏪 Adding stock entries..."

stock_data = {
  "Tomato"       => { qty: 100,  cost: 25.0  },
  "Potato"       => { qty: 200,  cost: 18.0  },
  "Onion"        => { qty: 150,  cost: 20.0  },
  "Carrot"       => { qty: 80,   cost: 30.0  },
  "Cabbage"      => { qty: 50,   cost: 15.0  },
  "Cauliflower"  => { qty: 30,   cost: 20.0  },
  "Spinach"      => { qty: 40,   cost: 10.0  },
  "Coriander"    => { qty: 25,   cost: 8.0   },
  "Green Chilli" => { qty: 20,   cost: 40.0  },
  "Brinjal"      => { qty: 60,   cost: 22.0  },
  "Ladyfinger"   => { qty: 50,   cost: 28.0  },
  "Peas"         => { qty: 40,   cost: 35.0  },
  "Cucumber"     => { qty: 70,   cost: 15.0  },
  "Bitter Gourd" => { qty: 30,   cost: 32.0  },
  "Garlic"       => { qty: 25,   cost: 90.0  },
}

products.each do |product|
  data = stock_data[product.name]
  next unless data

  # Add stock over the last 7 days (skip if already seeded)
  if product.stock_entries.empty?
    product.add_stock!(
      data[:qty],
      data[:cost],
      user:     owner,
      supplier: "Mandi Supplier",
      date:     7.days.ago.to_date
    )
    # A second purchase at slightly different price (market fluctuation)
    product.add_stock!(
      (data[:qty] * 0.5).round,
      (data[:cost] * 1.1).round(2),
      user:     owner,
      supplier: "Local Farmer",
      date:     2.days.ago.to_date
    )
    puts "  ✅ Stock: #{product.name} — #{product.current_stock} #{product.unit_type}"
  end
end

# ── Sample Invoices ────────────────────────────────────────────────────────────
puts "\n📄 Creating sample invoices..."

customers = [
  { name: "Priya Sharma",   phone: "9876543210", type: "cash"   },
  { name: "Rahul Verma",    phone: "9988776655", type: "credit" },
  { name: "Deepa Nair",     phone: "9123456789", type: "cash"   },
  { name: "pappu",          phone: "9898789878", type: "cash"   },  # walk-in
  { name: "Anil Mehta",     phone: "9001122334", type: "credit" },
]

customers.each_with_index do |cust, idx|
  next if Invoice.count > 20  # Don't overseed

  # Pick 2-4 random products
  items = products.sample(rand(2..4)).map do |p|
    cost = p.latest_cost_price
    {
      product:      p,
      qty:          rand(1.0..5.0).round(2),
      sell_price:   (cost * rand(1.2..1.5)).round(2),
      cost_price:   cost
    }
  end

  invoice = Invoice.new(
    user:          staff,
    customer_name: cust[:name],
    customer_phone: cust[:phone],
    payment_type:  cust[:type],
    status:        cust[:type] == "cash" ? "paid" : (idx.even? ? "paid" : "pending"),
    discount:      idx.even? ? 0 : 5.0,
    amount_paid:   0,
    created_at:    (idx + 1).days.ago
  )

  items.each do |item|
    invoice.line_items.build(
      product:                 item[:product],
      quantity:                item[:qty],
      selling_price_per_unit:  item[:sell_price],
      cost_price_at_sale:      item[:cost_price]
    )
  end

  if invoice.save
    # For credit invoices, set amount_paid
    if invoice.credit?
      paid = invoice.total_amount * (invoice.paid? ? 1 : 0.5)
      invoice.update_columns(
        amount_paid: paid.round(2),
        balance_due: (invoice.total_amount - paid).round(2)
      )
    else
      invoice.update_columns(amount_paid: invoice.total_amount, balance_due: 0)
    end
    puts "  ✅ Invoice: #{invoice.invoice_number} — ₹#{invoice.total_amount}"
  else
    puts "  ⚠️  Skipped invoice: #{invoice.errors.full_messages.join(', ')}"
  end
end

# ── Sample Wastage ─────────────────────────────────────────────────────────────
puts "\n🗑️  Adding wastage records..."

[
  { product: "Tomato",  qty: 3.5, reason: "Overripe",    days_ago: 1 },
  { product: "Spinach", qty: 2.0, reason: "Wilted",      days_ago: 2 },
  { product: "Carrot",  qty: 1.5, reason: "Damaged",     days_ago: 3 },
].each do |w|
  p = Product.find_by(name: w[:product])
  next unless p && p.current_stock >= w[:qty]

  begin
    p.record_wastage!(w[:qty], user: owner, reason: w[:reason],
                      date: w[:days_ago].days.ago.to_date)
    puts "  ✅ Wastage: #{w[:qty]} #{p.unit_type} of #{p.name} — #{w[:reason]}"
  rescue => e
    puts "  ⚠️  Wastage skipped (#{p.name}): #{e.message}"
  end
end

puts "\n✨ Seeding complete!"
puts "   Login at /users/sign_in"
puts "   Owner: owner@vegbiz.com / password123"
puts "   Staff: staff@vegbiz.com / password123"
