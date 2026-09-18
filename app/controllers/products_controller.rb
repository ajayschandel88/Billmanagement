class ProductsController < ApplicationController

  before_action :set_product, only: [:show, :edit, :update, :destroy, :toggle_active]

  def index
    @products = Product.includes(:stock_entries)
                       .order(:name)
                       .page(params[:page]).per(20)
    @low_stock = Product.active.low_stock.count
  end

  def show
    @stock_entries = @product.stock_entries.order(purchased_on: :desc).limit(10)
    @recent_sales  = LineItem.joins(:invoice)
                             .where(product: @product)
                             .order("invoices.created_at DESC")
                             .limit(10)
  end

  def new
    @product = Product.new
  end

  def create
    @product = Product.new(product_params)
    if @product.save
      redirect_to products_path, notice: "#{@product.name} added successfully."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    @product = Product.find(params[:id])
  end

  def update
    if @product.update(product_params)
      redirect_to products_path, notice: "#{@product.name} updated successfully."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    require_owner!
    if @product.destroy
      redirect_to products_path, notice: "Product deleted."
    else
      redirect_to products_path, alert: @product.errors.full_messages.to_sentence
    end
  end

  def toggle_active
    @product.update!(active: !@product.active)
    redirect_back fallback_location: products_path
  end

  # AJAX endpoint: returns product cost price + unit_type for billing form
  def price_info
    product = Product.find(params[:id])
    render json: {
      cost_price: product.latest_cost_price,
      unit_type:  product.unit_type,
      stock:      product.current_stock
    }
  end

  private

  def set_product = @product = Product.find(params[:id])

  def product_params
    params.require(:product).permit(:name, :unit_type, :description, :active)
  end
end
