# ─────────────────────────────────────────────────────────────────────────────
# app/controllers/invoices_controller.rb  ← ADD these two actions
# (append inside the InvoicesController class)
# ─────────────────────────────────────────────────────────────────────────────

# GET /invoices/:id/print
def print
  @invoice = Invoice.includes(line_items: :product).find(params[:id])
  render layout: false  # uses views/invoices/print.html.erb without sidebar
end

# GET /invoices/:id/download_pdf
def download_pdf
  @invoice = Invoice.includes(line_items: :product).find(params[:id])

  pdf = Prawn::Document.new(page_size: "A4", margin: [40, 50])

  # Header
  pdf.font_size(20) { pdf.text "VegBiz", style: :bold, color: "1a5c2a" }
  pdf.text "Vegetable Business Manager", size: 10, color: "666666"
  pdf.move_down 10

  pdf.text "INVOICE", size: 16, style: :bold, align: :right
  pdf.text @invoice.invoice_number, size: 12, align: :right
  pdf.text @invoice.created_at.strftime("%d %B %Y"), size: 10, color: "888888", align: :right

  pdf.move_down 15
  pdf.stroke_horizontal_rule
  pdf.move_down 10

  # Customer
  pdf.text "Bill To:", size: 9, color: "888888", style: :bold
  pdf.text @invoice.customer_name.presence || "Walk-in Customer", size: 12, style: :bold
  pdf.text @invoice.customer_phone.to_s, size: 10 if @invoice.customer_phone.present?
  pdf.move_down 15

  # Items table
  headers = ["#", "Item", "Qty", "Rate (₹)", "Amount (₹)"]
  rows = @invoice.line_items.includes(:product).each_with_index.map do |item, i|
    [
      (i + 1).to_s,
      "#{item.product.name} (#{item.product.unit_type})",
      "#{item.quantity.to_f.round(3)} #{item.product.unit_type}",
      "₹#{item.selling_price_per_unit.to_f.round(2)}",
      "₹#{item.subtotal.to_f.round(2)}"
    ]
  end

  pdf.table([headers] + rows,
    header: true,
    width: pdf.bounds.width,
    cell_style: { size: 9, padding: [5, 8] },
    row_colors: ["FFFFFF", "F5F5F5"]
  ) do
    row(0).background_color = "1a5c2a"
    row(0).text_color = "FFFFFF"
    row(0).font_style = :bold
    columns([2,3,4]).align = :right
  end

  pdf.move_down 10

  # Totals
  [
    ["Subtotal:", "₹#{@invoice.subtotal.to_f.round(2)}"],
    @invoice.discount > 0 ? ["Discount:", "– ₹#{@invoice.discount.to_f.round(2)}"] : nil,
    ["TOTAL:", "₹#{@invoice.total_amount.to_f.round(2)}"],
    @invoice.credit? ? ["Amount Paid:", "₹#{@invoice.amount_paid.to_f.round(2)}"] : nil,
    @invoice.credit? ? ["Balance Due:", "₹#{@invoice.balance_due.to_f.round(2)}"] : nil
  ].compact.each do |label, value|
    pdf.table([[label, value]],
      width: pdf.bounds.width,
      cell_style: { size: 10, padding: [4, 8], borders: [] }
    ) do
      column(0).align = :right
      column(1).align = :right
      column(1).font_style = :bold
    end
  end

  pdf.move_down 20
  pdf.stroke_horizontal_rule
  pdf.move_down 8
  pdf.text "Thank you for your business!", align: :center, size: 9, color: "888888"
  pdf.text "Billed by #{@invoice.user.full_name}", align: :center, size: 8, color: "AAAAAA"

  send_data pdf.render,
    filename:    "invoice_#{@invoice.invoice_number}.pdf",
    type:        "application/pdf",
    disposition: "attachment"
end

# GET /invoices/export_csv
def export_csv
  invoices = Invoice.includes(:line_items, :user).order(created_at: :desc)
  invoices = invoices.where(created_at: Date.parse(params[:date]).all_day) if params[:date].present?

  csv = CSV.generate(headers: true) do |csv|
    csv << ["Invoice #", "Date", "Customer", "Payment Type", "Status",
            "Subtotal", "Discount", "Total", "Profit", "Billed By"]

    invoices.each do |inv|
      csv << [
        inv.invoice_number,
        inv.created_at.strftime("%d/%m/%Y %H:%M"),
        inv.customer_name || "Walk-in",
        inv.payment_type.upcase,
        inv.status.upcase,
        inv.subtotal.to_f.round(2),
        inv.discount.to_f.round(2),
        inv.total_amount.to_f.round(2),
        inv.total_profit.to_f.round(2),
        inv.user.full_name
      ]
    end
  end

  send_data csv,
    filename:    "vegbiz_invoices_#{Date.today.strftime('%Y%m%d')}.csv",
    type:        "text/csv",
    disposition: "attachment"
end
