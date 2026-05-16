class DashboardController < ApplicationController

  def index
        @user = User.first
    current_user = User.first
    # ── Date range selection ──────────────────────────────────────────────
    @period     = params[:period] || "daily"
    @custom_from = params[:from].present? ? Date.parse(params[:from]) : nil
    @custom_to   = params[:to].present?   ? Date.parse(params[:to])   : nil

    case @period
    when "daily"
      @date_range = Date.current.beginning_of_day..Date.current.end_of_day
      @stock_range = Date.current
    when "monthly"
      @date_range = Date.current.beginning_of_month..Date.current.end_of_month
      @stock_range = @date_range
    when "yearly"
      @date_range = Date.current.beginning_of_year..Date.current.end_of_year
      @stock_range = @date_range
    when "custom"
      from = @custom_from || Date.current
      to   = (@custom_to || Date.current).end_of_day
      @date_range  = from.beginning_of_day..to
      @stock_range = from..to
    else
      @date_range  = Date.current.beginning_of_day..Date.current.end_of_day
      @stock_range = Date.current
    end

    # ── Invoice metrics ───────────────────────────────────────────────────
    invoices_in_period = Invoice.where(created_at: @date_range)

    @total_revenue    = invoices_in_period.sum(:total_amount)
    @total_invoices   = invoices_in_period.count
    @cash_sales       = invoices_in_period.where(payment_type: "cash").sum(:total_amount)
    @credit_sales     = invoices_in_period.where(payment_type: "credit").sum(:total_amount)
    @pending_credit   = Invoice.where(payment_type: "credit", status: "pending").sum(:balance_due)

    # ── P&L Calculation ───────────────────────────────────────────────────
    # Profit = Σ (selling_price_per_unit - cost_price_at_sale) × quantity
    # per line item, for all invoices in the period.
    line_items_in_period = LineItem.joins(:invoice)
                                   .where(invoices: { created_at: @date_range })

    @gross_revenue   = line_items_in_period.sum("line_items.quantity * line_items.selling_price_per_unit")
    @total_cost_sold = line_items_in_period.sum("line_items.quantity * line_items.cost_price_at_sale")
    @gross_profit    = line_items_in_period.sum(:profit_on_item)

    # Wastage loss in period
    @wastage_loss = if @period == "daily"
      Wastage.where(wasted_on: Date.current).sum(:total_loss)
    elsif @period == "monthly"
      Wastage.where(wasted_on: Date.current.beginning_of_month..Date.current.end_of_month).sum(:total_loss)
    elsif @period == "yearly"
      Wastage.where(wasted_on: Date.current.beginning_of_year..Date.current.end_of_year).sum(:total_loss)
    else
      from = @custom_from || Date.current
      to   = @custom_to   || Date.current
      Wastage.where(wasted_on: from..to).sum(:total_loss)
    end

    @net_profit = @gross_profit - @wastage_loss

    # ── Top selling products ──────────────────────────────────────────────
    @top_products = LineItem.joins(:invoice, :product)
                            .where(invoices: { created_at: @date_range })
                            .select("products.name,
                                     SUM(line_items.quantity) AS total_qty,
                                     SUM(line_items.subtotal) AS total_revenue,
                                     SUM(line_items.profit_on_item) AS total_profit")
                            .group("products.name")
                            .order("total_revenue DESC")
                            .limit(10)

    # ── Daily revenue for chart (last 30 days) ────────────────────────────
    @daily_revenue = Invoice.where(created_at: 30.days.ago..Time.current)
                            # .group_by_day(:created_at)
                            # .sum(:total_amount)

    # ── Recent invoices ───────────────────────────────────────────────────
    @recent_invoices = Invoice.includes(:line_items, :user)
                              .order(created_at: :desc)
                              .limit(10)

    # ── Low stock alert ───────────────────────────────────────────────────
    @low_stock_products = Product.active.where("current_stock < ?", 10).order(:name)

    # ── Stock purchase cost in period ─────────────────────────────────────
    @purchase_cost = StockEntry.where(purchased_on: @stock_range).sum(:total_cost)
  end
end