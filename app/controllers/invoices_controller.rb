class InvoicesController < ApplicationController

  before_action :set_invoice, only: [:show, :destroy, :mark_paid]

  def index
    @user = User.first
    current_user = User.first
    @invoices = Invoice.includes(:user, :line_items)
                       .order(created_at: :desc)

    # Filters
    @invoices = @invoices.where(payment_type: params[:payment_type]) if params[:payment_type].present?
    @invoices = @invoices.where(status: params[:status])             if params[:status].present?

    if params[:date].present?
      date      = Date.parse(params[:date])
      @invoices = @invoices.for_date(date)
    end

    if params[:search].present?
      @invoices = @invoices.where("invoice_number ILIKE ? OR customer_name ILIKE ?",
                                   "%#{params[:search]}%", "%#{params[:search]}%")
    end

    @invoices = @invoices.page(params[:page]).per(25)
  end

  def show; end

  def new
    @invoice   = Invoice.new(payment_type: "cash")
    @products  = Product.active.by_name
    @invoice.line_items.build
  end

  def create

    @invoice = params["invoice"]
#     Pry.config.input = STDIN
# Pry.config.output = STDOUT
# binding.pry
    if @invoice.save
      redirect_to @invoice, notice: "Invoice #{@invoice.invoice_number} created successfully!"
    else
      @products = Product.active.by_name
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    require_owner!
    @invoice.destroy
    redirect_to invoices_path, notice: "Invoice deleted."
  end

  def mark_paid
    @invoice.update!(status: "paid", amount_paid: @invoice.total_amount, balance_due: 0)
    redirect_to @invoice, notice: "Invoice marked as paid."
  end

  private

  def set_invoice = @invoice = Invoice.find(params[:id])

  def invoice_params
    params.require(:invoice).permit(
      :customer_name, :customer_phone, :payment_type,
      :status, :discount, :amount_paid, :notes,
      line_items_attributes: [
        :id, :product_id, :quantity, :selling_price_per_unit,
        :cost_price_at_sale, :_destroy
      ]
    )
  end
end
