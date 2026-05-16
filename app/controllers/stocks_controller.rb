class StocksController < ApplicationController

  def index
    @stock_entries = StockEntry.includes(:product, :user)
                               .order(purchased_on: :desc, created_at: :desc)
                               .page(params[:page]).per(25)
    @total_purchased_today = StockEntry.for_date(Date.current).sum(:total_cost)
  end

  def new
    @stock_entry = StockEntry.new(purchased_on: Date.today)
    @products    = Product.active.by_name
  end

  def create
    @product  = Product.find(stock_params[:product_id])
    begin
      @product.add_stock!(
        stock_params[:quantity].to_d,
        stock_params[:cost_price_per_unit].to_d,
        user:     current_user,
        supplier: stock_params[:supplier_name],
        notes:    stock_params[:notes],
        date:     stock_params[:purchased_on].present? ? Date.parse(stock_params[:purchased_on]) : Date.today
      )
      redirect_to stocks_path, notice: "Stock added for #{@product.name}."
    rescue => e
      @stock_entry = StockEntry.new(stock_params)
      @products    = Product.active.by_name
      flash.now[:alert] = e.message
      render :new, status: :unprocessable_entity
    end
  end

  private

  def stock_params
    params.require(:stock_entry).permit(
      :product_id, :quantity, :cost_price_per_unit,
      :supplier_name, :notes, :purchased_on
    )
  end
end
